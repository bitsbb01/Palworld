-- Independent visual-only native sphere adapter. No external mod code or assets.
local M={}
local materials={Default="",Normal="PalSphere",Mega="MegaPalSphere",Giga="GigaPalSphere",Hyper="TeraPalSphere",Ultra="MasterPalSphere",Legendary="LegendPalSphere",Ultimate="UltimatePalSphere",Exotic="ExoticPalSphere",Sol="PalSphere_Crystal_Ancient_1",Ancient="PalSphere_Crystal_Ancient_2"}
local order={"Default","Normal","Mega","Giga","Hyper","Ultra","Legendary","Ultimate","Exotic","Sol","Ancient"}
local prefix="/Game/Pal/Model/Weapon/PalSphere/PalSphere_001/Material/"
local function path(k)
 local n=materials[k];if not n or n=="" then return nil end
 n="MI_"..n..((k=="Sol" or k=="Ancient") and "" or "_Crystal")
 return prefix..n.."."..n
end
local known={};local tierByPath={};for _,k in ipairs(order) do local p=path(k);if p then known[p]=true;tierByPath[p]=k end end
-- Additional Ultimate crystal variants found in the uploaded reference's PAK index.
for _,n in ipairs({"MI_UltimatePalSphere_Crystal1","MI_UltimatePalSphere_Crystal1_2"}) do
 local q=prefix..n.."."..n;known[q]=true;tierByPath[q]="Ultimate"
end
local function try(f,...) local ok,r=pcall(f,...);if ok then return r end end
local function get(o,k) if o then return try(function()return o[k] end) end end
local function call(o,k,...) local v=table.pack(...);return try(function()return o[k](o,table.unpack(v,1,v.n)) end) end
local function valid(o)return call(o,"IsValid")==true end
local function same(a,b)return valid(a) and valid(b) and (try(function()return a==b end)==true or (call(a,"GetAddress")~=nil and call(a,"GetAddress")==call(b,"GetAddress"))) end
local function name(o)return valid(o) and call(o,"GetFullName") or "" end
local function asset(o) return name(o):match("^[^ ]+ (.+)$") or "" end
local function read(p)local f=io.open(p,"rb");if not f then return nil end;local x=f:read(100);f:close();return x end
local function fileExists(p)local f=io.open(p,"rb");if f then f:close();return true end;return false end
local function write(p,v)local f=io.open(p,"wb");if not f then return false end;local w=f:write(v);local c=f:close();return w and c and true or false end
local gold=prefix.."MI_PalSphere_Gold.MI_PalSphere_Gold"
local sphereMeshes={
 ["/Game/Pal/Model/Weapon/PalSphere/PalSphere_001/SK_Weapon_PalSphere_001.SK_Weapon_PalSphere_001"]=true,
 ["/Game/Pal/Blueprint/Item/VisualModel/Base/SM_Orb_x500.SM_Orb_x500"]=true
}
local function sphereMesh(c)
 if not valid(c) then return false end
 local m=call(c,"GetStaticMesh")
 if valid(m) then return sphereMeshes[asset(m)]==true end
 m=call(c,"GetSkeletalMeshAsset")
 if valid(m) then return sphereMeshes[asset(m)]==true end
 for _,k in ipairs({"StaticMesh","SkeletalMesh","SkeletalMeshAsset"}) do
  m=get(c,k);if valid(m) then return sphereMeshes[asset(m)]==true end
 end
 return false
end
local function basePath(mat)
 for _=1,8 do
  if not valid(mat) then return "" end
  local p=asset(mat)
  if p==gold or tierByPath[p] then return p end
  local parent=get(mat,"Parent")
  if not valid(parent) or same(parent,mat) then return "" end
  mat=parent
 end
 return ""
