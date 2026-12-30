-- Mixed wild spawns: only future standard spawner entries; no writes to existing Pals.
local M={}
local function try(f,...)if type(f)~="function" then return nil end;local ok,r=pcall(f,...);if ok then return r end end
local function call(o,k,...)local a=table.pack(...);return try(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function get(o,k)return try(function()return o[k]end)end
local function valid(o)return call(o,"IsValid")==true end
local function name(o)return valid(o) and call(o,"GetFullName") or "" end
local function addr(o)return valid(o) and call(o,"GetAddress") or nil end
local function id(e)return call(get(get(e,"PalId"),"Key"),"ToString")end
local function standalone()
 local h=try(require,"UEHelpers");local pc=h and try(h.GetPlayerController)
 if not valid(pc) or call(pc,"IsLocalPlayerController")~=true then return false end
 local p=call(pc,"K2_GetPawn");if not valid(p) or call(p,"HasAuthority")~=true then return false end
 local u=try(StaticFindObject,"/Script/Pal.Default__PalUtility");local n=call(u,"GetNetMode",p)
 local str=type(n)=="string" and n or call(n,"ToString")
 return n==0 or type(str)=="string" and str:lower():find("standalone",1,true)~=nil
end
function M.new(folder,gate,log)
 local data=dofile(folder.."bbpv_wild_forms_data.lua")
 local path=folder.."bbpv-wild-forms.txt";local f=io.open(path,"r");local enabled=true;if f then enabled=f:read(8)=="on";f:close()end
 local self={};local tableOK=false;local tableRef,tableLib;local checked,missing={},{}
 local leases,seen,rolled={},{},{};local changes=0;local restorePending=false;local phase=gate.status().selected=="ON";local last=""
 local function say(s)if last~=s then last=s;log("WILD FORMS "..s)end end
 local ratePath=folder.."bbpv-wild-rate.txt";local rf=io.open(ratePath,"r")
 local rate=rf and tonumber(rf:read(8)) or 75;if rf then rf:close()end
 local rates={10,20,35,50,75};local allowed=false
 for _,v in ipairs(rates)do if rate==v then allowed=true end end;if not allowed then rate=75 end
 function self.rateStatus()return tostring(rate).."%" end
 function self.nextRate()
  local new=20;for i,v in ipairs(rates)do if v==rate then new=rates[i%#rates+1];break end end
  local f=io.open(ratePath,"w");if not f then return false,"Save failed" end
  local w=f:write(tostring(new));local c=f:close();if not w or not c then return false,"Save failed" end
  rate=new;self.cleanup();return true,self.rateStatus()
 end
 local bags,lastChoice={},{ }
 local function draw(base,candidates)
  local b=bags[base]
  if not b or #b==0 then
   b={};for i,v in ipairs(candidates) do b[i]=v end
   for i=#b,2,-1 do local j=math.random(i);b[i],b[j]=b[j],b[i]end
   if #b>1 and b[#b]==lastChoice[base] then b[#b],b[1]=b[1],b[#b]end
   bags[base]=b
  end
  local value=table.remove(b);lastChoice[base]=value;return value
 end
 local function verifyTable()
  local lib=try(StaticFindObject,"/Script/Engine.Default__DataTableFunctionLibrary")
  if not valid(lib) then return false end
  for _,t in ipairs(try(FindAllOf,"DataTable") or {}) do
   local n=name(t)
   if n:find("/Game/Pal/DataTable/Character/DT_PalMonsterParameter.DT_PalMonsterParameter",1,true) and call(lib,"DoesDataTableRowExist",t,FName("PinkCat"))==true and call(lib,"DoesDataTableRowExist",t,FName("SheepBall"))==true then
    tableRef=t;tableLib=lib;say("native character table found; verifying species on demand");return true
   end
  end
  say("native character table not verified; spawns unchanged");return false
 end
 local function verifySpecies(base)
  if checked[base] then return true end
  if missing[base] and os.time()<missing[base] then return false end
  if not valid(tableRef) or not valid(tableLib) then return false end
  if call(tableLib,"DoesDataTableRowExist",tableRef,FName(base))~=true then missing[base]=os.time()+20;return false end
  for _,v in ipairs(data.byBase[base] or {}) do
   if call(tableLib,"DoesDataTableRowExist",tableRef,FName(v))~=true then
    if not missing[base] then log("WILD FORMS "..base.." row missing: "..v.."; keeping native entries")end
    missing[base]=os.time()+20;return false
   end
  end
  checked[base]=true;missing[base]=nil;log("WILD FORMS verified "..base.." ("..#data.byBase[base].." forms)");return true
 end
 local function visit(sp,fn)
  local groups=get(sp,"SpawnGroupList")
  if not groups or #groups==0 then return false end
  for i=1,#groups do local list=groups[i].PalList;if list then for j=1,#list do fn(list[j],i,j)end end end
  return true
 end
 local function write(e,value) e.PalId.Key=FName(value);return id(e)==value end
 function self.cleanup()
  local pending={}
  for _,l in ipairs(leases) do
   if valid(l.sp) then
    local ok,res=pcall(function()local e=l.sp.SpawnGroupList[l.i].PalList[l.j];return id(e)~=l.new or write(e,l.old)end)
    if not ok or not res then pending[#pending+1]=l end
   end
  end
  leases=pending;seen={};rolled={};bags={};lastChoice={};tableOK=false;tableRef=nil;tableLib=nil;checked={};missing={};changes=#leases;restorePending=#pending>0;return not restorePending
 end
 function self.status()return not enabled and "OFF" or phase and "ON / disable species shuffle & restart" or tableOK and "ON / "..changes.." entries" or "ON / awaiting row verification" end
 function self.toggle()
  if not enabled and phase then return false,"Turn species-wide shuffle OFF and restart first"end
  local f=io.open(path,"w");if not f then return false,"Save failed"end
  local w=f:write(enabled and "off" or "on");local c=f:close();if not w or not c then return false,"Save failed"end
  enabled=not enabled;if not enabled then self.cleanup()end;return true,self.status()
 end
 function self.tick()
  if not enabled then if #leases>0 then self.cleanup()end;return end
  if phase or not standalone() then return end
  if restorePending then if not self.cleanup() then return end end
  if not tableOK or not valid(tableRef) then tableOK=verifyTable();checked={};missing={};if not tableOK then return end end
  local live={};for _,l in ipairs(leases) do if valid(l.sp) then live[#live+1]=l end end;leases=live;changes=#leases
  local alive={}
  local spawners={}
  local dedup={}
  local classes={"BP_PalSpawner_Standard_C"}
  if verifySpecies("LunabiPal") then classes[#classes+1]="BP_PalSpawner_Sheets_sakura_Waterfront_purple_A_C" end
  for _,cls in ipairs(classes)do
   local list=try(FindAllOf,cls)
   if type(list)=="table"then
    for _,sp in ipairs(list)do local k=addr(sp);if k and not dedup[k]then dedup[k]=true;spawners[#spawners+1]=sp end end
   end
  end
  for _,sp in ipairs(spawners) do
   local k=addr(sp);local n=name(sp);if k then alive[k]=true end;if k and n:find("PersistentLevel",1,true) and not seen[k] then
    local waiting=false
    local ok,done=pcall(visit,sp,function(e,i,j)
     local entryKey=tostring(k)..":"..i..":"..j
     if rolled[entryKey] then return end
     local old=id(e);local candidates=data.byBase[old]
     if n:find("BP_PalSpawner_Sheets_sakura_Waterfront_purple_A",1,true) and old~="LunabiPal" then return end
     if candidates and not verifySpecies(old) then waiting=true;return end
     if candidates and #leases>=1024 then waiting=true;return end
     rolled[entryKey]=k
     if candidates and math.random(100)<=rate then
      local new=draw(old,candidates)
      if write(e,new) then leases[#leases+1]={sp=sp,i=i,j=j,old=old,new=new};changes=changes+1;log("WILD FORMS "..old.." -> "..new)end
     end
    end)
    if not ok then log("WILD FORMS spawner refused: "..tostring(done));seen[k]=true elseif done and not waiting then seen[k]=true end
   end
  end
  for k in pairs(seen)do if not alive[k] then seen[k]=nil end end
  for e,k in pairs(rolled)do if not alive[k] then rolled[e]=nil end end
 end
 return self
end
return M
