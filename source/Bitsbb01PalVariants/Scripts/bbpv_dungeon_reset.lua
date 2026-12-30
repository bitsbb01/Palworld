-- Dungeon reset: reversible loaded fixed-entrance cooldown. No saved timers modified.
local M={}
local options={300,600,0}
local labels={[300]="5 mins",[600]="10 mins",[0]="Full time"}
local function attempt(f,...)local ok,r=pcall(f,...);if ok then return r end end
local function get(o,k)return attempt(function()return o[k]end)end
local function call(o,k,...)local a=table.pack(...);return attempt(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function valid(o)return o~=nil and call(o,"IsValid")==true end
local function name(o)local n=valid(o) and call(o,"GetFullName");return type(n)=="string" and n or "" end
local function text(v)
 if type(v)=="number" or type(v)=="boolean" or type(v)=="string" then return tostring(v) end
 local n=name(v);if n~="" then return n end
 return "<"..type(v)..">"
end
local function read(path)
 local f=io.open(path,"rb");if not f then return 0 end
 local n=tonumber(f:read(20));f:close();return labels[n] and n or 0
end
local function save(path,n)
 local f=io.open(path,"wb");if not f then return false end
 local w=f:write(tostring(n));local c=f:close();return w and c and read(path)==n or false
end
local classes={"PalDungeonInstanceModel","PalDungeonEntranceModel","PalDungeonEntrance","PalDungeonManager","PalDungeonWorldManager","PalDungeonSpawner","PalDungeonModel","PalDungeonEntranceComponent","PalDungeonGameState"}
local function wanted(n)
 n=n:lower();return n:find("time",1,true) or n:find("reset",1,true) or n:find("respawn",1,true) or n:find("repop",1,true) or n:find("cooldown",1,true) or n:find("expire",1,true) or n:find("clear",1,true) or n:find("dead",1,true) or n:find("boss",1,true) or n:find("dungeon",1,true) or n:find("save",1,true)
end
local function props(object,log)
 local cls=call(object,"GetClass");local seen={};local count=0
 for depth=1,6 do
  if not valid(cls) or seen[name(cls)] then break end
  seen[name(cls)]=true
  call(cls,"ForEachProperty",function(prop)
   local pn=call(prop,"GetName")
   if type(pn)~="string" then pn=call(prop,"GetFName");pn=call(pn,"ToString") end
   if type(pn)=="string" and wanted(pn) and count<60 then
    count=count+1;log("DUNGEON FIELD "..pn.." = "..text(get(object,pn)))
   end
  end)
  cls=call(cls,"GetSuperStruct")
 end
end
local cooldown="RespawnCoolTimeMinutesAfterBossDefeated"
local function standalone()
 local h=attempt(require,"UEHelpers");local pc=h and attempt(h.GetPlayerController)
 if not valid(pc) or call(pc,"HasAuthority")~=true or call(pc,"IsLocalController")~=true then return false end
 local net=call(pc,"GetNetMode")
 if net~=nil then return net==0 or net=="Standalone" or net=="NM_Standalone" end
 return call(attempt(StaticFindObject,"/Script/Engine.Default__KismetSystemLibrary"),"IsStandalone",pc)==true
end
function M.eligible(o)
 local n=name(o)
 local v=get(o,cooldown)
 return n:match("^BP_DungeonFixedEntrance_[%w_]+_C ")~=nil and n:find("PersistentLevel",1,true)~=nil and call(o,"HasAuthority")==true and type(v)=="number" and v>=1 and v<=1440
end
function M.new(folder,log)
 local path=folder.."bbpv-dungeon-reset-preference.txt"
 local selection=read(path)
 local self={};local leases={};local count=0
 local function restore()
  for k,l in pairs(leases) do
   if not valid(l.o) then leases[k]=nil
   elseif get(l.o,cooldown)~=l.value then leases[k]=nil
   else
    local ok=pcall(function()l.o[cooldown]=l.old end)
    if ok and get(l.o,cooldown)==l.old then leases[k]=nil end
   end
  end
  count=0
 end
 function self.status()return labels[selection]..(selection==0 and " (vanilla)" or count>0 and (" ("..count.." entrances)") or " (waiting/test)")end
 function self.cleanup()restore()end
 function self.tick()
  if selection==0 or not standalone() then restore();return end
  local list=attempt(FindAllOf,"PalDungeonEntrance")
  if type(list)~="table" then return end
  local n=0
  for _,o in ipairs(list) do
   if M.eligible(o) then
    local k=call(o,"GetAddress")
    local current=get(o,cooldown)
    if k and not leases[k] and current~=selection/60 then
     local want=selection/60
     local ok=pcall(function()o[cooldown]=want end)
     if ok and get(o,cooldown)==want then
      leases[k]={o=o,old=current,value=want};log("DUNGEON cooldown readback "..current.." -> "..want.." minutes "..name(o))
     end
    end
    if k and leases[k] and get(o,cooldown)==selection/60 then n=n+1 end
   end
  end
  count=n
  for k,l in pairs(leases) do if not valid(l.o) then leases[k]=nil end end
 end
 function self.select(n)
  if not labels[n] then return false,"Invalid dungeon reset option" end
  local ok=save(path,n);if not ok then return false,"Save failed" end
  restore();selection=n;self.tick()
  return true,labels[n]..(n==0 and ": original cooldown restored" or ": loaded entrance cooldown test; next boss clear only")
 end
 function self.scan()
  local count=0
  for _,cls in ipairs(classes) do
   local rows=attempt(FindAllOf,cls)
   if type(rows)=="table" then
    log("DUNGEON CLASS "..cls.." count="..#rows)
    local shown=0
    for _,o in ipairs(rows) do
     if valid(o) and shown<4 and count<24 then
      shown=shown+1;count=count+1;log("DUNGEON OBJECT "..name(o));props(o,log)
     end
    end
   end
  end
  log("DUNGEON diagnostic complete objects="..count.." selection="..labels[selection].."; scan itself read-only")
  return true,"Dungeon scan logged; no changes"
 end
 -- Known publicly reported fixed-dungeon boss death hook; registration
 -- is conditional on a reflected function, and the callback only observes.
 function self.hooks()
  if self.hooked then return end
  local hook="/Script/Pal.PalDungeonInstanceModel:OnDeadBoss_ServerInternal"
  if not valid(attempt(StaticFindObject,hook)) or type(RegisterHook)~="function" then return end
  local ok=pcall(RegisterHook,hook,function()end,function(ctx)
   local o=call(ctx,"get")
   if valid(o) then log("DUNGEON boss-clear observed "..name(o));props(o,log) end
  end)
  if ok then self.hooked=true;log("DUNGEON read-only boss-clear hook registered") end
 end
 return self
end
return M
