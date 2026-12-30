local Lease=require("bbpv_terminal_render_lease")
local B={}
function B.new(api,log)
 local self={active=nil,unsafe=false}
 local function need(x,msg) if not x then error(msg,0) end;return x end
 local function invoke(o,k,...)
  local v,ok,e=api.call(o,k,...);need(ok,k..": "..tostring(e));return v
 end
 -- Do not equate a destructor request with invalidation. A UObject can
 -- remain valid for many ticks. Retain its exact wrapper until IsValid=false.
 function self.poll()
  if self.unsafe then return "unsafe" end
  local a=self.active;if not a then return "idle" end
  local alive,ok=api.call(a.child,"IsValid")
  if ok and alive==false then
   if a.lease and not a.lease.restore() then return "fault" end
   self.active=nil;log("CLEANUP CONFIRMED: overlay invalid; queue released");return "idle"
  end
  if not ok or alive~=true then
   if a.lease then a.lease.restore() end
   return "waiting"
  end
  if a.phase=="fault" and a.lease then a.lease.restore() end
  return a.phase or "live"
 end
 local function owned(a)
  return a and api.valid(a.owner) and api.valid(a.parent) and api.same(api.call(a.child,"GetOwner"),a.owner)
    and api.same(api.call(a.child,"GetAttachParent"),a.parent)
 end
 function self.visibility(show)
  if self.poll()~="live" or not owned(self.active) then return false end
  local a=self.active
  if show then
   if api.call(a.child,"IsVisible")~=true then
    local _,ok=api.call(a.child,"SetVisibility",true,false)
    if not ok or api.call(a.child,"IsVisible")~=true then return false end
   end
   if a.lease and not a.lease.hide() then
    if a.lease.restore() then api.call(a.child,"SetVisibility",false,false)
    else log("Replacement left visible while original render rollback is pending") end
    return false
   end
  else
   -- Restore original first: never park the replacement over a hidden original.
   if a.lease and not a.lease.restore() then return false end
   if api.call(a.child,"IsVisible")~=false then
    local _,ok=api.call(a.child,"SetVisibility",false,false)
    if not ok or api.call(a.child,"IsVisible")~=false then return false end
   end
  end
  a.parked=not show;return true
 end
 function self.recolor(theme,change)
  local a=self.active
  if self.poll()~="live" or not owned(a) then return false,"ownership uncertain" end
  if a.theme==theme then return true end
  if a.mode~="full" then a.theme=theme;return true end
  for i=0,a.sectionCount-1 do
   if not api.same(api.call(a.child,"GetMaterial",i),a.slotMids[i]) then return false,"slot externally changed" end
  end
  local updated={}
  for surface,mid in pairs(a.mids) do
   local ok,result=pcall(change,a.child,mid,theme)
   if not ok or result~=true then
    for _,old in ipairs(updated) do pcall(change,a.child,old,a.theme) end
    return false,"atlas update not verified"
   end
   updated[#updated+1]=mid
  end
  a.theme=theme;log("OVERLAY RECOLORED IN PLACE: "..theme);return true
 end
 local function release(retry)
  local phase=self.poll()
  if phase=="idle" then return true end
  if phase=="unsafe" or phase=="waiting" then return false,phase end
  local a=self.active
  if phase=="fault" and not retry then return false,phase end
  if a.lease and not a.lease.restore() then a.phase="fault";return false,"fault" end
  if not api.valid(a.child) then return self.poll()=="idle" end
  if not api.valid(a.owner) or not api.same(api.call(a.child,"GetOwner"),a.owner) then
   a.phase="fault";log("CLEANUP WAIT: ownership not verified; no destruction call");return false,"fault"
  end
  -- Hide/clear only the known owned overlay. No original component changes.
  a.phase="waiting"
  api.call(a.child,"SetVisibility",false,false)
  api.call(a.child,"ClearAllMeshSections")
  a.hidden=api.call(a.child,"IsVisible")==false or api.call(a.child,"GetNumSections")==0
  local _,ok,e=api.call(a.child,"K2_DestroyComponent",a.owner)
  if not ok then
   -- A failed invocation may have entered native code. Never issue another
   -- destroy call blindly, even from Recovery; poll for invalidation instead.
   a.phase="waiting";log("CLEANUP CALL UNCERTAIN: "..tostring(e).."; observing without retry");return false,"waiting"
  end
  if self.poll()=="idle" then return true end
  log("CLEANUP QUEUED: waiting for Unreal invalidation; no restart required if confirmed")
  return false,"waiting"
 end
 self.restore=release
 function self.recover()
  local phase=self.poll()
  if phase=="fault" then return release(true) end
  return phase=="idle",phase
 end
 function self.apply(parent,owner,sections,mode,theme,material,replaceOriginal)
  if self.poll()~="idle" then return false,"cleanup not confirmed" end
  local attemptedCreate=false
  local ok,err=pcall(function()
   need(api.valid(parent) and api.valid(owner),"target invalid")
   local cls=need(api.class(),"procedural mesh class missing")
   local t={Rotation={X=0,Y=0,Z=0,W=1},Translation={X=0,Y=0,Z=0},Scale3D={X=1,Y=1,Z=1}}
   log("STAGE add deferred component")
   attemptedCreate=true
   local child=invoke(owner,"AddComponentByClass",cls,true,t,true)
   need(api.valid(child),"AddComponentByClass invalid")
   self.active={child=child,owner=owner,parent=parent,mode=mode,theme=theme,phase="live"}
   need(api.same(api.call(child,"GetOwner"),owner),"child owner mismatch")
   invoke(child,"SetVisibility",false,false)
   invoke(child,"SetCollisionEnabled",0)
   invoke(child,"SetIsReplicated",false)
   log("STAGE attach identity to original mesh")
   need(invoke(child,"K2_AttachToComponent",parent,api.none(),0,0,0,false)==true,"attachment refused")
   invoke(owner,"FinishAddComponent",child,true,t)
   need(api.same(api.call(child,"GetAttachParent"),parent),"parent readback mismatch")
   need(api.call(child,"GetCollisionEnabled")==0,"collision not confirmed disabled")
   local r=api.call(child,"GetIsReplicated");if r==nil then r=api.get(child,"bReplicates") end
   need(r==false,"replication not confirmed disabled")
   log("STAGE create "..#sections.." procedural sections; collision=false")
   for i,s in ipairs(sections) do
    local args={i-1,s.vertices,s.indices,s.normals,s.uv,s.uv1 or {},s.uv2 or {},s.uv3 or {},{},s.tangents,false}
    local _,ok,e=api.call(child,"CreateMeshSection_LinearColor",table.unpack(args))
    -- No second attempt after unknown native errors. Only explicit pre-call arity rejection.
    if not ok and tostring(e):match("[Ee]xpected[^%d]*12") and tostring(e):match("11") then
     args[12]=false;invoke(child,"CreateMeshSection_LinearColor",table.unpack(args))
    else need(ok,"section "..i..": "..tostring(e)) end
   end
   need(api.call(child,"GetNumSections")==#sections,"section count readback mismatch")
   if mode=="full" then
    log("STAGE designer/collection material "..theme)
    self.active.mids={};self.active.slotMids={};self.active.sectionCount=#sections
    for i=0,#sections-1 do
     local surface=sections[i+1].surface or "mixed"
     local mid=self.active.mids[surface]
     if not mid then
      mid=need(material(child,theme,surface),"material not confirmed: "..surface)
      self.active.mids[surface]=mid
     end
     self.active.mid=self.active.mid or mid;self.active.slotMids[i]=mid
     invoke(child,"SetMaterial",i,mid)
     need(api.same(api.call(child,"GetMaterial",i),mid),"material slot readback mismatch")
    end
   end
   need(api.call(child,"GetCollisionEnabled")==0,"collision changed")
   if replaceOriginal and mode=="full" then self.active.lease=Lease.new(api,parent,owner,log) end
   need(self.visibility(true),"replacement visibility not confirmed; preserving original")
   log("OVERLAY VERIFIED (API readback): "..mode.." sections="..#sections..(self.active.lease and "; original render suppressed" or "; original remains visible"))
  end)
  if not ok then
   log("ABORT: "..tostring(err))
   if self.active then release()
   elseif attemptedCreate then self.unsafe=true;log("UNTRACKED CREATE: cannot prove ownership; restart required") end
   return false,err
  end
  return true
 end
 return self
end
return B
