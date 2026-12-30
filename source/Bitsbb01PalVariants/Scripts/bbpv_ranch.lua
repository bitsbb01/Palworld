-- Independent ranch XP: standalone, native item processor, temporary XP value restored immediately.
local M={}
local function try(f,...)local ok,r=pcall(f,...);if ok then return r end end
local function get(o,k)return try(function()return o[k]end)end
local function call(o,k,...)local a=table.pack(...);return try(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function valid(o)return call(o,"IsValid")==true end
local function localplayer()
 local h=try(require,"UEHelpers");local pc=h and try(h.GetPlayerController)
 if not valid(pc) or call(pc,"HasAuthority")~=true or call(pc,"IsLocalController")~=true then return end
 local n=call(pc,"GetNetMode");local p=call(pc,"K2_GetPawn")
 if not valid(p) then return end
 if n==0 or n=="Standalone" or n=="NM_Standalone" or (n==nil and call(try(StaticFindObject,"/Script/Engine.Default__KismetSystemLibrary"),"IsStandalone",p)==true) then return p end
end
function M.grant(db,item,processor,param,iid,percent)
 if not valid(param) or call(param,"IsLevelMax")~=false then return false,"max/unknown" end
 local level=call(param,"GetLevel")
 if type(level)~="number" or level<1 or level%1~=0 then return false,"level" end
 local a,b=call(db,"GetTotalExp",level,false),call(db,"GetTotalExp",level+1,false)
 if type(a)~="number" or type(b)~="number" or b<=a or b-a>100000000 then return false,"exp" end
 local xp=math.max(1,math.floor((b-a)*percent/100))
 local old=get(item,"FloatValue1")
 if type(old)~="number" or call(processor,"CanUseItemToCharacter",item,iid)~=true then return false,"processor" end
 local changed=pcall(function()item.FloatValue1=xp end)
 local result=false
 if changed and get(item,"FloatValue1")==xp then
  result=call(processor,"UseItemToCharacter_ServerInternal",item,iid)==true
 end
 local restored=pcall(function()item.FloatValue1=old end)
 if not restored or get(item,"FloatValue1")~=old then return false,"restore failed" end
 return result,result and xp or "native grant refused"
end
function M.new(root,log,folder)
 folder=folder or root.."Bitsbb01PalVariants/Scripts/"
 local path=folder.."bbpv-ranch-xp.txt";local file=io.open(path,"r");local rate=file and tonumber(file:read(12)) or 0;if file then file:close()end
 local options={0,1,2,5};if rate~=1 and rate~=2 and rate~=5 then rate=0 end
 local self={};local nextAt=0;local failed=false;local count=0
 function self.status()return failed and "Paused: restore error" or rate==0 and "OFF" or rate.."% level / 10 min" end
 function self.next()
  if failed then return false,"Restart after restoration error" end
  local v=0;for i,n in ipairs(options)do if n==rate then v=options[i%#options+1] end end
  local f=io.open(path,"w");if not f then return false,"Save failed" end;local ok=f:write(tostring(v));local c=f:close();if not ok or not c then return false,"Save failed" end
  rate=v;nextAt=os.time()+30;return true,self.status()
 end
 local function assignments(fn)
  local list=try(FindAllOf,"PalWorkMonsterFarm");local farms,assigned=0,0
  for _,work in ipairs(type(list)=="table" and list or {}) do
   if valid(work) and farms<64 then
    farms=farms+1
    local items=get(get(work,"AssignRepInfoArray"),"Items")
    local n=call(items,"GetArrayNum")
    if type(n)=="number" and n>=0 and n<=64 then
     for i=1,n do
      local a=get(try(function()return items[i]end),"WorkAssign")
      if call(a,"IsAssigned")==true then
       local p=call(a,"GetAssignedIndividualParameter")
       local iid=call(a,"GetAssignedIndividualId")
       if valid(p) and iid~=nil then assigned=assigned+1;fn(p,iid) end
      end
     end
    end
   end
  end
  return farms,assigned
 end
 function self.scan()
  local a,b=assignments(function(p)log("RANCH level="..tostring(call(p,"GetLevel")))end)
  return true,"Ranches "..a.."; assigned "..b.."; grants "..count
 end
 function self.cleanup()nextAt=os.time()+600 end
 function self.tick()
  if failed or rate==0 or os.time()<nextAt then return end
  local p=localplayer();if not p then return end
  nextAt=os.time()+600
  local u=try(StaticFindObject,"/Script/Pal.Default__PalUtility")
  local db=call(u,"GetExpDatabase",p);local mgr=call(u,"GetItemIDManager",p)
  local item=call(mgr,"GetStaticItemData",FName("ExpBoost_01"))
  local processor;call(get(mgr,"ItemUseProcessorMap"),"ForEach",function(k,v)
   if tonumber(call(k,"get"))==1 then local candidate=call(v,"get");if valid(candidate) then processor=candidate end end
  end)
  if not valid(db) or not valid(item) or not valid(processor) then log("RANCH XP native services unavailable; no writes");return end
  local seen={}
  assignments(function(param,iid)
   local k=call(param,"GetAddress")
   if failed or not k or seen[k] then return end;seen[k]=true
   local ok,msg=M.grant(db,item,processor,param,iid,rate)
   if ok then count=count+1;log("RANCH XP granted "..msg) elseif msg=="restore failed" then failed=true;log("RANCH XP stopped: restore failed") end
  end)
 end
 self.cleanup()
 return self
end
return M
