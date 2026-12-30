-- v0.4.4: persistent default-ON exact-target group, streaming-aware.
local M={}
local tileRoot="/Game/Pal/Maps/MainWorld_5/PL_MainWorld5/_Generated_/"
local mainTile=tileRoot.."MainGrid_L0_X-15_Y10_DL0"
local foliageTile=tileRoot.."Foliage_L0_X-15_Y10_DL0"
local function attempt(f,...) local ok,r=pcall(f,...);if ok then return r,true end;return nil,false,tostring(r) end
local function get(o,k)return attempt(function()return o[k]end)end
local function call(o,k,...)local a=table.pack(...);return attempt(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function valid(o)return o~=nil and call(o,"IsValid")==true end
local function addr(o)return valid(o) and call(o,"GetAddress") or nil end
local function name(o)local n=valid(o) and call(o,"GetFullName");return type(n)=="string" and n or "" end
local function xyz(v)
 local x,y,z=get(v,"X"),get(v,"Y"),get(v,"Z")
 if type(x)=="number" and type(y)=="number" and type(z)=="number" and math.abs(x)<1e8 and math.abs(y)<1e8 and math.abs(z)<1e8 then return {X=x,Y=y,Z=z} end
end
local function distance(a,b)
 if not a or not b then return math.huge end
 return math.sqrt((a.X-b.X)^2+(a.Y-b.Y)^2+(a.Z-b.Z)^2)
end
local function posstr(v)return v and string.format("%.2f,%.2f,%.2f",v.X,v.Y,v.Z) or "unknown" end
local function classify(n)
 if type(n)~="string" then return end
 local function exact(p)
  local a,b=n:find(p,1,true);if not a then return false end
  local rest=n:sub(b+1,b+1);return rest=="" or rest=="." or rest==":" or rest=="/"
 end
 if exact(mainTile) then return "MainGrid" end
 if exact(foliageTile) then return "Foliage" end
end
M.classify=classify
local function meshKind(n)
 local path=n:match("^StaticMesh (/Game/Pal/Model/Stage/.+)$")
 if not path then return false end
 local leaf=path:match("/([^/]+)$") or ""
 leaf=leaf:lower()
 return (leaf:find("rock",1,true) or leaf:find("cliff",1,true) or leaf:find("bigstone",1,true) or leaf:find("stone_",1,true))~=nil
end
local function localPawn()
 local ok,h=pcall(require,"UEHelpers");if not ok then return end
 local pc=attempt(h.GetPlayerController)
 if not valid(pc) or call(pc,"HasAuthority")~=true then return end
 if call(pc,"IsLocalController")~=true and call(pc,"IsLocalPlayerController")~=true then return end
 local p=call(pc,"K2_GetPawn");if not valid(p) then return end
 local net=call(pc,"GetNetMode")
 if net==0 or net=="Standalone" or net=="NM_Standalone" then return p,pc end
 if net~=nil then return end
 local lib=attempt(StaticFindObject,"/Script/Engine.Default__KismetSystemLibrary")
 if call(lib,"IsStandalone",p)==true then return p,pc end
end
local function enumerate()
 local seen,rows={},{}
 for _,class in ipairs({"StaticMeshComponent","InstancedStaticMeshComponent","HierarchicalInstancedStaticMeshComponent","PalFoliageISMComponent","PalFoliageISMComponentBase"}) do
  local arr=attempt(FindAllOf,class)
  if type(arr)=="table" then for _,c in ipairs(arr) do
   local a=addr(c)
   if a and not seen[a] then seen[a]=true;rows[#rows+1]=c end
  end end
 end
 return rows
end
local function staticMesh(c)
 local m=call(c,"GetStaticMesh")
 if valid(m) then return m,"getter" end
 m=get(c,"StaticMesh")
 if valid(m) then return m,"property" end
 return nil,"unavailable"
end
local function worldPos(c)
 return xyz(call(c,"K2_GetComponentLocation")) or xyz(call(c,"GetComponentLocation"))
end
local function inspect(c)
 if not valid(c) then return end
 local n=name(c);local owner=call(c,"GetOwner");local on=name(owner)
 local mesh=name(staticMesh(c))
 if not meshKind(mesh) then return end
 local tile=classify(n) or classify(on)
 if not tile then
  local x=owner
  for i=1,5 do
   x=call(x,"GetOuter");if not valid(x) then break end
   tile=classify(name(x));if tile then break end
  end
 end
 local class=n:match("^(%S+) ")
 local instanceCount=call(c,"GetInstanceCount")
 local instanced=type(instanceCount)=="number" or (class or ""):find("Instanced",1,true)~=nil or (class or ""):find("Foliage",1,true)~=nil
 return {component=c,componentName=n,owner=owner,ownerName=on,mesh=mesh,tile=tile,pos=worldPos(c),instanceCount=instanceCount,instanced=instanced,
  collision=call(c,"GetCollisionEnabled"),visible=call(c,"IsVisible")}
end
M.inspect=inspect
local function readTarget(folder)
 -- Plain text, exact identity, never executed. No default file/selection.
 local f=io.open(folder.."bbpv-starter-rock-target.txt","rb");if not f then return end
 local s=f:read(4097);f:close();if not s or #s>4096 then return end
 s=s:gsub("\r\n","\n"):gsub("\r","\n")
 local fields={}
 for line in s:gmatch("[^\n]+") do
  local k,v=line:match("^(%w+)=(.+)$")
  if not k or fields[k] or (k~="component" and k~="owner" and k~="mesh" and k~="position") then return end
  fields[k]=v
 end
 local x,y,z=(fields.position or ""):match("^([%-%.%d]+),([%-%.%d]+),([%-%.%d]+)$")
 local pos=xyz({X=tonumber(x),Y=tonumber(y),Z=tonumber(z)})
 if not pos or not fields.component or not fields.owner or not fields.mesh then return end
 if not classify(fields.component) and not classify(fields.owner) then return end
 if not fields.component:match("^StaticMeshComponent ") or not fields.owner:match("^StaticMeshActor ") or not meshKind(fields.mesh) then return end
 fields.pos=pos;return fields
end
M.readTarget=readTarget
-- 32 exact components whose X/Y match the live position and whose Z=0 in
-- the user's modified PAK. No fuzzy name matching or global mesh replacement.
local function readTargets(folder)
 local f=io.open(folder.."bbpv-starter-rock-targets.tsv","rb")
 if not f then local r=readTarget(folder);return r and {r} or nil,false end
 local data=f:read(65537);f:close()
 if not data or #data>65536 then return nil,true end
 local rows,seen={},{}
 for line in data:gmatch("[^\r\n]+") do
  local c,o,m,x,y,z=line:match("^([^|]+)|([^|]+)|([^|]+)|([%-%.%d]+),([%-%.%d]+),([%-%.%d]+)$")
  local pos=xyz({X=tonumber(x),Y=tonumber(y),Z=tonumber(z)})
  if not c or not pos or seen[c] or classify(c)~="MainGrid" or classify(o)~="MainGrid"
   or not c:match("^StaticMeshComponent ") or not o:match("^StaticMeshActor ") or not meshKind(m or "") then return nil,true end
  seen[c]=true;rows[#rows+1]={component=c,owner=o,mesh=m,pos=pos}
 end
 if #rows~=32 then return nil,true end
 return rows,true
end
M.readTargets=readTargets

local function match(r,t)
 return r and t and r.tile=="MainGrid" and not r.instanced and r.componentName==t.component and r.ownerName==t.owner and r.mesh==t.mesh and distance(r.pos,t.pos)<=10
end
M.match=match
local function identities(r)
 if not valid(r.component) or not valid(r.owner) then return false end
 return addr(call(r.component,"GetOwner"))==addr(r.owner) and name(r.component)==r.componentName and name(r.owner)==r.ownerName and name(staticMesh(r.component))==r.mesh
end
local function enum(x)return type(x)=="number" and x%1==0 and x>=0 and x<=6 end
-- State machine usable only for an exact verified individual StaticMeshActor.
local function restore(r)
 if not r then return true end
 local alive,known=call(r.component,"IsValid")
 if known and alive==false then return true end
 if not known or not identities(r) then return false end
 local c=r.component
 -- Restore visibility first, then collision. Do not touch descendants.
 if call(c,"IsVisible")~=r.oldVisible then
  local _,ok=call(c,"SetVisibility",r.oldVisible,false);if not ok or call(c,"IsVisible")~=r.oldVisible then return false end
 end
 if call(c,"GetCollisionEnabled")~=r.oldCollision then
  local _,ok=call(c,"SetCollisionEnabled",r.oldCollision);if not ok or call(c,"GetCollisionEnabled")~=r.oldCollision then return false end
 end
 return true
end

-- Read-only traces use the stock UE4SS line-trace calling convention.
-- Do not infer a removal target from a hit or change any object here.
local function deref(ref)
 if ref==nil then return nil end
 local o=call(ref,"Get")
 if valid(o) then return o end
 o=call(ref,"get")
 if valid(o) then return o end
 if valid(ref) and name(ref)~="" then return ref end
end
local function fmt(x)
 if x==nil then return "unknown" end
 return tostring(x)
end
local function traceReport(log,label,channel,h)
 local c=deref(get(h,"Component"))
 local actor=valid(c) and call(c,"GetOwner") or nil
 if not valid(actor) then actor=deref(get(h,"Actor")) end
 if not valid(actor) then
  local handle=get(h,"HitObjectHandle")
  actor=deref(get(handle,"ReferenceObject")) or deref(get(handle,"Actor"))
 end
 local mesh,source=staticMesh(c)
 log(string.format("STARTER TRACE %s channel=%d hit=%s impact=%s distance=%s item=%s face=%s element=%s",label,channel,fmt(get(h,"bBlockingHit")),posstr(xyz(get(h,"ImpactPoint")) or xyz(get(h,"Location"))),fmt(get(h,"Distance")),fmt(get(h,"Item")),fmt(get(h,"FaceIndex")),fmt(get(h,"ElementIndex"))))
 log("STARTER TRACE actor="..name(actor).." component="..name(c).." mesh="..name(mesh).." mesh_source="..source)
 if valid(c) then
  log("STARTER TRACE component_position="..posstr(worldPos(c)).." visibility="..fmt(call(c,"IsVisible")).." collision="..fmt(call(c,"GetCollisionEnabled")).." instance_count="..fmt(call(c,"GetInstanceCount")))
 end
 local x=valid(c) and c or actor
 for i=1,5 do
  x=call(x,"GetOuter")
  if not valid(x) then break end
  log("STARTER TRACE outer"..i.."="..name(x))
 end
end
local function lineTrace(lib,p,from,to,label,channel,log)
 local out={}
 local clear={R=0,G=0,B=0,A=0}
 local result,ok,err=call(lib,"LineTraceSingle",p,from,to,channel,false,{},0,out,true,clear,clear,0.0)
 if not ok then log("STARTER TRACE "..label.." channel="..channel.." invocation failed: "..tostring(err));return false end
 if result~=true then log("STARTER TRACE "..label.." channel="..channel.." no hit");return false end
 traceReport(log,label,channel,out)
 return true
end
local function cameraRay(pc)
 local manager=get(pc,"PlayerCameraManager")
 if not valid(manager) then return end
 local origin=xyz(call(manager,"GetCameraLocation"))
 local rot=call(manager,"GetCameraRotation")
 local pitch,yaw=get(rot,"Pitch"),get(rot,"Yaw")
 if not origin or type(pitch)~="number" or type(yaw)~="number" or math.abs(pitch)>1e5 or math.abs(yaw)>1e5 then return end
 local a,b=math.rad(pitch),math.rad(yaw)
 local d=3000
 return origin,{X=origin.X+d*math.cos(a)*math.cos(b),Y=origin.Y+d*math.cos(a)*math.sin(b),Z=origin.Z+d*math.sin(a)}
end

-- Guard the player's support before testing the removal. Both live trace
-- channels hit the same rock in the user's log. Require a known non-target.
local function safeSupport(p,pp,targets,log)
 local lib=attempt(StaticFindObject,"/Script/Engine.Default__KismetSystemLibrary")
 if not valid(lib) then return false end
 local blocked={};for _,t in ipairs(targets) do blocked[t.component]=true end
 local a={X=pp.X,Y=pp.Y,Z=pp.Z+30};local b={X=pp.X,Y=pp.Y,Z=pp.Z-550}
 local clear={R=0,G=0,B=0,A=0}
 for _,ch in ipairs({0,3}) do
  local out={}
  local hit,ok=call(lib,"LineTraceSingle",p,a,b,ch,false,{},0,out,true,clear,clear,0.0)
  local c=deref(get(out,"Component"));local n=name(c)
  if not ok or hit~=true or n=="" or blocked[n] then
   log("STARTER ROCK support check refused channel="..ch.." component="..n);return false
  end
 end
 return true
end
local center={X=-364267.84,Y=276640.52,Z=7867.90}
local function readEnabled(path)
 local f=io.open(path,"rb");if not f then return true end
 local s=f:read(20);f:close()
 -- An unreadable/invalid existing setting fails closed.
 return s=="on" or s=="on\n" or s=="on\r\n"
end
local function writeEnabled(path,enabled)
 local f=io.open(path,"wb");if not f then return false end
 local s=enabled and "on" or "off"
 local ok=f:write(s);local closed=f:close()
 if not ok or not closed then return false end
 local check=io.open(path,"rb");if not check then return false end
 local got=check:read(20);check:close();return got==s
end
function M.new(folder,log)
 local leases={}
 local self={}
 local setting=folder.."bbpv-starter-rock-enabled.txt"
 local _,groupInstalled=readTargets(folder)
 local enabled=groupInstalled and readEnabled(setting) or false
 local pending="waiting for area"
 local lastReason=nil
 local cooldown=0
 local suspended=false
 local function note(reason)
  pending=reason
  if reason~=lastReason then log("STARTER ROCK auto: "..reason);lastReason=reason end
 end
 local function prune()
  local kept={}
  for _,r in ipairs(leases) do
   local alive,known=call(r.component,"IsValid")
   if not (known and alive==false) then kept[#kept+1]=r end
  end
  leases=kept
 end
 local function restoreAll()
  local failed={}
  for i=#leases,1,-1 do
   local r=leases[i];if not restore(r) then r.active=false;failed[#failed+1]=r end
  end
  leases=failed
  if #leases==0 then return true end
  return false
 end
 local function restoreRuntime()
  if #leases==0 then return true,"Original passage" end
  if restoreAll() then log("STARTER ROCK group restore verified or components unloaded");return true,"Original passage restored" end
  log("STARTER ROCK group restore unverified: quit world to reset transient state");return false,"Restore incomplete; quit world"
 end
 local function savePreference(v)
  enabled=v;suspended=false
  if not groupInstalled then return true end
  local ok=writeEnabled(setting,v)
  if not ok then log("STARTER ROCK preference not saved; check Scripts permissions") end
  return ok
 end
 function self.status()
  for _,r in ipairs(leases) do if not r.active then return "Restore required" end end
  if suspended and enabled then return "ON (paused; see log)" end
  if groupInstalled then
   if not enabled then return #leases>0 and "OFF (restore pending)" or "OFF (original)" end
   if #leases==32 then return "ON (32 rocks hidden)" end
   return "ON ("..pending..")"
  end
  if #leases>0 then return "ON ("..#leases.." rocks)" end
  local targets=readTargets(folder)
  return targets and ("OFF ("..#targets.." exact rocks)") or "OFF - awaiting exact rock"
 end
 function self.restore()
  local saved=savePreference(false)
  local ok,msg=restoreRuntime()
  if not saved then msg=msg.."; preference not saved" end
  return ok,msg
 end
 function self.cleanup()
  -- Map transition clears transient leases but preserves preference.
  restoreRuntime()
  cooldown=2;pending="waiting for area";lastReason=nil;suspended=false
 end
 local function apply(auto)
  local p=localPawn();if not p then return false,"waiting for local world" end
  local targets,group=readTargets(folder);if not targets then return false,"invalid target list" end
  local playerPos=xyz(call(p,"K2_GetActorLocation"))
  local near=distance(playerPos,center)
  if not playerPos or (group and near>(auto and 15000 or 3000)) then return false,"waiting for area" end
  prune()
  local held={}
  for _,r in ipairs(leases) do
   if not r.active or not identities(r) or call(r.component,"IsVisible")~=false or call(r.component,"GetCollisionEnabled")~=0 then
    return false,"restore required; existing object changed"
   end
   held[r.componentName]=r
  end
  local wanted={};for _,t in ipairs(targets) do wanted[t.component]=t end
  local matched={}
  for _,c in ipairs(enumerate()) do
   local t=wanted[name(c)]
   if t then
    local r=inspect(c)
    if not match(r,t) or matched[t.component] then return false,"exact target mismatch or duplicate" end
    matched[t.component]=r
   end
  end
  local plan={}
  for _,t in ipairs(targets) do
   local r=matched[t.component];local old=held[t.component]
   if not r or not identities(r) or call(r.owner,"HasAuthority")~=true then return false,"waiting for all 32 targets" end
   if old then
    if addr(r.component)~=addr(old.component) then return false,"existing target identity changed" end
   else
    if (not group and distance(r.pos,playerPos)>2000) or r.visible~=true or not enum(r.collision) or r.collision==0 then
     return false,"target state not verified"
    end
    r.oldVisible,r.oldCollision=r.visible,r.collision;plan[#plan+1]=r
   end
  end
  if #plan==0 then return true,"32 rocks hidden" end
  -- Near the passage the player must stand on unaffected ground.
  -- Farther than 30m from its center the player cannot be on the group.
  if group and near<=3000 and not safeSupport(p,playerPos,targets,log) then return false,"move off rocks onto solid ground" end
  log("STARTER ROCK preflight verified "..#targets.." exact components; new="..#plan)
  local first=#leases+1
  for _,r in ipairs(plan) do
   leases[#leases+1]=r
   local _,ok=call(r.component,"SetVisibility",false,false)
   local cok=false
   if ok and call(r.component,"IsVisible")==false then
    local _;_,cok=call(r.component,"SetCollisionEnabled",0)
   end
   if not cok or call(r.component,"GetCollisionEnabled")~=0 or call(r.component,"IsVisible")~=false then
    log("STARTER ROCK apply failed "..r.componentName.."; rolling back new changes")
    local failed=false
    for i=#leases,first,-1 do
     if restore(leases[i]) then table.remove(leases,i) else leases[i].active=false;failed=true end
    end
    return false,failed and "restore required; partial rollback" or "apply failed; rolled back"
   end
   r.active=true;log("STARTER ROCK disabled "..r.componentName)
  end
  log("STARTER ROCK group ON verified "..#leases.." components")
  return true,#leases.." rocks hidden"
 end
 function self.toggle()
  if groupInstalled then
   if enabled then return self.restore() end
   local saved=savePreference(true)
   local ok,msg=apply(false);note(msg)
   if not ok and (msg:find("apply failed",1,true) or msg:find("restore required",1,true)) then suspended=true end
   if not saved then msg=msg.."; preference not saved" end
   -- Desired ON is retained even if the tile is not loaded yet.
   return true,ok and msg or ("Removal enabled; "..msg)
  end
  if #leases>0 then return restoreRuntime() end
  return apply(false)
 end
 function self.tick()
  if not groupInstalled or not enabled or suspended then return end
  if cooldown>0 then cooldown=cooldown-1;return end
  prune()
  if #leases==32 then
   for _,r in ipairs(leases) do
    if not r.active or not identities(r) or call(r.component,"IsVisible")~=false or call(r.component,"GetCollisionEnabled")~=0 then
     note("restore required; existing object changed");suspended=true;return
    end
   end
   return
  end
  local ok,msg=apply(true)
  note(msg)
  -- Back off failures to avoid repeating a costly scan each tick.
  if not ok then
   if msg:find("apply failed",1,true) or msg:find("restore required",1,true) then suspended=true else cooldown=1 end
  end
 end
 self.enabled=function()return enabled end
 function self.trace()
  local p,pc=localPawn()
  if not valid(p) or not valid(pc) then return false,"Enter a standalone world first" end
  local lib=attempt(StaticFindObject,"/Script/Engine.Default__KismetSystemLibrary")
  if not valid(lib) then
   local ok,h=pcall(require,"UEHelpers")
   if ok and type(h.GetKismetSystemLibrary)=="function" then lib=attempt(h.GetKismetSystemLibrary) end
  end
  if not valid(lib) then return false,"Trace library not available" end
  local pp=xyz(call(p,"K2_GetActorLocation"))
  if not pp then return false,"Player position unavailable" end
  log("STARTER TRACE v0.4.4 origin="..posstr(pp).." read only")
  local a,b=cameraRay(pc)
  local downA={X=pp.X,Y=pp.Y,Z=pp.Z+30}
  local downB={X=pp.X,Y=pp.Y,Z=pp.Z-550}
  local hits=0
  -- Query 0 is conventional visibility; query 3 is also used by a
  -- reticle mod in this user's log, but its exact mapping is unverified.
  for _,ch in ipairs({0,3}) do
   if a and b then
    if lineTrace(lib,p,a,b,"camera",ch,log) then hits=hits+1 end
   else log("STARTER TRACE camera unavailable") end
   if lineTrace(lib,p,downA,downB,"feet",ch,log) then hits=hits+1 end
  end
  log("STARTER TRACE completed hits="..hits.."; no writes")
  return true,"Trace logged: "..hits.." hits; send UE4SS.log"
 end
 function self.scan()
  local p=localPawn();if not p then return false,"Enter a standalone world first" end
  local pp=xyz(call(p,"K2_GetActorLocation"));if not pp then return false,"Player position not available" end
  log("STARTER ROCK v0.4.4 scan origin="..posstr(pp).." radius=20m (read only)")
  local hits,instanced,unknown,nearRaw= {},{},{},{}
  local counters={getter=0,property=0,unavailable=0,position=0,tile=0}
  local components=enumerate()
  for _,c in ipairs(components) do
   local m,source=staticMesh(c);counters[source]=counters[source]+1
   local pos=worldPos(c);if pos then counters.position=counters.position+1 end
   local cname=name(c);local own=name(call(c,"GetOwner"))
   local tile=classify(cname) or classify(own)
   if tile then counters.tile=counters.tile+1 end
   local d=distance(pos,pp)
   if d<=2500 or tile then nearRaw[#nearRaw+1]={componentName=cname,ownerName=own,mesh=name(m),pos=pos,d=d,tile=tile} end
   local r=inspect(c)
   if r then
    r.d=distance(r.pos,pp)
    if r.tile and r.instanced then instanced[#instanced+1]=r
    elseif r.tile and r.d<=3000 then hits[#hits+1]=r
    elseif not r.tile and r.d<=1500 then unknown[#unknown+1]=r end
   end
  end
  local function lines(list,max,kind)
   table.sort(list,function(a,b)return a.d<b.d end)
   for i=1,math.min(#list,max) do
    local r=list[i];log(string.format("STARTER ROCK %s tile=%s distance=%.0f position=%s visible=%s collision=%s instances=%s",kind,r.tile or "unknown",r.d,posstr(r.pos),tostring(r.visible),tostring(r.collision),tostring(r.instanceCount)))
    log("  component="..r.componentName.."\n  owner="..r.ownerName.."\n  mesh="..r.mesh)
   end
  end
  lines(hits,50,"PLACED");lines(unknown,20,"UNVERIFIED TILE");lines(instanced,32,"INSTANCED")
  -- Bounds-overlap query only on tile-matched instanced components, never modify them.
  for i=1,math.min(#instanced,32) do
   local r=instanced[i]
   local indexes,ok=call(r.component,"GetInstancesOverlappingSphere",pp,2000,true)
   if ok and indexes then
    local vals={}
    if type(indexes)=="table" then for _,j in ipairs(indexes) do if type(j)=="number" then vals[#vals+1]=j end;if #vals>=40 then break end end
    else call(indexes,"ForEach",function(_,v)local j=type(v)=="number" and v or call(v,"get");if type(j)=="number" then vals[#vals+1]=j end;return #vals>=40 end) end
    log("STARTER ROCK instance overlap "..r.componentName.." indices="..table.concat(vals,","))
   else log("STARTER ROCK instance overlap unavailable "..r.componentName) end
  end
  table.sort(nearRaw,function(a,b)return a.d<b.d end)
  for i=1,math.min(40,#nearRaw) do
   local r=nearRaw[i]
   log(string.format("STARTER RAW tile=%s distance=%.0f position=%s component=%s owner=%s mesh=%s",r.tile or "unknown",r.d,posstr(r.pos),r.componentName,r.ownerName,r.mesh))
  end
  log(string.format("STARTER RAW counters getter=%d property=%d no_mesh=%d positions=%d tile_names=%d nearby_or_tile=%d",counters.getter,counters.property,counters.unavailable,counters.position,counters.tile,#nearRaw))
  log(string.format("STARTER ROCK scan complete: components=%d nearby placed=%d nearby unverified=%d tile instanced=%d; no writes",#components,#hits,#unknown,#instanced))
  return true,"Scan logged: "..#hits.." placed / "..#instanced.." instanced groups"
 end
 return self
end
return M
