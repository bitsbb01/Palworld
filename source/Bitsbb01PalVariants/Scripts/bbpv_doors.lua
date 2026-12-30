-- Original standalone door controller. No third-party code or installed provider.
local M={}
local OPEN_RADIUS,CLOSE_RADIUS=350,550
local DISCOVERY_TICKS=5 -- 200ms checks; rediscover loaded models once per second
local function try(f,...)local ok,r=pcall(f,...);if ok then return r end;return nil end
local function call(o,k,...)local a=table.pack(...);return try(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function get(o,k)return try(function()return o[k]end)end
local function valid(o)return call(o,"IsValid")==true end
local function identity(o)return valid(o) and call(o,"GetAddress") or nil end
local function guid(g)
 local parts={}
 for _,k in ipairs({"A","B","C","D"}) do local n=get(g,k);if type(n)~="number" or n%1~=0 then return end;parts[#parts+1]=n end
 if parts[1]==0 and parts[2]==0 and parts[3]==0 and parts[4]==0 then return end
 return table.concat(parts,":")
end
local function loc(o)return call(o,"K2_GetActorLocation")end
local function distance(a,b)
 local s=0;for _,k in ipairs({"X","Y","Z"})do local x,y=get(a,k),get(b,k);if type(x)~="number" or type(y)~="number" then return math.huge end;s=s+(x-y)^2 end
 return math.sqrt(s)
end
local function allowedClass(o)
 local n=call(o,"GetFullName")
 if type(n)~="string" then return false end
 local cls=n:match("^(%S+) ")
 return cls and cls:match("^BP_BuildObject_[%w_]+_C$") and (cls:find("_DoorWall",1,true) or cls:find("_Gate",1,true) or cls:find("_WallGate",1,true))
end
local function localPlayer()
 local h=try(require,"UEHelpers");local pc=h and try(h.GetPlayerController)
 if not valid(pc) or call(pc,"IsLocalController")~=true or call(pc,"HasAuthority")~=true then return end
 local p=call(pc,"K2_GetPawn");if not valid(p) then return end
 local net=call(pc,"GetNetMode")
 local system=try(StaticFindObject,"/Script/Engine.Default__KismetSystemLibrary")
 if net~=nil and net~=0 and net~="Standalone" and net~="NM_Standalone" then return end
 if net==nil and call(system,"IsStandalone",p)~=true then return end
 return p
end
local function context()
 local p=localPlayer();if not p then return end
 local u=try(StaticFindObject,"/Script/Pal.Default__PalUtility")
 local uid=call(u,"GetPlayerUIDByActor",p);if not guid(uid) then return end
 local guild=call(u,"GetGuildByPlayerUId",p,uid);local group=guid(call(guild,"GetId"))
 local playerID=call(call(u,"GetPlayerStateByPlayer",p),"GetPlayerId")
 if not group or type(playerID)~="number" or playerID<0 then return end
 return {p=p,uid=uid,group=group,id=playerID}
end
local function inspect(door,c,a)
 if not valid(door) then return end
 a=a or call(door,"GetActor")
 if not valid(a) or not allowedClass(a) or call(a,"HasAuthority")~=true then return end
 local model=call(a,"GetModel")
 if not valid(model) or guid(get(model,"GroupIdBelongTo"))~=c.group then return end
 local lock=call(door,"GetPasswordLockModule")
 if not valid(lock) or call(lock,"GetLockState")~=1 then return end
 local sec=call(door,"GetGuildSecurityModule")
 if valid(sec) and call(sec,"CheckGuildSecurityAccess",c.uid)~=true then return end
 local inter=get(a,"InteractLockSettingComponent")
 if valid(inter) and call(inter,"IsLocked",c.uid)~=false then return end
 local switch=call(door,"GetSwitchModule");local state=call(switch,"GetSwitchState")
 if state~=0 and state~=1 then return end
 return a,state
end
function M.decision(openEnabled,closeEnabled,state,d,awaySince,now,delay)
 if state==1 and openEnabled and d<=OPEN_RADIUS then return 0 end
 if state==0 and closeEnabled and d>=CLOSE_RADIUS and awaySince and now-awaySince>=delay then return 1 end
end
function M.new(folder,log)
 -- A new preference filename makes the default-ON upgrade one-time:
 -- legacy mode bits are deliberately ignored, but the user's close delay survives.
 local path=folder.."bbpv-doors-mode-v2.txt";local settings={open=true,close=true,delay=3}
 local function readMode(p)
  local f=io.open(p,"r");if not f then return end
  local v=f:read(32) or "";f:close()
  local a,b,d=v:match("^([01]),([01]),(%d+)$")
  if a and (d=="2" or d=="3" or d=="5" or d=="10") then
   return {open=a=="1",close=b=="1",delay=tonumber(d)}
  end
 end
 local persisted=readMode(path)
 if persisted then settings=persisted
 else local legacy=readMode(folder.."bbpv-doors-mode.txt");if legacy then settings.delay=legacy.delay end end
 local self={};local tracked={};local observed=0;local reported=false;local skipped={};local total=0;local resumeAfter=0;local cached={};local countdown=0
 local function save()
  local f=io.open(path,"w");if not f then return false end
  local ok=f:write((settings.open and "1" or "0")..","..(settings.close and "1" or "0")..","..settings.delay);local c=f:close();return ok and c
 end
 if not persisted and not save() then log("DOORS default settings active; could not save initial preferences") end
 function self.status()return {open=settings.open and "ON" or "OFF",close=settings.close and "ON" or "OFF",delay=tostring(settings.delay).." sec",observed=observed,total=total}end
 function self.toggle(k)
  if (k=="open" or k=="close") and not settings[k] and not localPlayer() then return false,"Enter a standalone world first" end
  local old={open=settings.open,close=settings.close,delay=settings.delay}
  if k=="open" or k=="close" then settings[k]=not settings[k]
  elseif k=="delay" then settings.delay=({[2]=3,[3]=5,[5]=10,[10]=2})[settings.delay] else return false,"Invalid door setting" end
  if not save() then settings=old;return false,"Could not save door settings" end
  tracked={};cached={};countdown=0;return true,"Door settings changed; standalone only"
 end
 function self.cleanup()tracked={};cached={};countdown=0;observed=0;total=0;reported=false;skipped={} end
 function self.disarm()self.cleanup();resumeAfter=os.time()+2 end
 function self.tick()
  if os.time()<resumeAfter or (not settings.open and not settings.close) then return end
  local c=context();if not c then self.cleanup();return end
  local now=os.time();observed=0;total=0
  if countdown<=0 then
   cached={};local seen={}
   for _,cls in ipairs({"PalMapObjectDoorModel","PalMapObjectGateModel"}) do
    local list=try(FindAllOf,cls)
    for _,door in ipairs(type(list)=="table" and list or {}) do
     local k=identity(door)
     if k and not seen[k] then seen[k]=true;cached[#cached+1]={door=door,key=k} end
    end
   end
   for k in pairs(tracked) do if not seen[k] then tracked[k]=nil end end
   countdown=DISCOVERY_TICKS
  end
  countdown=countdown-1
  local playerPos=loc(c.p)
  for _,entry in ipairs(cached) do
   local door,k=entry.door,entry.key
   if identity(door)==k then
    total=total+1
    local actor=call(door,"GetActor")
    local d=valid(actor) and distance(loc(actor),playerPos) or math.huge
    -- Cheap spatial filter first; fully verify ownership and lock state before
    -- requesting anything. Only doors approached by this player are tracked.
    local t=tracked[k]
    if d<=OPEN_RADIUS or t then
     local verified,state=inspect(door,c,actor)
     if verified and d<4000 then
      if not t then t={};tracked[k]=t end
      observed=observed+1
      if d<CLOSE_RADIUS then t.away=nil else t.away=t.away or now end
      local want=M.decision(settings.open,settings.close,state,d,t.away,now,settings.delay)
      -- Retry an unfulfilled request at most once per 2s; a fresh opening
      -- request never waits on a previous closing request.
      if want~=nil and (t.lastWant~=want or not t.last or now-t.last>=2) then
       t.last=now;t.lastWant=want
       local ok=pcall(function()door:RequestTrigger_ServerInternal(c.id,want)end)
       local _,actual=inspect(door,c)
       log("DOORS request "..(want==0 and "open" or "close").." sent="..tostring(ok).." readback="..tostring(actual))
       if want==1 and actual==1 then tracked[k]=nil end
      end
     else
      tracked[k]=nil
      if not skipped[k] and total<=250 then skipped[k]=true;log("DOORS skipped unverified model "..tostring(call(door,"GetFullName")).." (ownership, lock, class or state)")end
     end
    end
   else
    tracked[k]=nil
   end
  end
  if not reported then reported=true;log("DOORS standalone scan active; observed="..observed.." / loaded="..total.."; locked/foreign/unknown models excluded")end
 end
 return self
end
return M
