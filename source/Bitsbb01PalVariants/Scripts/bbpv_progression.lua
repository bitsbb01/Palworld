-- Read-only evidence for a future level cap extension. No player/game writes.
local M={}
local function attempt(f,...) if type(f)~="function" then return nil end;local ok,r=pcall(f,...);if ok then return r end end
local function get(o,k)return attempt(function()return o[k]end)end
local function call(o,k,...)local args=table.pack(...);return attempt(function()return o[k](o,table.unpack(args,1,args.n))end)end
local function valid(o)return o~=nil and call(o,"IsValid")==true end
local function name(o)return valid(o) and (call(o,"GetFullName") or "") or "" end
local function scalar(v)if type(v)=="number" or type(v)=="string" or type(v)=="boolean" then return tostring(v) end;return "?" end
function M.new(log)
 local self={}
 function self.scan()
  local setting=attempt(StaticFindObject,"/Game/Pal/Blueprint/System/BP_PalGameSetting.Default__BP_PalGameSetting_C")
  if valid(setting) then log("PROGRESSION CDO CharacterMaxLevel="..scalar(get(setting,"CharacterMaxLevel")).." GuildCharacterMaxLevel="..scalar(get(setting,"GuildCharacterMaxLevel"))) end
  for _,cls in ipairs({"BP_PalGameSetting_C","PalGameSetting"}) do
   local list=attempt(FindAllOf,cls)
   for i,o in ipairs(type(list)=="table" and list or {}) do
    if i<=8 and valid(o) then log("PROGRESSION SETTING "..name(o).." CharacterMaxLevel="..scalar(get(o,"CharacterMaxLevel")).." GuildCharacterMaxLevel="..scalar(get(o,"GuildCharacterMaxLevel"))) end
   end
  end
  local tables=attempt(FindAllOf,"DataTable")
  local count=0
  for _,o in ipairs(type(tables)=="table" and tables or {}) do
   local n=name(o)
   if n:find("DT_") and (n:lower():find("exp",1,true) or n:lower():find("level",1,true) or n:find("PlayerStatusRank",1,true)) and count<40 then
    count=count+1;log("PROGRESSION TABLE "..n)
    local row=call(o,"GetRowStruct");if valid(row) then
     local fields=0
     call(row,"ForEachProperty",function(p)
      if fields<40 then fields=fields+1;log("PROGRESSION FIELD "..scalar(call(p,"GetName"))) end
     end)
    end
   end
  end
  local curve=attempt(StaticFindObject,"/Game/Pal/DataTable/Exp/DT_PalExpTable.DT_PalExpTable")
  if valid(curve) then
   -- Row layout is not assumed; only native API count and scalar samples.
   local map=call(curve,"GetRowMap")
   if type(map)=="table" then
    local rows,max,highest=0,0,nil
    for k,v in pairs(map) do
     rows=rows+1;local level=tonumber(k) or tonumber(tostring(k):match("(%d+)$"))
     if level and level>max then max=level;highest=v end
    end
    log("PROGRESSION PAL EXP rows="..rows.." highest numeric row="..max.." TotalEXP="..scalar(get(highest,"TotalEXP")).." NextEXP="..scalar(get(highest,"NextEXP")))
   else log("PROGRESSION PAL EXP row map unavailable") end
  end
  local pc=attempt(FindFirstOf,"PalPlayerCharacter")
  if valid(pc) then
   local ip=get(get(pc,"CharacterParameterComponent"),"IndividualParameter")
   if valid(ip) then log("PROGRESSION PLAYER level="..scalar(call(ip,"GetLevel")).." exp="..scalar(call(ip,"GetExp"))) end
  end
  log("PROGRESSION target 250; tables="..count.."; no level or EXP writes")
  return true,"Level-250 scan logged; no changes"
 end
 return self
end
return M
