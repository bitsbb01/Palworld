-- Session-scoped revive timer and saved (next restart) title settings preferences.
local M={}
local function try(f,...) local ok,r=pcall(f,...);if ok then return r end end
local function get(o,k)return try(function()return o[k]end)end
local function call(o,k,...)local a=table.pack(...);return try(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function valid(o)return call(o,"IsValid")==true end
local function num(n)return type(n)=="number" and n==n and math.abs(n)<math.huge end
local function near(a,b)return num(a) and math.abs(a-b)<0.0001 end
local function solo()
 local h=try(require,"UEHelpers");local pc=h and try(h.GetPlayerController)
 if not valid(pc) or call(pc,"IsLocalController")~=true or call(pc,"HasAuthority")~=true then return false end
 local p=call(pc,"K2_GetPawn");if not valid(p) then return false end
 local n=call(pc,"GetNetMode")
 return n==0 or n=="NM_Standalone" or n=="Standalone" or
 (n==nil and call(try(StaticFindObject,"/Script/Engine.Default__KismetSystemLibrary"),"IsStandalone",p)==true)
end
function M.new(folder,log)
 local self={};local selected=false;local leases={};local status="Vanilla (10 min)"
 local path=folder.."bbpv-phase2-title.txt"
 local f=io.open(path,"r");local persisted=f and f:read(8)=="on" or false;if f then f:close()end
 local active=persisted
 local wp=folder.."bbpv-phase2-work.txt"
 local wf=io.open(wp,"r");local work=wf and wf:read(8)=="on" or false;if wf then wf:close()end
 local workAtLaunch=work
 local function report(s)if s~=status then status=s;log("PALBOX REVIVE "..s)end end
 local function restore()
  local pending={}
  for _,l in ipairs(leases) do
   if valid(l.o) and near(get(l.o,"PalBoxReviveTime"),2.5) then
    try(function()l.o.PalBoxReviveTime=l.old end)
    if not near(get(l.o,"PalBoxReviveTime"),l.old) then pending[#pending+1]=l end
   end
  end
  leases=pending
  return #leases==0
 end
 function self.reviveStatus()return status end
 function self.reviveToggle()
  if selected or #leases>0 then selected=false;local ok=restore();report(ok and "Vanilla (10 min)" or "Restore pending");return ok,status end
  if not solo() then return false,"Enter a standalone world first" end
  selected=true;report("2.5 min selected; verifying");return true,status
 end
 function self.tick()
  if not selected then if #leases>0 then restore()end;return end
  if not solo() then selected=false;restore();report("Vanilla / context lost");return end
  local rows=try(FindAllOf,"BP_PalGameSetting_C")
  if type(rows)~="table" then report("Native revive field unavailable");return end
  local verified={}
  for _,o in ipairs(rows)do
   local n=valid(o) and get(o,"PalBoxReviveTime")
   if near(n,10) or near(n,2.5) then verified[#verified+1]=o end
  end
  if #verified==0 or #verified>8 then report("Native 10-min field not verified");return end
  for _,o in ipairs(verified)do
   local id=call(o,"GetAddress");local known=false
   if id then
    for _,l in ipairs(leases)do if l.id==id then known=true;if not near(get(o,"PalBoxReviveTime"),2.5) then selected=false;restore();report("External change; paused");return end end end
    if not known and near(get(o,"PalBoxReviveTime"),10) then
     leases[#leases+1]={o=o,id=id,old=10}
     try(function()o.PalBoxReviveTime=2.5 end)
     if not near(get(o,"PalBoxReviveTime"),2.5) then selected=false;restore();report("Write rejected; restored");return end
    end
   end
  end
  if #leases>0 then report("2.5 min | native readback")else report("No new native value written")end
 end
 function self.cleanup()selected=false;restore();report("Vanilla / session ended")end
 function self.titleActive()return active end
 function self.titleStatus()return (persisted and "ON" or "OFF")..(persisted~=active and " (restart)" or "")end
 function self.titleToggle()
  local f=io.open(path,"w");if not f then return false,"Cannot save title settings"end
  local ok=f:write(persisted and "off" or "on");local c=f:close();if not ok or not c then return false,"Cannot save title settings"end
  persisted=not persisted;return true,"Restart, then open world settings"
 end
 function self.workActive()return workAtLaunch end
 function self.workStatus()return (work and "2x preset" or "Original")..(work~=workAtLaunch and " (restart)" or "")end
 function self.workToggle()
  local f=io.open(wp,"w");if not f then return false,"Cannot save work preset"end
  local w=f:write(work and "off" or "on");local c=f:close();if not w or not c then return false,"Cannot save work preset"end
  work=not work;return true,"Restart; open World Settings > Work Speed and confirm"
 end
 function self.scan()
  if not solo()then return false,"Enter a standalone world first"end
  local rows=try(FindAllOf,"BP_PalGameSetting_C") or {}
  for i,o in ipairs(rows)do if i<=8 and valid(o)then log("PHASE2 GAME SETTING "..tostring(call(o,"GetFullName")).." revive="..tostring(get(o,"PalBoxReviveTime")).." radius="..tostring(get(o,"BaseCampAreaRange")))end end
  return true,"Setting evidence written to UE4SS.log"
 end
 return self
end
return M