end
function M.new(root,folder,log)
 local self={};local mode=read(folder.."bbpv-summon-tier.txt") or "Default";if not materials[mode] then mode="Default" end
 local active,hooks,evidence,textures={},{},{},{}
 local function isCapture(role)return role=="capture" or role=="captureFlight" end
 local iconRoot=root.."PalSchema/mods/Bitsbb01SphereIcons/"
 local iconGate
 local ok,gate=pcall(function()
  local manifest=dofile(folder.."bbpv_workshop_manifest.lua")
  return dofile(folder.."bbpv_workshop_data.lua").new(iconRoot,manifest.Bitsbb01SphereIcons,log)
 end)
 if ok then iconGate=gate end
 local window,discovery,scanClock,manualScan=0,false,0,false
 local learnedClasses={}
 local currentWorld

 local skinPath,capturePath=folder.."bbpv-sphere-shell.txt",folder.."bbpv-capture-shell.txt"
 local marker=folder.."bbpv-sphere-v065-init.txt"
 -- Explicit one-time migration: this release enables both requested shell systems.
 -- Choices made after migration are retained on subsequent starts.
 if read(marker)~="done" then
  if write(skinPath,"on") and write(capturePath,"on") then write(marker,"done") end
 end
 local custom=read(skinPath)~="off";local capture=read(capturePath)~="off"
 local function once(k,msg) if not evidence[k] then evidence[k]=true;log(msg) end end
 local function conflict()
  return fileExists(root.."FullSphereSummon/Scripts/main.lua") or _G.FullSphereSummonActiveBackend~=nil
 end
 local function shell(component,original,tier)
  local lib=try(StaticFindObject,"/Script/Engine.Default__KismetMaterialLibrary")
  local render=try(StaticFindObject,"/Script/Engine.Default__KismetRenderingLibrary")
  local tex=textures[tier]
  if not valid(tex) then
   local fname=folder.."../Textures/SphereShell/"..tier..".png"
   if not fileExists(fname) then once("missing:"..tier,"SPHERE missing shell "..tier);return end
   tex=call(render,"ImportFileAsTexture2D",component,fname)
   local tc=try(StaticFindObject,"/Script/Engine.Texture2D")
   if not valid(tex) or not valid(tc) or call(tex,"IsA",tc)~=true then once("import:"..tier,"SPHERE import not verified "..tier);return end
   textures[tier]=tex
  end
  local mid=call(lib,"CreateDynamicMaterialInstance",component,original,FName("None"),0)
  if not valid(mid) then once("mid","SPHERE MID creation failed");return end
  local key=FName("Base Texture")
  if not valid(call(mid,"K2_GetTextureParameterValue",key)) then once("param","SPHERE Base Texture not verified");return end
  call(mid,"SetTextureParameterValue",key,tex)
  if not same(call(mid,"K2_GetTextureParameterValue",key),tex) then once("readback","SPHERE texture readback failed");return end
  -- Native gold shell's Metallic=1 was logged. A less reflective finish makes the
  -- original tier designs easier to see. Never change the shared base material.
  local metal=FName("Metallic")
  local old=call(mid,"K2_GetScalarParameterValue",metal)
  if type(old)=="number" and math.abs(old-1)<0.01 then
   call(mid,"SetScalarParameterValue",metal,0.38)
   local now=call(mid,"K2_GetScalarParameterValue",metal)
   if type(now)=="number" and math.abs(now-0.38)<0.01 then once("metal","SPHERE shell Metallic readback=0.38") end
  end
  return mid
 end
 local function release(filter)
  local pending,ok={},true
  for _,r in ipairs(active) do
   if valid(r.c) then
    if not filter or filter(r) then
     local current=call(r.c,"GetMaterial",r.slot)
     if same(current,r.applied) and valid(r.original) then
      call(r.c,"SetMaterial",r.slot,r.original)
      if not same(call(r.c,"GetMaterial",r.slot),r.original) then pending[#pending+1]=r;ok=false end
     elseif not valid(current) then pending[#pending+1]=r;ok=false end
    else pending[#pending+1]=r end
   end
  end
  active=pending;return ok
 end
 local function localPawn()
  local ok,h=pcall(require,"UEHelpers");if not ok then return end
  local pc=try(h.GetPlayerController)
  if not valid(pc) or (call(pc,"IsLocalPlayerController")~=true and call(pc,"IsLocalController")~=true) then return end
  local p=get(pc,"Character");if not valid(p) then p=call(pc,"K2_GetPawn") end
  if not valid(p) or call(p,"HasAuthority")~=true then return end
  local u=try(StaticFindObject,"/Script/Pal.Default__PalUtility")
  local net=call(u,"GetNetMode",p)
  local n=type(net)=="string" and net or call(net,"ToString")
  if net~=0 and not (n and n:lower():find("standalone",1,true)) then return end
  return p
 end
 local function lease(c,slot)
  for _,r in ipairs(active) do
   if same(r.c,c) and r.slot==slot then return r end
  end
 end
 local function assign(c,slot,original,target,role,tier,owner)
  if not valid(target) or not valid(original) or #active>=64 or lease(c,slot) then return false end
  call(c,"SetMaterial",slot,target)
  if not same(call(c,"GetMaterial",slot),target) then return false end
  active[#active+1]={c=c,slot=slot,original=original,applied=target,role=role,tier=tier,owner=owner}
  return true
 end
 local function apply(c,role,owner)
  if not valid(c) or conflict() then return end
  local count=call(c,"GetNumMaterials")
  if type(count)~="number" or count<1 or count>16 then return false end
  -- A native render reassignment invalidates only the changed lease.
  release(function(r)return same(r.c,c) and not same(call(c,"GetMaterial",r.slot),r.applied) end)
  local tier,crystals,shells=nil,{},{}
  local exactMesh=sphereMesh(c)
  for i=0,count-1 do
   local m=call(c,"GetMaterial",i)
   local r=lease(c,i)
   if r and same(m,r.applied) then m=r.original end
   local mp=basePath(m)
   if tierByPath[mp] then
    if tier and tier~=tierByPath[mp] then release(function(r)return same(r.c,c) end);return false end
    tier=tierByPath[mp];crystals[#crystals+1]={slot=i,original=m}
   elseif mp==gold then shells[#shells+1]={slot=i,original=m} end
  end
  -- The reference PAK replaces the exact static orb & skeletal sphere mesh.
  -- Accept an exact mesh with crystal-only slot(s); on every other mesh
  -- require precisely one known crystal and one known native gold shell.
  if not tier or (not exactMesh and (#crystals~=1 or #shells~=1)) then
   release(function(r)return same(r.c,c) end)
   local oname=name(owner)
   if role~="capture" or oname:lower():find("sphere",1,true) then
    once("pair:"..role..":"..(oname:match("^([^ ]+)") or "unknown"),
      "SPHERE "..role.." no verified sphere mesh/material pairing; native retained")
   end
   return false
  end
  local desired=tier
  local enabled=(isCapture(role) and capture) or (not isCapture(role) and custom)
  if not isCapture(role) and mode~="Default" then desired=mode end
  local slots={}
  for _,v in ipairs(shells) do slots[#slots+1]=v end
  for _,v in ipairs(crystals) do slots[#slots+1]=v end
  local all=enabled
  for _,v in ipairs(slots) do
   local r=lease(c,v.slot)
   if not r or r.role~=role or r.tier~=desired or not same(call(c,"GetMaterial",v.slot),r.applied) then all=false end
  end
  if all then return true end
  if not release(function(r)return same(r.c,c) end) then return false end
  if not enabled then
   if not isCapture(role) and mode~="Default" then
    local dp=path(mode);local target=try(StaticFindObject,dp)
    if not valid(target) then target=try(LoadAsset,dp) end
    if valid(target) and asset(target)==dp then
     for _,v in ipairs(crystals) do
      if not same(target,v.original) then assign(c,v.slot,v.original,target,role,mode,owner) end
     end
    end
   end
   return false
  end
  if #active+#slots>64 then return false end
  local donor=shells[1] and shells[1].original or try(StaticFindObject,gold)
  if not valid(donor) then donor=try(LoadAsset,gold) end
  if not valid(donor) or basePath(donor)~=gold then
   once("donor:"..role,"SPHERE native gold donor unavailable; original retained")
   return false
  end
  local mid=shell(c,donor,desired)
  if not valid(mid) then return false end
  for _,v in ipairs(slots) do
   if not assign(c,v.slot,v.original,mid,role,desired,owner) then
    release(function(r)return same(r.c,c) end)
    once("fullfail:"..role,"SPHERE full finish rejected; original restored")
    return false
   end
  end
  log("SPHERE "..role.." actual="..tier.." full finish="..desired.." slots="..#slots.." verified | "..name(owner)..(exactMesh and " | exact mesh" or " | verified pair"))
  return true
 end
 local function handle(ctx)
  if conflict() then return end
  local action=call(ctx,"get");local p=localPawn()
  if valid(p) and same(call(action,"GetActionCharacter"),p) then apply(get(action,"BallComponent"),"summon",action) end
 end
 -- Class names are discovery probes only; writes always require the exact
 -- native shell/crystal material pair, verified local ownership and a live component.
 local flightNames={"BP_ThrowPal_ThrowObject_C","BP_PalSphere_C","PalBullet"}
 local classicFlight="BP_ThrowPal_ThrowObject_C"
 local function classname(o)
  local c=call(o,"GetClass");local n=call(c,"GetName")
  if type(n)=="string" then return n end
  return name(o):match("^([^ ]+)") or ""
 end
 local function isSphereName(o)
  local n=(classname(o).." "..name(o)):lower()
  return n:find("sphere",1,true) or n:find("capture",1,true) or n:find("palball",1,true) or n:find("throwpal",1,true)
 end
 local function belongs(o,p)
  local pc=call(p,"GetController")
  local weapon=call(get(p,"ShooterComponent"),"GetHasWeapon")
  local classic=get(get(p,"LoadoutSelectorComponent"),"ThrowOtomoPalWeapon")
  local queue={o};local seen={};local steps=0
  while #queue>0 and steps<12 do
   local a=table.remove(queue,1);steps=steps+1
   if valid(a) then
    if same(a,p) or same(a,pc) or same(a,weapon) or same(a,classic) then return true end
    local k=call(a,"GetAddress") or name(a)
    if not seen[k] then
     seen[k]=true
     for _,v in ipairs({"GetOwner","GetInstigator","GetAttachParentActor","GetInstigatorController"}) do
      local x=call(a,v);
      if valid(x) and not same(x,a) then queue[#queue+1]=x end
     end
    end
   end
  end
  return false
 end
 local function paintOwned(weapon,role)
  if not valid(weapon) then return false end
  local done=false;local visited={}
  local function visit(c)
   if not valid(c) then return end
   local id=call(c,"GetAddress") or name(c)
   if visited[id] then return end;visited[id]=true
   local owner=call(c,"GetOwner")
   if not same(owner,weapon) then return end
   if apply(c,role,weapon) then done=true end
  end
  -- Direct native sphere mesh is documented in the private prior reference.
  visit(get(weapon,"SK_Weapon_PalSphere_001"))
  visit(get(weapon,"StaticMeshComponent"))
  local cls=try(StaticFindObject,"/Script/Engine.MeshComponent")
  local list=valid(cls) and call(weapon,"GetComponentsByClass",cls)
  if list then
   if type(list)=="table" then
    for _,entry in ipairs(list) do visit(call(entry,"get") or entry) end
   else
    call(list,"ForEach",function(_,entry)visit(call(entry,"get") or entry);return false end)
   end
   -- Lua mocks and UE4SS TArray wrappers may expose ForEach on a table.
   if type(list)=="table" and type(list.ForEach)=="function" then
    call(list,"ForEach",function(_,entry)visit(call(entry,"get") or entry);return false end)
   end
  end
  return done
 end
 local function paintFlight(actor,p,exactEvidence,verifiedComponent)
  if not valid(actor) or name(actor):find("Default__",1,true) or not (exactEvidence or learnedClasses[classname(actor)] or isSphereName(actor)) then return false end
  local typeName=classname(actor)
  if not belongs(actor,p) then
   once("unowned:"..typeName,"SPHERE observed "..typeName.." without local ownership; no write")
   return false
  end
  local current=call(get(p,"ShooterComponent"),"GetHasWeapon")
  local classic=get(get(p,"LoadoutSelectorComponent"),"ThrowOtomoPalWeapon")
  if same(actor,current) or same(actor,classic) then return false end
  local role=typeName==classicFlight and "classicFlight" or "captureFlight"
  if not ((isCapture(role) and capture) or (not isCapture(role) and custom)) then return false end
  if (valid(verifiedComponent) and same(call(verifiedComponent,"GetOwner"),actor) and apply(verifiedComponent,role,actor)) or paintOwned(actor,role) then
   if typeName~="" then learnedClasses[typeName]=true end
   once("flight:"..typeName,"SPHERE flight class verified "..typeName)
   return true
  end
  return false
 end
 local function scanFlights(p)
  if type(FindAllOf)~="function" then return false end
  local seen={};local found=false
  local function visitClass(n)
   if seen[n] then return end;seen[n]=true
   local a=try(FindAllOf,n);if type(a)~="table" then return end
   for i=1,math.min(#a,100) do if paintFlight(a[i],p) then found=true end end
  end
  for n in pairs(learnedClasses) do visitClass(n) end
  for _,n in ipairs(flightNames) do visitClass(n) end
  return found
 end
 local function discover(p)
  -- One bounded diagnostic pass after first local sphere throw per map. It
  -- discovers actual scene owner classes; no blanket shared-material writes.
  if type(FindAllOf)~="function" then return end
  for _,cls in ipairs({"SkeletalMeshComponent","StaticMeshComponent"}) do
   local a=try(FindAllOf,cls)
   if type(a)=="table" then
    for i=1,math.min(#a,18000) do
     local c=a[i]
     if valid(c) then
      local n=name(c):lower()
      if n:find("sphere",1,true) or n:find("capture",1,true) or n:find("palball",1,true) or n:find("throwpal",1,true) or sphereMesh(c) then
       local owner=call(c,"GetOwner")
       if valid(owner) and (isSphereName(owner) or sphereMesh(c)) then
        local cl=classname(owner)
        once("discover:"..cl,"SPHERE scene candidate "..cl.." | "..name(c).." | "..(belongs(owner,p) and "local" or "ownership unverified"))
        paintFlight(owner,p,sphereMesh(c),c)
       end
      end
     end
    end
   end
  end
 end
 function self.setup()
  for _,k in ipairs({"Spawn","Return"}) do
   local p="/Game/Pal/Blueprint/Action/Palmi/BP_Action"..k.."OtomoPal.BP_Action"..k.."OtomoPal_C:AttachBallModel"
   if not hooks[p] and valid(try(StaticFindObject,p)) and type(RegisterHook)=="function" then
    local ok=pcall(RegisterHook,p,handle)
    if ok then hooks[p]=true;log("Standalone sphere observer registered: "..k) end
   end
  end
  local throwPath="/Game/Pal/Blueprint/Weapon/BP_ThrowWeaponBase.BP_ThrowWeaponBase_C:On Throw"
  if not hooks[throwPath] and valid(try(StaticFindObject,throwPath)) and type(RegisterHook)=="function" then
   local ok=pcall(RegisterHook,throwPath,function(ctx)
    local p=localPawn();local w=call(ctx,"get") or ctx
    if valid(p) and valid(w) and isSphereName(w) and belongs(w,p) then
     window=24
     once("throw:"..classname(w),"SPHERE local throw detected "..classname(w))
    end
   end)
   if ok then hooks[throwPath]=true;log("SPHERE local throw observer registered") end
  end
 end
 function self.paintClassic(ball)
  local p=localPawn()
  if not valid(p) or conflict() then return end
  local selected=get(get(p,"LoadoutSelectorComponent"),"ThrowOtomoPalWeapon")
  if same(ball,selected) then paintOwned(ball,"classic");window=24 end
 end
 function self.captureTick()
  if conflict() then release();return end
  local p=localPawn()
  if not valid(p) then release();return end
  if not same(currentWorld,p) then currentWorld=p;discovery=false;window=0;scanClock=0 end
  local weapon=call(get(p,"ShooterComponent"),"GetHasWeapon")
  local classic=get(get(p,"LoadoutSelectorComponent"),"ThrowOtomoPalWeapon")
  local role=same(weapon,classic) and "classic" or "capture"
  release(function(r)
   if r.role=="summon" or r.role=="captureFlight" or r.role=="classicFlight" then return not valid(r.owner) end
   return not same(r.owner,weapon) or r.role~=role or (r.role=="capture" and not capture)
  end)
  if role=="classic" or capture then
   if isSphereName(weapon) then once("held:"..classname(weapon),"SPHERE held candidate "..classname(weapon)) end
   if role=="classic" or isSphereName(weapon) or scanClock%4==0 then paintOwned(weapon,role) end
  end
  scanClock=scanClock+1
  if (capture or custom) and (window>0 and scanClock%2==0 or scanClock%16==0) then
   local found=scanFlights(p)
   if window>0 then
    window=window-2
    if window<=20 and not discovery and (manualScan or not found) then
     discovery=true;manualScan=false;discover(p)
    end
   end
  end
 end
 function self.scan()
  discovery=false;manualScan=true;window=36
  return true,"Scan armed. Close menu and throw a sphere now."
 end
 function self.toggleIcons()
  if not iconGate then return false,"Icon data unavailable" end
  return iconGate.toggle()
 end
 function self.status()
  local n=0;for _ in pairs(hooks) do n=n+1 end
  return {tier=mode,blocked=conflict(),hooks=n,custom=custom and "ON" or "OFF",capture=capture and "ON" or "OFF",icons=iconGate and iconGate.status().selected or "Unavailable",active=#active}
 end
 function self.toggleCapture()
  if not release(function(r)return isCapture(r.role) end) then return false,"Restoration pending" end
  if not write(capturePath,capture and "off" or "on") then return false,"Save failed" end
  capture=not capture;return true,self.status().capture
 end
 function self.next()
  if conflict() then return false,"Move FullSphereSummon outside Mods and restart first" end
  if not release(function(r)return not isCapture(r.role) end) then return false,"Previous material restoration pending" end
  for i,k in ipairs(order) do if k==mode then
   local next=order[i%#order+1];if not write(folder.."bbpv-summon-tier.txt",next) then return false,"Could not save" end
   mode=next;self.setup();return true,"Saved; summon uses "..mode
  end end
 end
 function self.toggleShell()
  if not release(function(r)return not isCapture(r.role) end) then return false,"Restoration pending" end
  if not write(skinPath,custom and "off" or "on") then return false,"Save failed" end
  custom=not custom;return true,self.status().custom
 end
 function self.reset()
  if not release() then return false,"Restoration pending" end
  if not write(skinPath,"off") or not write(capturePath,"off") or not write(folder.."bbpv-summon-tier.txt","Default") then return false,"Save failed; retry restore" end
  mode="Default";custom=false;capture=false;return true,"Native sphere appearance restored"
 end
 function self.cleanup()release();textures={};window=0;discovery=false;currentWorld=nil;scanClock=0;manualScan=false;learnedClasses={} end
 return self
end
M.path=path
return M
