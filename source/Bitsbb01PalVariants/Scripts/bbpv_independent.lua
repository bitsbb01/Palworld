-- Original runtime options. Standalone only; readback and conditional restoration.
local M={}
local function try(f,...)if type(f)~="function" then return nil end;local ok,r=pcall(f,...);if ok then return r end end
local function call(o,k,...)local a=table.pack(...);return try(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function get(o,k)return try(function()return o[k]end)end
local function near(a,b) return type(a)=="number" and type(b)=="number" and math.abs(a-b)<=math.max(0.000001,math.abs(b)*0.000001) end
local function valid(o)return o and call(o,"IsValid")==true end
local function read(p)local f=io.open(p,"r");if not f then return nil end;local v=f:read(30);f:close();return tonumber(v)end
local function save(p,v)local f=io.open(p,"w");if not f then return false end;local w=f:write(tostring(v));local c=f:close();return w and c and read(p)==v end
local function standalone()
 local h=try(require,"UEHelpers");local pc=h and try(h.GetPlayerController)
 if not valid(pc) or call(pc,"HasAuthority")~=true or call(pc,"IsLocalController")~=true then return false end
 local n=call(pc,"GetNetMode")
 if n==0 or n=="NM_Standalone" or n=="Standalone" then return true end
 if n~=nil then return false end
 local pawn=call(pc,"K2_GetPawn")
 return valid(pawn) and call(try(StaticFindObject,"/Script/Engine.Default__KismetSystemLibrary"),"IsStandalone",pawn)==true
end
function M.new(folder,log)
 local self={};local choices={rare={0,1,2,5},beds={1,2,3,5}}
 local selected={rare=read(folder.."bbpv-lucky-rate.txt") or 0,beds=read(folder.."bbpv-bed-rate.txt") or 1}
 local paths={rare=folder.."bbpv-lucky-rate.txt",beds=folder.."bbpv-bed-rate.txt"}
 local leases={rare={},beds={}};local paused={};local bedCount=0;local bedEvidence={};local bedWaiting=true
 for k,values in pairs(choices) do local allowed=false;for _,v in ipairs(values) do if selected[k]==v then allowed=true end end;if not allowed then selected[k]=values[1] end end
 local function close(k)
  local remained={}
  for _,l in pairs(leases[k]) do
   if valid(l.o) and near(get(l.o,l.field),l.value) then
    try(function()l.o[l.field]=l.old end)
    if not near(get(l.o,l.field),l.old) then remained[#remained+1]=l end
   end
  end
  leases[k]=remained
  if #remained>0 then paused[k]=true;return false end
  return true
 end
 local function change(k,o,field,value)
  local old=get(o,field);if type(old)~="number" or old~=old or type(value)~="number" then return false end
  local a=call(o,"GetAddress");if not a then return false end
  for _,l in ipairs(leases[k]) do if l.address==a and l.field==field then
   if not valid(l.o) then return false end
   if not near(old,l.value) then paused[k]=true;return false end
   return true
  end end
  local l={o=o,address=a,old=old,value=value,field=field};leases[k][#leases[k]+1]=l
  try(function()o[field]=value end)
  if not near(get(o,field),value) then paused[k]=true;return false end
  return true
 end
 local function list(cls)local a=try(FindAllOf,cls);return type(a)=="table" and a or {} end
 local function bed(o)
  local seen={};local q={o};local i=1
  while i<=#q and i<=12 do
   local x=q[i];i=i+1
   if valid(x) then
    local addr=call(x,"GetAddress")
    if addr and not seen[addr] then
     seen[addr]=true
     local full=call(x,"GetFullName") or ""
     local n=call(call(call(x,"GetClass"),"GetFName"),"ToString") or full:match("^(%S+) ")
     if type(n)=="string" and n:match("^BP_BuildObject_MedicalPalBed_0[2345]_C$") and not full:find("Default__",1,true) then
      local a=call(x,"HasAuthority")
      if a==true or (a==nil and call(x,"GetLocalRole")==3) then return x end
     end
     for _,method in ipairs({"GetOuter","GetOwner","GetActor"})do local y=call(x,method);if valid(y)then q[#q+1]=y end end
    end
   end
  end
 end
 function self.bedScan()
  local n=0
  for _,o in ipairs(list("PalMapObjectMedicalPalBedParameterComponent"))do
   if valid(o) and n<60 then
    n=n+1;local b=bed(o)
    log("BEDS component "..tostring(call(o,"GetFullName")).." actor="..tostring(call(b,"GetFullName")).." healing="..tostring(get(o,"AdditionalHealingRate")).." SAN="..tostring(get(o,"AffectSanityRate")).." revive="..tostring(get(o,"ReviveSpeedMultiplier")))
   end
  end
  log("BEDS scan "..n.." candidates; no writes");return true,"Bed evidence in UE4SS.log"
 end
 function self.status(k)
  if paused[k] then return "Paused / restore" end
  if k=="rare" then return selected[k]==0 and "Vanilla" or selected[k].."% (test)" end
  return selected[k]==1 and "Vanilla" or selected[k].."x | "..(bedWaiting and "scanning Pal beds"or bedCount.." Pal beds")
 end
 function self.next(k)
  if not choices[k] then return false,"Unknown option" end
  if not close(k) then return false,"Restore failed; restart" end
  local next=choices[k][1]
  for i,v in ipairs(choices[k]) do if v==selected[k] then next=choices[k][i%#choices[k]+1];break end end
  if not save(paths[k],next) then return false,"Could not save" end
  selected[k]=next;paused[k]=false;if k=="beds" then bedEvidence={};bedCount=0;bedWaiting=true end
  return true,self.status(k)
 end
 function self.cleanup()close("rare");close("beds");bedCount=0;bedEvidence={};bedWaiting=true end
 function self.disarm()self.cleanup();if #leases.beds==0 then paused.beds=false end;if #leases.rare==0 then paused.rare=false end end
 function self.tick()
  if selected.rare==0 and selected.beds==1 and #leases.rare==0 and #leases.beds==0 then return end
  if not standalone() then self.cleanup();return end
  if selected.rare==0 or paused.rare then close("rare") else
   for _,o in ipairs(list("BP_PalGameSetting_C")) do
    if valid(o) and type(get(o,"RarePal_AppearanceProbability"))=="number" then
      if not change("rare",o,"RarePal_AppearanceProbability",selected.rare) then close("rare");break end
    end
   end
  end
  bedCount=0;bedWaiting=false
  if selected.beds==1 or paused.beds then close("beds") else
   local seenBeds={}
   for _,o in ipairs(list("PalMapObjectMedicalPalBedParameterComponent")) do
    local actor=valid(o) and bed(o);local aid=actor and call(actor,"GetAddress")
    if aid and not seenBeds[aid] then
     seenBeds[aid]=true
     local applied=0
     for _,field in ipairs({"AdditionalHealingRate","AffectSanityRate","ReviveSpeedMultiplier"}) do
      local base=get(o,field);local a=call(o,"GetAddress")
      for _,l in ipairs(leases.beds) do if l.address==a and l.field==field then base=l.old;break end end
      if type(base)=="number" and base>0 then
       if not change("beds",o,field,base*selected.beds) then close("beds");break end
       applied=applied+1
      end
     end
     if applied>0 and not paused.beds then bedCount=bedCount+1;local a=call(o,"GetAddress");if a and not bedEvidence[a] then bedEvidence[a]=true;log("BEDS verified "..applied.." recovery fields at "..selected.beds.."x")end end
    end
    if paused.beds then break end
   end
  end
 end
 return self
end
return M
