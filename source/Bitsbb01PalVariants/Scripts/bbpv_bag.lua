-- Pouch weight lease, standalone only. Never changes save data or character stats.
local M={}
local weights={250,500,1500,3000}
local function try(f,...)if type(f)~="function" then return nil end;local ok,r=pcall(f,...);if ok then return r end end
local function get(o,k)return try(function()return o[k]end)end
local function call(o,k,...)local a=table.pack(...);return try(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function valid(o)return o~=nil and call(o,"IsValid")==true end
local function file(p)local f=io.open(p,"rb");if f then f:close();return true end;return false end
local function read(p)local f=io.open(p,"rb");if not f then return nil end;local s=f:read(24);f:close();return s end
local function save(p,b)local f=io.open(p,"wb");if not f then return false end;local w=f:write(b);local c=f:close();return w and c and read(p)==b end
function M.new(root,folder,log)
 local path=folder.."bbpv-bag-mode.txt";local mode=read(path) or "Stacked"
 if mode~="Stacked" and mode~="Largest" then mode="OFF" end
 local self={};local leases={};local last=0;local paused=false;local state="Waiting for inventory"
 local function report(msg)if state~=msg then state=msg;log("BAG "..msg) end end
 local function blocked()return file(root.."BagWeightBonus/Scripts/main.lua") end
 local function restore()
  local pending={}
  for _,l in ipairs(leases) do
   if valid(l.o) and get(l.o,"DefaultMaxInventoryWeight")==l.applied then
    pcall(function()l.o.DefaultMaxInventoryWeight=l.base end)
    if get(l.o,"DefaultMaxInventoryWeight")~=l.base then pending[#pending+1]=l end
   end
  end
  leases=pending;last=0
  if #pending>0 then paused=true;log("BAG restore failed; restart to clear runtime setting");return false end
  return true
 end
 local function player()
  local h=try(require,"UEHelpers");local pc=h and try(h.GetPlayerController)
  if not valid(pc) or call(pc,"HasAuthority")~=true or call(pc,"IsLocalController")~=true then return nil end
  local net=call(pc,"GetNetMode")
  if net~=0 and net~="NM_Standalone" and net~="Standalone" then
   if net~=nil then return nil end
   local p=call(pc,"K2_GetPawn")
   local lib=try(StaticFindObject,"/Script/Engine.Default__KismetSystemLibrary")
   if not valid(p) or call(lib,"IsStandalone",p)~=true then return nil end
  end
  local ps=get(pc,"PlayerState");if not valid(ps) then return nil end
  return call(ps,"GetInventoryData")
 end
 local function tally(inv)
  if not valid(inv) then return nil end
  local sum,max=0,0
  for i,w in ipairs(weights) do
   local key=try(FName,string.format("AdditionalInventory_%03d",i))
   if key==nil then return nil end
   local n=call(inv,"CountItemNum",key)
   if type(n)~="number" or n<0 then local yes=call(inv,"IsExistItem",key);if type(yes)~="boolean" then return nil end;n=yes and 1 or 0 end
   if n>0 then sum=sum+w;max=w end
  end
  return mode=="Largest" and max or sum
 end
 function self.status()return {mode=mode,bonus=last,blocked=blocked(),paused=paused,message=state} end
 function self.next()
  if blocked() then return false,"Remove old BagWeightBonus from active Mods first" end
  if not restore() then return false,"Restart required to clear old setting" end
  local next=mode=="OFF" and "Stacked" or mode=="Stacked" and "Largest" or "OFF"
  if not save(path,next) then return false,"Cannot save pouch setting" end
  mode=next;paused=false;return true,"Pouch bonus: "..mode
 end
 function self.cleanup()restore() end
 function self.tick()
  if mode=="OFF" or blocked() or paused then restore();return end
  local inv=player();local bonus=tally(inv)
  if bonus==nil then restore();report("Waiting for standalone inventory / pouch detection");return end
  if bonus==0 then restore();report("No qualifying pouch owned");return end
  if #leases>0 then
   for _,l in ipairs(leases) do
    if not valid(l.o) or get(l.o,"DefaultMaxInventoryWeight")~=l.applied then
     restore();paused=true;log("BAG paused: setting changed externally");return
    end
   end
   if bonus==last then return end
   if not restore() then return end
  end
  local objects=try(FindAllOf,"BP_PalGameSetting_C");if type(objects)~="table" or #objects==0 then objects=try(FindAllOf,"PalGameSetting") end
  local found={};local seen={}
  for _,o in ipairs(type(objects)=="table" and objects or {}) do
   local a=call(o,"GetAddress");local base=get(o,"DefaultMaxInventoryWeight")
   if valid(o) and a and not seen[a] and type(base)=="number" and base>0 and base<100000 then
    seen[a]=true;found[#found+1]={o=o,base=base,applied=base+bonus}
   end
  end
  if #found<1 or #found>8 then report("No unambiguous PalGameSetting object");return end
  for _,l in ipairs(found) do
   leases[#leases+1]=l
   local ok=pcall(function()l.o.DefaultMaxInventoryWeight=l.applied end)
   if not ok or get(l.o,"DefaultMaxInventoryWeight")~=l.applied then restore();paused=true;log("BAG write verification failed");return end
  end
  last=bonus;call(inv,"OnRep_maxInventoryWeight");report("Applied +"..bonus.." to native weight formula; GetMaxItemWeight="..tostring((call(inv,"GetMaxItemWeight"))))
 end
 return self
end
return M
