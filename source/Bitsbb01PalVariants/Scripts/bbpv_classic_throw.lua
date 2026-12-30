-- Workshop independent standalone throw experiment. Uses native mapped action,
-- native sphere weapon and montage notify; no third-party scripts embedded.
local M={}
local tickPath="/Game/Pal/Blueprint/Controller/BP_PalPlayerController.BP_PalPlayerController_C:ReceiveTick"
local notifyPath="/Game/Pal/Blueprint/Weapon/BP_ThrowWeaponBase.BP_ThrowWeaponBase_C:On Throw"
local animPath="/Game/Pal/Animation/Character/Player/Female/Throw/AM_Player_Female_Throw.AM_Player_Female_Throw"
local function try(f,...) if type(f)~="function" then return nil end;local ok,r=pcall(f,...);if ok then return r end end
local function get(o,k)return try(function()return o[k]end)end
local function invoke(o,k,...) local a=table.pack(...);return pcall(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function call(o,k,...)local ok,r=invoke(o,k,...);if ok then return r end end
local function valid(o)return call(o,"IsValid")==true end
local function same(a,b)local x,y=call(a,"GetAddress"),call(b,"GetAddress");return valid(a) and valid(b) and (a==b or x~=nil and x==y)end
local function localStandalone(pc)
 if not valid(pc) or call(pc,"IsLocalPlayerController")~=true then return end
 local p=get(pc,"Character");if not valid(p) then p=call(pc,"K2_GetPawn") end
 if not valid(p) or call(p,"HasAuthority")~=true then return end
 local u=try(StaticFindObject,"/Script/Pal.Default__PalUtility")
 local mode=call(u,"GetNetMode",p);local n=type(mode)=="string" and mode or call(mode,"ToString")
 if mode~=0 and (not n or not n:lower():find("standalone",1,true)) then return end
 return p
end
local function keys(pc)
 local input=get(pc,"PlayerInput");local result,seen={},{}
 for category=0,1 do
  local res=call(input,"GetActionConfigKeys",FName("ThrowPal"),category)
  for _,field in ipairs({"MainKey","SecondaryKey"}) do
   local k=get(get(res,field),"KeyName");local n=type(k)=="string" and k or call(k,"ToString")
   if n and n~="" and n~="None" and not seen[n] then seen[n]=true;result[#result+1]={KeyName=FName(n)} end
  end
 end
 return result
end
local function down(pc,ks)
 local held=false
 for _,k in ipairs(ks) do local b=call(pc,"IsInputKeyDown",k);if type(b)~="boolean" then return nil end;held=held or b end
 return held
end
local function unsafe(pc,p)
 if call(pc,"IsRiding")~=false or call(pc,"IsSwimming")==true then return true end
 local mode=get(get(p,"CharacterMovement"),"MovementMode")
 if mode~=1 and mode~=3 then return true end
 local builder=get(p,"BuilderComponent")
 if call(builder,"IsDismantling")==true or call(builder,"IsInPaintingMode")==true then return true end
 local fish=get(p,"BP_PalFishingComponent")
 if call(fish,"IsFishing")==true or call(fish,"IsAiming")==true or call(fish,"IsCatchBattle")==true then return true end
 local view=call(pc,"GetViewTarget")
 if valid(view) and not same(view,p) then return true end
 for _,w in ipairs(try(FindAllOf,"WBP_MenuESC_C") or {}) do if valid(w) and call(w,"IsVisible")==true then return true end end
 return false
end
function M.new(folder,log)
 -- Fresh installs default to classic throwing. Honor an explicit saved choice.
 local f=io.open(folder.."bbpv-classic-throw.txt","r")
 local enabled=true
 if f then
  local saved=(f:read("*a") or ""):match("^%s*(.-)%s*$")
  f:close()
  enabled=saved=="on"
 end
 local self={};local flagPC,session,lease=nil,nil,nil;local tickHook,notifyHook=false,false;local armed,previousDown=false,false;local reason="waiting for world";local failed=false;local painting
 local function say(s)log("CLASSIC THROW "..s)end
 local function status(s)if reason~=s then reason=s;say(s)end end
 local function flag(pc,on)
  if on and same(flagPC,pc) then return true end
  if not on and not valid(flagPC) then flagPC=nil;return true end
  if on and valid(flagPC) and not same(flagPC,pc) then return false end
  local target=on and pc or flagPC
  local ok,result=invoke(target,"SetDisableThrowPalFlag",FName("Bitsbb01WorkshopClassic"),on)
  if not ok or result==false then status("native summon flag failed");return false end
  flagPC=on and pc or nil;return true
 end
 local function restore()
  local l=lease;if not l then return true end
  if not valid(l.shooter) then lease=nil;return true end
  local cur=call(l.shooter,"GetHasWeapon")
  if not valid(cur) then lease=nil;failed=true;say("weapon readback unavailable; native control released");return false end
  if not same(cur,l.ball) then lease=nil;say("weapon restored");return true end
  l.state="restoring"
  -- Native equip can complete asynchronously after the throw montage. Do not
  -- call equip/end-aim again on every controller tick.
  local now=os.time()
  if l.restoreAfter and now<l.restoreAfter then return false end
  local attempts=l.restoreAttempts or 0
  if attempts>=2 then
   lease=nil;failed=true;status("recovery needed; equip a weapon manually")
   say("weapon restoration timed out; native control released");return false
  end
  l.restoreAttempts=attempts+1;l.restoreAfter=now+2
  if attempts==0 then
   call(l.shooter,"EndAim",true)
   call(l.selector,"TryEquipNowSelectedWeapon")
  elseif valid(l.old) then call(l.shooter,"AttachWeapon",l.old,false)end
  if not same(call(l.shooter,"GetHasWeapon"),l.ball) then
   local current=call(l.shooter,"GetHasWeapon")
   if valid(current) then lease=nil;say("weapon restored");return true end
  end
  status("weapon restore pending");return false
 end
 function self.cleanup()
  restore();flag(nil,false);session=nil;armed=false;previousDown=false
 end
 function self.mapCleanup()
  self.cleanup()
  -- Never carry world-specific UObject references across a level transition.
  lease=nil;flagPC=nil;session=nil;failed=false
 end
 function self.status()return not enabled and "OFF" or failed and "ON / recovery needed" or flagPC and "ON / summon button" or "ON / "..reason end
 function self.toggle()
  if not enabled and io.open then
   local root=folder:match("^(.*[/\\])Bitsbb01PalVariants[/\\]Scripts[/\\]$")
   local other=root and io.open(root.."FullSphereSummon/Scripts/main.lua","r");if other then other:close();return false,"Remove FullSphereSummon before enabling" end
  end
  local out=io.open(folder.."bbpv-classic-throw.txt","w");if not out then return false,"Save failed"end
  local w=out:write(enabled and "off" or "on");local c=out:close();if not w or not c then return false,"Save failed" end
  enabled=not enabled;failed=false;self.cleanup();status(enabled and "waiting for world" or "disabled");return true,self.status()
 end
 function self.setAppearance(fn)painting=fn end
 local function context(pc,p)
  if session and same(session.pc,pc) and same(session.p,p) and valid(session.holder) then return session end
  local holder
  for _,h in ipairs(try(FindAllOf,"BP_OtomoPalHolderComponent_C") or {}) do
   if valid(h) then local owner=call(h,"GetOwner");if same(owner,pc) or same(owner,p) then holder=h;break end end
  end
  if not valid(holder) then
   for _,h in ipairs(try(FindAllOf,"BP_OtomoPalHolderComponent_C") or {}) do if valid(h) and not (call(h,"GetFullName") or ""):find("Default__",1,true) then if holder then return end;holder=h end end
  end
  if not valid(holder) then status("holder unavailable");return end
  session={pc=pc,p=p,holder=holder,ks=keys(pc),frames=0,montage=try(LoadAsset,animPath)}
  say("resolved summon keys="..#session.ks)
  return session
 end
 local function frame(pc)
  local p=localStandalone(pc)
  if not p then return end
  if lease and not same(lease.pawn,p) then
   lease=nil;flag(nil,false);session=nil;armed=false;previousDown=false
  end
  if not enabled or failed then if lease then restore()end;if flagPC then flag(nil,false)end;return end
  if session and not same(session.p,p) then self.mapCleanup()end
  if lease and lease.state=="restoring" then restore();flag(nil,false);return end
  local root=folder:match("^(.*[/\\])Bitsbb01PalVariants[/\\]Scripts[/\\]$")
  if not session and root then local other=io.open(root.."FullSphereSummon/Scripts/main.lua","r");if other then other:close();status("external FSS conflict");return end end
  local ctx=context(pc,p);if not ctx then return end
  ctx.frames=ctx.frames+1
  if ctx.frames%120==0 and not lease then ctx.ks=keys(pc);if not valid(ctx.montage) then ctx.montage=try(LoadAsset,animPath)end end
  if lease then
   local l=lease
   if l.state=="flight" then
    if l.notified then l.after=(l.after or 0)+1 end
    if (l.after or 0)>=2 or call(l.anim,"Montage_IsPlaying",l.montage)==false or os.time()>=l.deadline then
     say(l.notified and "native throw notify observed" or "no native throw notify; returning to vanilla")
     if not l.notified then failed=true end
     restore();flag(nil,false);armed=false
    end
    return
   end
   if unsafe(pc,p) or not same(call(l.shooter,"GetHasWeapon"),l.ball) then self.cleanup();return end
   local held=down(pc,ctx.ks)
   if held==nil or os.time()>=l.deadline then self.cleanup();return end
   if held then return end
   l.state="flight";l.deadline=os.time()+5;l.notified=false
   local duration=call(l.anim,"Montage_Play",l.montage,1.0,0,0.0,true)
   call(l.shooter,"EndAim",true)
   if type(duration)~="number" or duration<=0 then failed=true;self.cleanup();say("montage rejected") else say("native throw montage released")end
   return
  end
  local selector=get(p,"LoadoutSelectorComponent");local shooter=get(p,"ShooterComponent");local ball=get(selector,"ThrowOtomoPalWeapon");local old=call(shooter,"GetHasWeapon")
  local anim=call(get(p,"Mesh"),"GetAnimInstance")
  local active=call(ctx.holder,"IsActivatedSelectOtomo")
  local okSpawn,spawned=invoke(ctx.holder,"TryGetSpawnedOtomo")
  local held=down(pc,ctx.ks)
  if unsafe(pc,p) or not notifyHook or not valid(ctx.montage) or not valid(anim) or not valid(ball) or not valid(old) or same(ball,old) or active~=false or not okSpawn or valid(spawned) or held==nil or #ctx.ks==0 or call(shooter,"CanChangeNextWeapon")~=true then
   flag(nil,false);armed=false;previousDown=false;status("vanilla / unsupported context or Pal active");return
  end
  -- Arm only after observing release; never consume the press that enabled the toggle.
  if not armed then if not held and flag(pc,true) then armed=true;status("mapped summon ready")end;previousDown=held;return end
  local pressed=held and not previousDown;previousDown=held
  if not pressed then return end
  lease={state="aim",pawn=p,selector=selector,ball=ball,old=old,shooter=shooter,anim=anim,montage=ctx.montage,deadline=os.time()+30}
  local ok=invoke(shooter,"AttachWeapon",ball,false)
  local aim=ok and same(call(shooter,"GetHasWeapon"),ball) and invoke(shooter,"SetAiming",1,true)
  if not aim then failed=true;self.cleanup();say("sphere equip/aim rejected");return end
  if painting then pcall(painting,ball)end
  status("aiming; release summon button")
 end
 function self.install()self.tick()end
 function self.tick()
  if not enabled then return end
  if not tickHook and valid(try(StaticFindObject,tickPath)) then
   tickHook=pcall(RegisterHook,tickPath,function(c)
    local pc=call(c,"get") or c
    local ok,e=pcall(frame,pc);if not ok then failed=true;self.cleanup();say("recovered error "..tostring(e)) end
   end)
   if tickHook then say("controller tick hook registered")end
  end
  if not notifyHook and valid(try(StaticFindObject,notifyPath)) then
   notifyHook=pcall(RegisterHook,notifyPath,function(c)
    local weapon=call(c,"get") or c
    if lease and lease.state=="flight" and same(weapon,lease.ball) then lease.notified=true end
   end)
   if notifyHook then say("native throw notification hook registered")end
  end
 end
 return self
end
return M
