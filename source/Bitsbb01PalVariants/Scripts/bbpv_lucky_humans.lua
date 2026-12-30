-- Independent NPC rarity preview. Never overwrites existing passives or touches player characters.
local M={}
local function try(f,...)if type(f)~="function" then return nil end;local ok,r=pcall(f,...);if ok then return r end end
local function call(o,k,...)local a=table.pack(...);return try(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function get(o,k)return try(function()return o[k]end)end
local function valid(o)return o and call(o,"IsValid")==true end
function M.eligible(path)
 if type(path)~="string" then return false end
 local s=path:lower()
 if not s:find("/character/npc/normal/",1,true) then return false end
 for _,word in ipairs({"boss","gym","tower","raid","quest","event","special","tutorial","merchant","trader","test","debug","dummy","arena","summon","player"}) do if s:find(word,1,true) then return false end end
 return true
end
local function standalone()
 local h=try(require,"UEHelpers");local pc=h and try(h.GetPlayerController)
 return valid(pc) and call(pc,"HasAuthority")==true and call(pc,"IsLocalController")==true and (call(pc,"GetNetMode")==0 or call(pc,"GetNetMode")=="NM_Standalone")
end
function M.new(folder,log)
 local path=folder.."bbpv-lucky-human-rate.txt";local f=io.open(path,"r");local rate=f and tonumber(f:read(20)) or 0;if f then f:close() end
 local modes={0,1000,100,10};local ok=false;for _,v in ipairs(modes) do if rate==v then ok=true end end;if not ok then rate=0 end
 local self={};local scheduled,marked=0,0;local generation=0
 function self.status()return rate==0 and "OFF" or "1 in "..rate.." (test)" end
 function self.next()
  local n=0;for i,v in ipairs(modes) do if rate==v then n=modes[i%#modes+1];break end end
  local out=io.open(path,"w");if not out then return false,"Cannot save setting" end;local w=out:write(tostring(n));local c=out:close();if not w or not c then return false,"Cannot save setting" end
  rate=n;generation=generation+1;return true,self.status()
 end
 function self.cleanup()generation=generation+1 end
 function self.apply(actor)
  if rate==0 or not standalone() or not valid(actor) or call(actor,"HasAuthority")~=true or not M.eligible(call(call(actor,"GetClass"),"GetFullName")) then return false end
  local ip=call(get(actor,"CharacterParameterComponent"),"GetIndividualParameter")
  local sv=get(ip,"SaveParameter");if not valid(ip) or not sv or get(sv,"IsRarePal")~=false or call(ip,"IsRarePal")~=false then return false end
  local skills=get(sv,"PassiveSkillList")
  -- Only empty arrays: no existing character skill may be displaced.
  if call(skills,"GetArrayNum")~=0 then return false end
  local rare=try(FName,"Rare");if not rare then return false end
  local success=pcall(function()sv.PassiveSkillList={rare} end)
  if not success then return false end
  local fresh=get(sv,"PassiveSkillList")
  if call(fresh,"GetArrayNum")~=1 or call(get(fresh,1),"ToString")~="Rare" then
   log("HUMAN passive readback failed; no rare flag written");return false
  end
  local flag=pcall(function()sv.IsRarePal=true end)
  if not flag or call(ip,"IsRarePal")~=true then
   pcall(function()sv.IsRarePal=false;sv.PassiveSkillList={} end)
   log("HUMAN flag readback failed; attempted rollback");return false
  end
  local effect=get(actor,"VisualEffectComponent")
  if valid(effect) then call(effect,"AddVisualEffect_ToServer",27,{FloatValues={}},1) end
  marked=marked+1;log("HUMAN Workshop lucky NPC "..marked.."; existing passives untouched")
  return true
 end
 function self.install()
  if type(NotifyOnNewObject)~="function" or type(ExecuteInGameThreadWithDelay)~="function" then return false end
  return pcall(NotifyOnNewObject,"/Script/Engine.Pawn",function(actor)
   if rate==0 or scheduled>=64 or not valid(actor) or not M.eligible(call(call(actor,"GetClass"),"GetFullName")) then return end
   if math.random(rate)~=1 then return end
   local ticket=generation;scheduled=scheduled+1
   ExecuteInGameThreadWithDelay(2000,function()
    scheduled=math.max(0,scheduled-1);if ticket==generation then local ok,e=pcall(self.apply,actor);if not ok then log("HUMAN preview error: "..tostring(e)) end end
   end)
  end)
 end
 return self
end
return M
