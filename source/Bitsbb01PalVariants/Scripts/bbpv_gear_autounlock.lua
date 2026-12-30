-- Native level-gated Pal gear unlock experiment. No fake captures, save array
-- edits, inventory grants or non-gear technology changes.
local M={}
local function try(f,...) if type(f)~="function" then return end;local ok,v=pcall(f,...);if ok then return v end end
local function get(o,k)return try(function()return o[k]end)end
local function invoke(o,k,...)local a=table.pack(...);return pcall(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function call(o,k,...)local ok,r=invoke(o,k,...);if ok then return r end end
local function valid(o)return call(o,"IsValid")==true end
local function address(o)return valid(o) and call(o,"GetAddress") or nil end
local function same(a,b)return valid(a) and valid(b) and (a==b or address(a)~=nil and address(a)==address(b))end
local function name(v)return type(v)=="string" and v or call(v,"ToString")end
local function count(a)return try(function()return #a end)end
local function integer(v,min,max)return type(v)=="number" and v%1==0 and v>=min and v<=max end
local function item(row,allow)
 if count(get(row,"UnlockBuildObjects"))~=0 or count(get(row,"UnlockItemRecipes"))~=1 or get(row,"IsBossTechnology")~=false then return end
 local id=name(get(get(row,"UnlockItemRecipes"),1))
 if allow[id] and integer(get(row,"LevelCap"),1,250) and integer(get(row,"Cost"),0,1000) then return id end
end
function M.new(folder,log)
 local allow={}
 for _,ids in pairs(dofile(folder.."bbpv_variant_gear_data.lua"))do for _,id in ipairs(ids)do allow[id]=true end end
 local path=folder.."bbpv-auto-pal-gear.txt"
 local enabled=true
 local f=io.open(path,"r");if f then enabled=(f:read("*a") or ""):match("^%s*on%s*$")~=nil;f:close()end
 local self={};local session,pending=nil,nil;local failed=false;local info="Waiting for world";local unlocked=0
 local function say(s)log("AUTO PAL GEAR "..s)end
 local function status(s)if info~=s then info=s;say(s)end end
 local function localContext()
  local helpers=try(require,"UEHelpers");local pc=helpers and try(helpers.GetPlayerController)
  if not valid(pc) or call(pc,"IsLocalPlayerController")~=true then return end
  local p=call(pc,"K2_GetPawn");if not valid(p) or call(p,"HasAuthority")~=true then return end
  local util=try(StaticFindObject,"/Script/Pal.Default__PalUtility")
  local mode=call(util,"GetNetMode",p);local n=name(mode)
  if mode~=0 and n~="NM_Standalone" and n~="Standalone" then return end
  local ip=get(get(p,"CharacterParameterComponent"),"IndividualParameter")
  local level=call(ip,"GetLevel")
  if not integer(level,1,250) then return end
  local t=call(util,"GetLocalTechnologyData",p)
  if not valid(t) then return end
  local dt=get(get(t,"technologyDataSet"),"recipeUnlockDataTable")
  if not valid(dt) then return end
  local full=call(dt,"GetFullName")
  if type(full)~="string" or not full:find("DT_TechnologyRecipeUnlock",1,true) then return end
  return t,dt,level
 end
 local function restore()
  local p=pending;if not p then return true end
  if p.cost==0 then pending=nil;return true end
  if not valid(p.dt) then pending=nil;return true end -- world table unloaded
  local row=call(p.dt,"FindRow",p.row)
  if item(row,allow)~=p.item then failed=true;status("Stopped: row changed");return false end
  local cost=get(row,"Cost")
  if cost==p.cost then pending=nil;return true end
  if cost~=0 then -- Other code changed it; do not overwrite that change.
   pending=nil;failed=true;status("Stopped: cost changed externally");return false
  end
  local ok=pcall(function()row.Cost=p.cost end)
  if not ok or get(call(p.dt,"FindRow",p.row),"Cost")~=p.cost then
   failed=true;status("Stopped: cost restoration failed");return false
  end
  pending=nil;return true
 end
 function self.cleanup()
  restore();session=nil;unlocked=0
 end
 function self.status()return enabled and (failed and "ON / paused" or "ON") or "OFF"end
 function self.detail()return info end
 function self.toggle()
  if pending and not restore() then return false,info end
  local out=io.open(path,"w");if not out then return false,"Save failed"end
  local w=out:write(enabled and "off" or "on");local c=out:close();if not w or not c then return false,"Save failed"end
  enabled=not enabled;failed=false;session=nil
  status(enabled and "Waiting for world" or "Disabled; learned recipes remain")
  return true,self.status()
 end
 local function build(t,dt)
  local names=call(dt,"GetRowNames")
  if type(names)~="table" or #names==0 or #names>12000 then return end
  local candidates={}
  for _,v in ipairs(names)do
   local rn=name(v)
   if rn and rn~="" and rn~="None" then
    local r=call(dt,"FindRow",rn);local id=item(r,allow)
    if id then candidates[#candidates+1]={row=rn,item=id,level=get(r,"LevelCap")} end
   end
  end
  table.sort(candidates,function(a,b)if a.level==b.level then return a.row<b.row end;return a.level<b.level end)
  say("verified native gear rows="..#candidates)
  return {t=t,dt=dt,candidates=candidates,skip={},reported={}}
 end
 local function step()
  if not enabled or failed then if pending then restore()end;return end
  local t,dt,level=localContext()
  if not t then if pending then restore()end;return end
  if session and (not same(t,session.t) or not same(dt,session.dt)) then self.cleanup() end
  if failed then return end
  if not session then session=build(t,dt);if not session then status("Technology table API unavailable");return end end
  if #session.candidates==0 then status("No matching native technology rows");return end
  local now=os.time()
  if pending then
   local p=pending
   local learned=call(t,"IsUnlockRecipeTechnology",FName(p.row))
   if learned==true then
    local points=call(t,"GetTechnologyPoints");local craft=call(t,"IsUnlockCraftRecipe",FName(p.item))
    local restored=restore()
    if not restored then return end
    say("learned "..p.row.." item="..p.item.." level="..level.." craft="..tostring(craft).." points "..p.points.." -> "..tostring(points))
    unlocked=unlocked+1
    if points~=p.points then failed=true;status("Paused: technology points changed");return end
    status("Learned "..unlocked.." this session");return
   end
   if now>=p.deadline then
    restore();failed=true;status("Paused: native unlock not confirmed");say("unconfirmed "..p.row.."; no retry")
   end
   return
  end
  local blocked=0
  for _,c in ipairs(session.candidates)do
   if c.level>level then break end
   if call(t,"IsUnlockRecipeTechnology",FName(c.row))==false then
    if (session.skip[c.row] or 0)<=now then
     local r=call(dt,"FindRow",c.row)
     local fn=FName(c.row)
     local native=call(t,"GetRecipeTechlonogy",fn)
     local base=call(t,"GetTechlonogyBaseData",fn)
     local cost=get(r,"Cost")
     local nlevel,ncost=get(native,"LevelCap"),get(native,"Cost")
     local blevel,bcost=get(base,"LevelCap"),get(base,"Cost")
     local denyTech,denyRecipe=call(t,"IsDeniedTechnology",fn),call(t,"IsDeniedRecipe",FName(c.item))
     -- A native row may return the base struct or omit the array wrapper.
     -- Match item via the actual native UDataTable row; cross-check scalars
     -- independently through either of the two reflected native getters.
     local scalarOK=(nlevel==c.level and ncost==cost)or(blevel==c.level and bcost==cost)
     local tableOK=item(r,allow)==c.item and get(r,"LevelCap")==c.level
     if not session.reported[c.row]then
      say("gate detail row="..c.row.." item="..c.item.." table="..tostring(tableOK).." cost="..tostring(cost).." recipeLevel="..tostring(nlevel).." recipeCost="..tostring(ncost).." baseLevel="..tostring(blevel).." baseCost="..tostring(bcost).." deniedTech="..tostring(denyTech).." deniedRecipe="..tostring(denyRecipe))
      session.reported[c.row]=true
     end
     if tableOK and scalarOK and denyTech==false and denyRecipe==false then
      local points=call(t,"GetTechnologyPoints")
      if not integer(points,0,1000000) then failed=true;status("Paused: points unavailable");return end
      -- Cost is the only table field temporarily altered. Keep it zero until
      -- native readback (or timeout), then restore the exact previous cost.
      pending={row=c.row,item=c.item,cost=cost,dt=dt,deadline=now+15,points=points}
      if cost~=0 then
       local ok=pcall(function()r.Cost=0 end)
       if not ok or get(call(dt,"FindRow",c.row),"Cost")~=0 then restore();failed=true;status("Paused: cost write unavailable");return end
      end
      local costRecipe=get(call(t,"GetRecipeTechlonogy",fn),"Cost")
      local costBase=get(call(t,"GetTechlonogyBaseData",fn),"Cost")
      if costRecipe~=0 and costBase~=0 then restore();failed=true;status("Paused: native cost not verified");return end
      if type(costRecipe)=="number" and costRecipe~=0 or type(costBase)=="number" and costBase~=0 then restore();failed=true;status("Paused: native cost getters disagree");return end
      if call(t,"IsUnlockableRecipeTechnology",FName(c.row))==true then
       local ok,result=invoke(t,"RequestUnlockRecipeTechnology",FName(c.row))
       if not ok or result==false then restore();failed=true;status("Paused: native request rejected");return end
       say("requested "..c.row.." level="..c.level.." item="..c.item.." cost=0")
       return -- one request at a time; no duplicate requests
      end
      if not restore() then return end
      say("native eligibility blocked "..c.row.." item="..c.item)
     end
     session.skip[c.row]=now+60
    end
    blocked=blocked+1
   end
  end
  status("Learned "..unlocked.."; gated "..blocked.."; level "..level)
 end
 function self.tick()
  local ok,err=pcall(step)
  if not ok then failed=true;pcall(restore);status("Paused: runtime error");say(tostring(err))end
 end
 return self
end
return M
