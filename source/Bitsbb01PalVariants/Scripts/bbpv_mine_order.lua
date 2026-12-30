-- Only move the existing custom building's build-menu sort key.
-- Technology ordering is diagnostic-only; no unlock row or array mutation.
local M={}
local function safely(f,...)local ok,v=pcall(f,...);if ok then return v end;return nil end
local function call(o,k,...)local a=table.pack(...);return safely(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function get(o,k)return safely(function()return o[k]end)end
local function valid(o)return call(o,"IsValid")==true end
local function addr(o)return valid(o) and call(o,"GetAddress")or nil end
local function world()
 local helpers=safely(require,"UEHelpers");local pc=helpers and safely(helpers.GetPlayerController)
 if not valid(pc)or call(pc,"HasAuthority")~=true or (call(pc,"IsLocalController")~=true and call(pc,"IsLocalPlayerController")~=true)then return end
 local pawn=call(pc,"K2_GetPawn");if not valid(pawn)then return end
 local n=call(pc,"GetNetMode")
 if n~=0 and n~="Standalone"and n~="NM_Standalone"and(n~=nil or call(safely(StaticFindObject,"/Script/Engine.Default__KismetSystemLibrary"),"IsStandalone",pawn)~=true)then return end
 return addr(call(pawn,"GetWorld"))
end
local pairsToSort={{"StonePit","BB01_PaldiumMiningSite"},{"CopperPit_2","BB01_PaldiumMiningSiteII"}}
local function integer(n)return type(n)=="number"and n>=0 and n<=10000000 and n==math.floor(n)end
function M.scan(tables,log)
 local candidates,tech={},{}
 for _,pair in ipairs(pairsToSort)do candidates[pair[2]]={}end
 for _,t in ipairs(type(tables)=="table"and tables or {})do
  local n=call(t,"GetFullName")
  if valid(t)and type(n)=="string"and n:match("^DataTable /Game/")then
   local name=n:match("%.([^%.]+)$") or ""
   if name=="DT_BuildObjectDataTable"or name=="DT_BuildObjectDataTable_Common"then
    for _,pair in ipairs(pairsToSort)do
     local anchor=call(t,"FindRow",pair[1]);local row=call(t,"FindRow",pair[2])
     if anchor and row and integer(get(anchor,"SortId"))and integer(get(row,"SortId"))then
      local matches=candidates[pair[2]]
      matches[#matches+1]={t=t,anchor=anchor,row=row}
     end
    end
   elseif name=="DT_TechnologyRecipeUnlock_Common"or name=="DT_TechnologyRecipeUnlock"then tech[#tech+1]=t end
  end
 end
 local verified=0
 for _,pair in ipairs(pairsToSort)do
  local mine=pair[2];local matches=candidates[mine]
  if #matches==1 then
   local m=matches[1];local wanted=get(m.anchor,"SortId");local previous=get(m.row,"SortId")
   local built=previous==wanted
   if not built then
    local ok=pcall(function()m.row.SortId=wanted end)
    built=ok and get(call(m.t,"FindRow",mine),"SortId")==wanted
    if not built then pcall(function()m.row.SortId=previous end)end
   end
   if built then verified=verified+1 end
   log("MINE build menu "..mine.." sort: "..previous.." -> "..wanted.."; verified="..tostring(built))
  else log("MINE build menu "..mine.." sort unchanged: exact shared "..pair[1].."/custom row not uniquely found")end
 end
 for _,t in ipairs(tech)do
  local rows=call(t,"GetRowMap")
  if type(rows)=="table"then
   local found=0
   for k,row in pairs(rows)do
    if (get(row,"LevelCap")==7 or get(row,"LevelCap")==39) and get(row,"IsBossTechnology")==false then
     local name=type(k)=="string"and k or call(k,"ToString")
     if type(name)=="string"then
      found=found+1
      log("MINE tech level "..get(row,"LevelCap").." row="..name.." Tier="..tostring(get(row,"Tier")).." Cost="..tostring(get(row,"Cost")))
     end
     if found>=48 then break end
    end
   end
   log("MINE technology diagnostics only; level 7/39 rows listed="..found)
  else log("MINE technology diagnostics: GetRowMap unavailable; export DT_TechnologyRecipeUnlock_Common")end
 end
 return verified==#pairsToSort
end
function M.new(log)
 local seen,attempts
 local self={}
 function self.reset()seen=nil;attempts=0 end
 self.reset()
 function self.tick()
  local w=world();if not w then self.reset();return end
  if seen~=w then seen=w;attempts=0 end
  if attempts>=2 then return end
  attempts=attempts+1
  local ok,worked=pcall(M.scan,safely(FindAllOf,"DataTable"),log)
  if ok and worked then attempts=2 elseif not ok then log("MINE order diagnostic skipped: "..tostring(worked))end
 end
 return self
end
return M
