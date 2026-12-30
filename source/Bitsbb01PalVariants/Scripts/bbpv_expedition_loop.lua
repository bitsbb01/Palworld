-- Optional repeat controller. Native mission timers, native reward collection.
-- No reward/container writes, inventory grants, offline rewards or startup hooks.
local M={}
local hook="/Script/Pal.PalMapObjectCharacterTeamMissionModel:RequestStartMission_ServerInternal"
local function safe(f,...)local ok,r=pcall(f,...);if ok then return r end end
local function get(o,k)return safe(function()return o[k]end)end
local function call(o,k,...)local a=table.pack(...);return safe(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function valid(o)return o~=nil and call(o,"IsValid")==true end
local function addr(o)return valid(o) and call(o,"GetAddress") or nil end
local function guid(g)
 local a,b,c,d=get(g,"A"),get(g,"B"),get(g,"C"),get(g,"D")
 if math.type(a)~="integer" or math.type(b)~="integer" or math.type(c)~="integer" or math.type(d)~="integer" or (a|b|c|d)==0 then return nil end
 return string.format("%08X-%08X-%08X-%08X",a&0xffffffff,b&0xffffffff,c&0xffffffff,d&0xffffffff)
end
local function context()
 local h=safe(require,"UEHelpers");local pc=h and safe(h.GetPlayerController)
 if not valid(pc) or call(pc,"IsLocalPlayerController")~=true then return nil end
 local pawn=call(pc,"K2_GetPawn")
 if not valid(pawn) or call(pawn,"HasAuthority")~=true then return nil end
 local mode=call(pc,"GetNetMode")
 if mode~=0 and mode~="Standalone" and mode~="NM_Standalone" and (mode~=nil or call(safe(StaticFindObject,"/Script/Engine.Default__KismetSystemLibrary"),"IsStandalone",pawn)~=true) then return nil end
 local world=addr(call(pawn,"GetWorld"));local ps=get(pc,"PlayerState")
 if not world or not valid(ps) then return nil end
 local uid=guid(get(ps,"PlayerUId"));local pid=get(ps,"PlayerId")
 if type(pid)~="number" then pid=call(ps,"GetPlayerId") end
 if not uid or math.type(pid)~="integer" then return nil end
 return {world=world,uid=uid,pid=pid}
end
local function key(m)
 if not valid(m) then return nil end
 local class=call(call(m,"GetClass"),"GetFullName")
 if type(class)~="string" or not class:find("PalMapObjectCharacterTeamMissionModel",1,true) then return nil end
 local base=call(m,"GetBaseCampModelBelongTo")
 if not valid(base) then return nil end
 local b=guid(get(base,"ID")) or guid(call(base,"GetId"))
 local s=guid(call(m,"GetModelInstanceId"))
 return b and s and b.."/"..s
end
local function mission(m)
 local mid=call(get(m,"TargetMissionId"),"ToString")
 return type(mid)=="string" and mid:match("^[%w_]+$") and mid~="None" and mid or nil
end
local function empty(m)
 local mod=call(m,"GetItemContainerModule");if not valid(mod) then return nil end
 local box=call(mod,"GetContainer");if not valid(box) then return nil end
 local n=call(box,"Num");if math.type(n)~="integer" or n<0 or n>512 then return nil end
 for i=0,n-1 do
  local slot=call(box,"Get",i)
  if not valid(slot) then return nil end
  local e=call(slot,"IsEmpty")
  if e==false then return false end
  if e~=true then return nil end
 end
 return true
end
function M.new(log)
 local self={};local presets={1,3,5,10,0};local selected=1
 local hooked=false;local internal=false;local active;local message="Off (one native run)"
 local function say(s) if s~=message then message=s;log("EXPEDITION LOOP "..s) end end
 local function stop(s) active=nil;selected=1;say(s or "Off (one native run)") end
 function self.status()return message end
 function self.count()return selected==0 and "Unlimited (session)" or tostring(selected).."x" end
 function self.cleanup()stop("Off after world change")end
 function self.stop()stop("Stopped; current run unchanged");return true,message end
 local function manual(c,p)
  if internal or selected==1 then return end
  local ctx=context();if not ctx or call(p,"get")~=ctx.pid then return end
  local m=call(c,"get");local k=key(m)
  if not k or get(m,"State")~=1 then return end
  local mid=mission(m);if not mid then return end
  if active then
   if active.key==k then stop("Manual start; previous loop stopped") end
   return
  end
  active={model=m,key=k,world=ctx.world,uid=ctx.uid,pid=ctx.pid,mid=mid,phase="starting",time=os.time(),done=0,target=selected}
  say("Waiting for native start")
 end
 function self.next()
  local v=1;for i,n in ipairs(presets)do if selected==n then v=presets[i%#presets+1];break end end
  if active then active=nil end
  if v==1 then stop();return true,message end
  if not context() then stop("Load a single-player world first");return false,message end
  if not hooked then
   if not valid(safe(StaticFindObject,hook)) then stop("Native start function unavailable");return false,message end
   local ok,err=pcall(RegisterHook,hook,function(c,p) local success,e=pcall(manual,c,p);if not success then stop("Manual start hook refused");log(tostring(e))end end)
   if not ok then stop("Native start hook unavailable");log(tostring(err));return false,message end
   hooked=true
  end
  selected=v;say("Armed; start a mission normally");return true,message
 end
 local function restart(a)
  local m=a.model
  -- Must have observed the prior native Reward state, then an empty native box,
  -- and no independently selected different mission.
  if empty(m)~=true then return false end
  local old=get(m,"State");if old~=0 and old~=1 and old~=3 then return false end
  local mid=mission(m);if mid and mid~=a.mid then return false end
  internal=true
  local ok,err=pcall(function()
   m.TargetMissionId=FName(a.mid)
   if mission(m)~=a.mid then error("Mission ID not verified") end
   m.State=1
   if get(m,"State")~=1 then error("Ready state not verified") end
   m:RequestSelectAuto_ServerInternal(a.pid)
   if get(m,"State")~=1 or mission(m)~=a.mid then error("Native selection changed")end
   m:RequestStartMission_ServerInternal(a.pid)
  end)
  internal=false
  if not ok then log("EXPEDITION LOOP native restart refused: "..tostring(err));return false end
  return get(m,"State")==2 and mission(m)==a.mid
 end
 function self.tick()
  if not active then return end
  local a=active;local ctx=context()
  if not ctx or ctx.world~=a.world or ctx.uid~=a.uid or ctx.pid~=a.pid or key(a.model)~=a.key then stop("World or station changed; stopped");return end
  local state=get(a.model,"State");local mid=mission(a.model)
  if mid and mid~=a.mid then stop("Different mission; stopped");return end
  if a.phase=="starting" then
   if state==2 and mid==a.mid then a.phase="running";say("Running 1 / "..(a.target==0 and "unlimited" or a.target))
   elseif os.time()-a.time>12 then stop("Native mission did not start") end
  elseif a.phase=="running" then
   if state==3 and (not mid or mid==a.mid) then
    a.done=a.done+1
    if a.target~=0 and a.done>=a.target then stop("Completed "..a.done.." runs; collect final reward");return end
    a.phase="reward";a.time=os.time();a.emptyReads=0;say("Collect native reward to repeat")
   elseif state~=2 then stop("Mission cancelled or state changed")end
  elseif a.phase=="reward" then
   if state~=3 and state~=0 and state~=1 then stop("Unexpected state; stopped");return end
   if empty(a.model)==true then
    a.emptyReads=a.emptyReads+1
    if a.emptyReads>=2 and os.time()-a.time>=2 then
     if restart(a) then a.phase="running";say("Running "..(a.done+1).." / "..(a.target==0 and "unlimited" or a.target))
     else stop("Restart not verified; use native menu")end
    end
   else a.emptyReads=0 end
  end
 end
 return self
end
return M
