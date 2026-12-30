-- Fixed, standalone base radius. No level-based growth or save editing.
-- Read the stock default solely as a reference; modify only verified live native camp models.
local M={}
local function try(f,...)if type(f)~="function" then return end;local o,r=pcall(f,...);if o then return r end end
local function get(o,k)return try(function()return o[k]end)end
local function call(o,k,...)local a=table.pack(...);return try(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function valid(o)return call(o,"IsValid")==true end
local function finite(n)return type(n)=="number" and n==n and math.abs(n)<math.huge end
local function near(a,b)return finite(a) and finite(b) and math.abs(a-b)<.1 end
local function list(k)local a=try(FindAllOf,k);return type(a)=="table" and a or {}end
local function localWorld()
 local h=try(require,"UEHelpers");local pc=h and try(h.GetPlayerController)
 if not valid(pc) or (call(pc,"IsLocalController")~=true and call(pc,"IsLocalPlayerController")~=true) or call(pc,"HasAuthority")~=true then return false end
 local n=call(pc,"GetNetMode")
 if n==0 or n=="NM_Standalone" or n=="Standalone" then return valid(call(pc,"K2_GetPawn")) end
 if n~=nil then return false end
 local p=call(pc,"K2_GetPawn")
 return valid(p) and call(try(StaticFindObject,"/Script/Engine.Default__KismetSystemLibrary"),"IsStandalone",p)==true
end
function M.radius(base,m)
 assert(finite(base) and base>0 and finite(m) and m>=1 and m<=5)
 return base*m
end
function M.clampStep(v)
 if not finite(v) then return 1 end
 return math.min(5,math.max(1,math.floor(v*4+.5)/4))
end
function M.new(folder,log)
 local path=folder.."bbpv-base-radius-v2.txt" -- New explicit applied choice; ignore obsolete planned-only file.
 local function read()
  local f=io.open(path,"r");if not f then return 1 end
  local v=tonumber(f:read(24));f:close()
  return finite(v)and v>=1 and v<=5 and M.clampStep(v)==v and v or 1
 end
 local function save(v)
  local f=io.open(path,"w");if not f then return false end
  local w=f:write(tostring(v));local c=f:close()
  return w and c and read()==v
 end
 local cur=read()
 local self={};local leases={};local observed={};local paused=false;local baseline;local state=cur==1 and "Vanilla (1x)" or string.format("%.2fx saved | waiting for base",cur)
 local function note(s)if state~=s then state=s;log("BASE RADIUS "..s)end end
 local function write(o,k,v)
  local ok=pcall(function()o[k]=v end)
  return ok and near(get(o,k),v)
 end
 local function restore()
  local pending={};local conflict=false
  for _,l in pairs(leases) do
   if valid(l.o) then
    local live=get(l.o,l.k)
    if near(live,l.applied) then
     if not write(l.o,l.k,l.old) then pending[#pending+1]=l end
    elseif not near(live,l.old) then conflict=true end
   end
  end
  leases=pending;observed={};baseline=nil
  if #pending>0 then paused=true;note("Restore pending; no further writes");return false end
  if conflict then log("BASE RADIUS external change preserved; original values not overwritten")end
  return true
 end
 local function apply(o,k,old,target,kind)
  local id=call(o,"GetAddress");if not id then return false end
  for _,l in ipairs(leases) do
   if l.id==id and l.k==k then
    if not valid(l.o) or not near(get(o,k),l.applied) then paused=true;note("External change; restoring unconflicted values");return false end
    return true
   end
  end
  local l={o=o,id=id,k=k,old=old,applied=target,kind=kind}
  leases[#leases+1]=l
  if not near(get(o,k),target) and not write(o,k,target) then
   paused=true;note("Native "..k.." write failed");return false
  end
  log(string.format("BASE RADIUS %s %s %.1f -> %.1f cm; property readback verified",kind,k,old,target))
  return true
 end
 local function settings()
  local out,seen={},{}
  for _,o in ipairs(list("BP_PalGameSetting_C"))do
   local id=valid(o) and call(o,"GetAddress")
   local n=get(o,"BaseCampAreaRange")
   if id and not seen[id] and finite(n) and n>=100 and n<=100000 then seen[id]=true;out[#out+1]=o end
  end
  return out
 end
 function self.value()return cur end
 function self.status()return state end
 function self.plan(v)
  v=M.clampStep(v)
  if v>1 and not localWorld() then return false,"Enter a standalone world first" end
  if not restore() then return false,state end
  if not save(v) then paused=false;return false,"Could not save radius preference" end
  cur=v;paused=false
  note(v==1 and "Vanilla (1x)" or string.format("%.2fx selected; awaiting verified base",v))
  if v>1 then self.tick() end
  return true,state
 end
 function self.cleanup()restore();if #leases==0 then paused=false;note(cur==1 and "Vanilla (1x)"or string.format("%.2fx saved | waiting for base",cur))end end
 function self.tick()
  if cur==1 or paused or not localWorld() then
   if #leases>0 then restore()end
   if not paused then note(cur==1 and "Vanilla (1x)" or "Waiting for standalone world")end
   return
  end
  -- Refresh model list without treating an uninitialized/new instance as a vanilla baseline.
  local ss=settings()
  if #ss==0 or #ss>8 then note("Waiting for native radius defaults");return end
  if not baseline then
   local n=get(ss[1],"BaseCampAreaRange")
   for _,s in ipairs(ss)do if not near(get(s,"BaseCampAreaRange"),n) then note("Conflicting native defaults; not changed");return end end
   if n<100 or n>20000 then note("Unrecognized native radius; not changed");return end
   baseline=n
  end
  local target=M.radius(baseline,cur)
  -- The native camp may already have grown with the base level: e.g. 8750
  -- when the default is 3500. Verify the model's own range independently.
  -- Keep its actual previous size for rollback. Never edit the global default.
  local num,detected,larger,seen=0,0,0,{}
  for _,m in ipairs(list("PalBaseCampModel")) do
   local id=valid(m) and call(m,"GetAddress")
   local raw=get(m,"AreaRange")
   local full=call(m,"GetFullName")
   local g=call(m,"GetRange")
   if id and not seen[id] and not (type(full)=="string" and full:find("Default__",1,true)) and finite(raw) and raw>=100 and raw<=100000 then
    seen[id]=true;detected=detected+1
    local l
    for _,entry in ipairs(leases)do if entry.id==id then l=entry;break end end
    if l and (not near(raw,l.applied) or not near(g,l.applied))then
     paused=true;restore();note("Camp modified externally; paused");return
    end
    if near(g,raw) then
     if raw>target+.1 and not l then
      larger=larger+1 -- never shrink a naturally larger existing base
     elseif l then num=num+1
     else
      local initial=observed[id]
      if initial and near(initial,raw) then
       if not apply(m,"AreaRange",raw,target,"camp")then restore();return end
       if not near(call(m,"GetRange"),target) then paused=true;restore();note("GetRange mismatch; radius restored");return end
       observed[id]=target;num=num+1
      else observed[id]=raw;log("BASE RADIUS observed native camp radius "..tostring(raw).." cm; target "..target)end
     end
    else
     log("BASE RADIUS camp rejected: AreaRange="..tostring(raw).." GetRange="..tostring(g))
    end
   end
  end
  for id in pairs(observed)do if not seen[id] then observed[id]=nil end end
  note(string.format("%.2fx | %d/%d camps | %.0fm%s",cur,num,detected,target/100,larger>0 and (" | "..larger.." larger kept") or ""))
 end
 function self.scan()
  for _,s in ipairs(settings()) do log("BASE RADIUS default="..tostring(get(s,"BaseCampAreaRange")))end
  local n=0;for _,m in ipairs(list("PalBaseCampModel"))do if valid(m) and n<40 then n=n+1;log("BASE RADIUS model "..n.." AreaRange="..tostring(get(m,"AreaRange")).." GetRange="..tostring(call(m,"GetRange")))end end
  log("BASE RADIUS scan "..n.." camps; selection "..cur.."x; "..state)
 end
 return self
end
return M
