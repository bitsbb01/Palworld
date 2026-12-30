-- Standalone tech reward multiplier: exact existing scalar settings, no crediting
-- of old levels or writes to the player's point balance.
local M={}
local function safe(f,...)local ok,r=pcall(f,...);if ok then return r end;return nil end
local function get(o,k)return safe(function()return o[k]end)end
local function call(o,k,...)local a=table.pack(...);return safe(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function addr(o)return call(o,"IsValid")==true and call(o,"GetAddress")or nil end
local fields={"technologyPointPerLevel","TechnologyPoint_UnlockFastTravel","bossTechnologyPointPerTowerBoss","bossTechnologyPointPerNormalBoss"}
local function context()
 local h=safe(require,"UEHelpers");local pc=h and safe(h.GetPlayerController)
 if not addr(pc)or (call(pc,"IsLocalPlayerController")~=true and call(pc,"IsLocalController")~=true) then return nil end
 local p=call(pc,"K2_GetPawn");if not addr(p)or call(p,"HasAuthority")~=true then return nil end
 local n=call(pc,"GetNetMode")
 if n~=0 and n~="NM_Standalone"and n~="Standalone"and(n~=nil or call(safe(StaticFindObject,"/Script/Engine.Default__KismetSystemLibrary"),"IsStandalone",p)~=true)then return nil end
 return addr(call(p,"GetWorld"))
end
local function objects()
 local result,seen={},{}
 local function offer(o)
  local a=addr(o);local name=call(o,"GetFullName")
  if a and not seen[a] and type(name)=="string"and (name:match("^BP_PalGameSetting_C ")or name:match("^PalGameSetting "))then seen[a]=true;result[#result+1]=o end
 end
 offer(safe(StaticFindObject,"/Game/Pal/Blueprint/System/BP_PalGameSetting.Default__BP_PalGameSetting_C"))
 offer(safe(StaticFindObject,"/Script/Pal.Default__PalGameSetting"))
 for _,cl in ipairs({"PalGameSetting","BP_PalGameSetting_C"})do local list=safe(FindAllOf,cl);for _,o in ipairs(type(list)=="table"and list or {})do offer(o)end end
 return result
end
local function good(v)return type(v)=="number"and v==math.floor(v)and v>=0 and v<=10000 end
function M.new(folder,log,api)
 local path=folder.."bbpv-tech-points.txt"
 local f=io.open(path,"r");local selected=f and tonumber(f:read(8))or 1;if f then f:close()end
 if not good(selected)or selected<1 or selected>5 then selected=1 end
 local self={};local lease={};local world;local paused=false;local state="Default"
 local function report(s)if s~=state then state=s;log("TECH POINTS "..s)end end
 local function write(o,k,v)local ok=pcall(function()o[k]=v end);return ok and get(o,k)==v end
 local function restore()
  local pending,conflict={},false
  for _,e in ipairs(lease)do
   if addr(e.o)==e.id then
    local v=get(e.o,e.k)
    if v==e.next then if not write(e.o,e.k,e.old)then pending[#pending+1]=e end
    elseif v~=e.old then conflict=true end
   end
  end
  lease=pending;world=nil
  if #pending>0 or conflict then paused=true;report("Restore conflict; not applied");return false end
  return true
 end
 function self.status()return state end
 function self.value()return selected end
 function self.tick()
  if paused then return end
  local w=api and api.context()or context()
  if not w or selected==1 then
   if restore()then report(selected==1 and "Default (1x)"or selected.."x | waiting for world")end
   return
  end
  if world and world~=w then if not restore()then return end end
  if #lease>0 then return end
  local list=api and api.objects()or objects()
  if #list==0 or #list>12 then report(selected.."x | settings unavailable");return end
  local pending={}
  for _,o in ipairs(list)do
   local id=addr(o)
   if id then
    for _,k in ipairs(fields)do
     local v=get(o,k)
     if good(v)and good(v*selected)then pending[#pending+1]={o=o,id=id,k=k,old=v,next=v*selected}end
    end
   end
  end
  local level=false;for _,e in ipairs(pending)do if e.k==fields[1] and e.old>0 then level=true end end
  if not level then report(selected.."x | level field unavailable");return end
  world=w
  for _,e in ipairs(pending)do
   lease[#lease+1]=e
   if not write(e.o,e.k,e.next)then if restore()then paused=true;report("Write failed; original restored")end;return end
   log("TECH POINTS "..e.k.." "..e.old.." -> "..e.next.." readback")
  end
  report(selected.."x | "..#lease.." fields verified")
 end
 function self.select(v)
  v=tonumber(v)
  if not good(v)or v<1 or v>5 then return false,"Choose 1x–5x"end
  if not restore()then return false,state end
  local out=io.open(path,"w");if not out then return false,"Save failed"end
  local ok=out:write(tostring(v));local closed=out:close();if not ok or not closed then return false,"Save failed"end
  selected=v;paused=false;self.tick();return true,state
 end
 function self.cleanup()if restore()and not paused then report(selected==1 and "Default (1x)"or selected.."x | waiting for world")end end
 return self
end
return M
