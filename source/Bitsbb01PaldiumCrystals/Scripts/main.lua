-- Bitsbb01 Workshop - original faceted crystal and ore accents, private gameplay test.
-- Standalone, decorative only. Never change original mesh, collision,
-- resource data, respawn or item production. All mutations are to owned,
-- transient procedural mesh children created by this module.
local config=require("bbpv_crystal_config")
local scope=require("bbpv_crystal_scope")
local oreDiagnostic=require("bbpv_ore_diagnostic")
local geometry=require("bbpv_crystal_geometry")
local backend=require("bbpv_crystal_backend")
local function log(s) print("[Bitsbb01PaldiumCrystals] "..s.."\n") end
local function try(f,...)local ok,r=pcall(f,...);if ok then return r,true end;return nil,false,tostring(r)end
local function get(o,k)return try(function()return o[k]end)end
local function call(o,k,...)local a=table.pack(...);return try(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function unwrap(o)return call(o,"get")or o end
local function valid(o)return o~=nil and call(o,"IsValid")==true end
local function addr(o)return valid(o)and call(o,"GetAddress")or nil end
local function same(a,b)local x,y=addr(a),addr(b);return x~=nil and y~=nil and x==y end
local function name(o)local n=valid(o)and call(o,"GetFullName");return type(n)=="string"and n or ""end
local function find(path)return try(StaticFindObject,path)end
local api={get=get,call=call,valid=valid,same=same,name=name,find=find,none=function()return FName("None")end,class=function()
 local c=find("/Script/ProceduralMeshComponent.ProceduralMeshComponent");if valid(c)then return c end
end}
local source=debug.getinfo(1,"S").source
local folder=type(source)=="string"and source:sub(1,1)=="@"and source:sub(2):match("^(.*[/\\])")
if not folder then log("disabled: script path unavailable");return end
local function xyz(o)
 local x,y,z=get(o,"X"),get(o,"Y"),get(o,"Z")
 if type(x)=="number"and type(y)=="number"and type(z)=="number"and x==x and y==y and z==z and math.max(math.abs(x),math.abs(y),math.abs(z))<1e8 then return {X=x,Y=y,Z=z}end
end
local function dist(a,b)if not a or not b then return math.huge end;return math.sqrt((a.X-b.X)^2+(a.Y-b.Y)^2+(a.Z-b.Z)^2)end
local function localWorld()
 local h=try(require,"UEHelpers");local pc=h and try(h.GetPlayerController)
 if not valid(pc)or call(pc,"HasAuthority")~=true or (call(pc,"IsLocalController")~=true and call(pc,"IsLocalPlayerController")~=true)then return end
 local p=call(pc,"K2_GetPawn");if not valid(p)then return end
 local n=call(pc,"GetNetMode")
 if n~=0 and n~="Standalone"and n~="NM_Standalone"and(n~=nil or call(find("/Script/Engine.Default__KismetSystemLibrary"),"IsStandalone",p)~=true)then return end
 return addr(call(p,"GetWorld")),xyz(call(p,"K2_GetActorLocation")),p
end
local function mesh(c)local o=unwrap(call(c,"GetStaticMesh"));if valid(o)then return o end;return unwrap(get(c,"StaticMesh"))end
local function idOf(actor)
 local model=unwrap(call(actor,"GetModel"))
 return call(unwrap(call(model,"TryGetMapObjectId")),"ToString")or call(unwrap(get(actor,"BuildObjectId")),"ToString")
end
local rejected={}
local oreSeen,oreCount={},0
local function observeOre(c,mn,world,knownActor)
 -- Reuse the existing v0.7.19 scan/callback only. No new discovery, actor
 -- classes, material calls, native hooks, traces, spawner reads or writes.
 if oreCount>=32 then return end
 local knownName=knownActor and name(knownActor) or ""
 local knownRock=knownName:match("^BP_MapObject_DamagableRock%d+_C ")~=nil
 if not oreDiagnostic.relevant(mn,knownRock)then return end
 local actor=knownActor or unwrap(call(c,"GetOwner"))
 if not valid(actor)or addr(call(actor,"GetWorld"))~=world then return end
 local cls=name(actor):match("^(%S+) ")
 local k=oreDiagnostic.record(mn,cls)
 if not k or oreSeen[k]then return end
 oreSeen[k]=true;oreCount=oreCount+1
 log("ORE DISCOVERY (read-only): mesh="..mn.." class="..tostring(cls).." component="..name(c))
end
local function kindFor(c,world,knownActor)
 if not valid(c)or name(c):find("Default__",1,true)then return end
 local m=mesh(c);local mn=name(m)
 if config.WildOre then pcall(observeOre,c,mn,world,knownActor)end
 if not scope.possible(mn)then return end
 local actor=unwrap(call(c,"GetOwner"))
 if not valid(actor)or name(actor):find("Default__",1,true)or addr(call(actor,"GetWorld"))~=world or call(actor,"HasAuthority")~=true then return end
 local map,build=find("/Script/Pal.PalMapObject"),find("/Script/Pal.PalBuildObject")
 if not valid(map)or not valid(build)then return end
 local cls=name(actor):match("^(%S+) ")
 local id=idOf(actor)
 local k=scope.kind(mn,id,cls,call(actor,"IsA",map),call(actor,"IsA",build),config)
 if k then
  local col=call(c,"GetCollisionEnabled")
  return {childOf=c,actor=actor,mesh=m,meshName=mn,id=id,kind=k,class=cls,actorName=name(actor),componentName=name(c),wasColliding=type(col)=="number"and col>0}
 end
 if mn:find("/Resource/PalCrystal/",1,true)or mn:find("/Resource/Ore/",1,true)or mn:find("/Resource/Rock/",1,true)or id=="BB01_PaldiumMiningSite"or id=="BB01_PaldiumMiningSiteII"then
  local key=mn.."|"..tostring(id).."|"..tostring(cls)
  if not rejected[key]then
   local count=0;for _ in pairs(rejected)do count=count+1 end
   if count<12 then rejected[key]=true;log("candidate not accepted: mesh="..mn.." id="..tostring(id).." class="..tostring(cls))end
  end
 end
end
local function targetVisible(r)
 if call(r.childOf,"IsVisible")~=true or get(r.childOf,"bHiddenInGame")==true or get(r.actor,"bHidden")==true or call(r.actor,"IsHidden")==true then return false end
 if r.kind:match("^wild") or r.kind:match("^ore")then
  local e=call(r.childOf,"GetCollisionEnabled")
  if r.wasColliding and (type(e)~="number"or e==0)then return false end
 end
 return true
end
local function componentPosition(r)return xyz(call(r.childOf,"K2_GetComponentLocation"))or xyz(call(r.actor,"K2_GetActorLocation"))end
local function bounds(m)
 local b=call(m,"GetBounds");local o,e=xyz(get(b,"Origin")),xyz(get(b,"BoxExtent"))
 if o and e then return {origin=o,extent=e}end
end
local materialPath="/Game/Pal/Model/Prop/Resource/PalCrystal/material/MI_PalCrystalS.MI_PalCrystalS"
local orePath="/Game/Pal/Model/Prop/Resource/Ore/Material/MI_PalProp_Ore.MI_PalProp_Ore"
local oreTextures={oreSteel="OreSteelBase.png",oreSulfur="OreSulfurBase.png"}
local textures={}
local function texture(child,file)
 local t=textures[file];if valid(t)then return t end
 local path=folder.."../Textures/"..file
 local f=io.open(path,"rb");if not f then return end
 local h=f:read(24);local sz=f:seek("end");f:close()
 if not h or #h~=24 or h:sub(1,8)~="\137PNG\13\10\26\10"or sz>1024*1024 then return end
 local w,ht=string.unpack(">I4I4",h,17);if w~=256 or ht~=256 then return end
 local lib=find("/Script/Engine.Default__KismetRenderingLibrary");local tex=call(lib,"ImportFileAsTexture2D",child,path)
 local cls=find("/Script/Engine.Texture2D")
 if valid(tex)and valid(cls)and call(tex,"IsA",cls)==true then textures[file]=tex;return tex end
end
local function material(child,kind)
 local oreFile=oreTextures[kind]
 local path=oreFile and orePath or materialPath
 local base=find(path)
 if not valid(base)and type(LoadAsset)=="function"then base=try(LoadAsset,path)end
 if name(base)~="MaterialInstanceConstant "..path then return end
 local tex=texture(child,oreFile or "CrystalBase.png");if not valid(tex)then return end
 local lib=find("/Script/Engine.Default__KismetMaterialLibrary")
 local mid=call(lib,"CreateDynamicMaterialInstance",child,base,api.none(),0)
 if not valid(mid)or same(mid,base)then return end
 local param=FName("Base Texture")
 if not valid(call(mid,"K2_GetTextureParameterValue",param))then return end
 local _,ok=call(mid,"SetTextureParameterValue",param,tex)
 if not ok or not same(call(mid,"K2_GetTextureParameterValue",param),tex)then return end
 if oreFile then return mid end
 -- Accent glow; change only our dynamic instance and only supported values.
 local glow=texture(child,"CrystalGlow.png");local ep=FName("Emissive Texture")
 if valid(glow)and valid(call(mid,"K2_GetTextureParameterValue",ep))then
  call(mid,"SetTextureParameterValue",ep,glow)
  if same(call(mid,"K2_GetTextureParameterValue",ep),glow)then
   local s=FName("Emissive Texture Intensity");local old=call(mid,"K2_GetScalarParameterValue",s)
   if type(old)=="number"then call(mid,"SetScalarParameterValue",s,.24)end
  end
 end
 return mid
end
local active,failed,pending,pendingKeys,scan,actorQueue={},{},{},{},nil,{}
local scanAt,worldKey,resumeAt=0,nil,0
local paused=false;local classWarned=false;local created,totalWild,totalMine,totalOre=0,0,0,0
local function ownedRecord(r,world)
 return addr(r.childOf)==r.key and addr(r.actor)==r.ownerKey and same(call(r.childOf,"GetOwner"),r.actor)
   and name(mesh(r.childOf))==r.meshName and addr(call(r.actor,"GetWorld"))==world
   and name(r.actor)==r.actorName and name(r.childOf)==r.componentName and idOf(r.actor)==r.id
end
local function silentBackend(msg)
 if msg:find("ABORT",1,true)or msg:find("UNCERTAIN",1,true)or msg:find("UNTRACKED",1,true)or msg:find("WAIT:",1,true) then log(msg)end
end
local function parkOrRelease(r,release)
 if r.backend and r.backend.active then
  r.backend.visibility(false)
  if release then r.backend.restore()end
 end
end
local function cleanup()
 for _,r in pairs(active)do parkOrRelease(r,true)end
 active={};failed={};pending={};pendingKeys={};actorQueue={};scan=nil;scanAt=0;textures={}
 worldKey=nil;resumeAt=os.time()+3;paused=false;created=0;totalWild=0;totalMine=0;totalOre=0;rejected={};oreSeen={};oreCount=0
end
local function enqueue(c,world,player,knownActor)
 local r=kindFor(c,world,knownActor);if not r then return end
 local key=addr(c)
 if not key or active[key]or failed[key]or pendingKeys[key]or #pending>=240 then return end
 if not targetVisible(r)or dist(componentPosition(r),player)>config.RadiusCm then return end
 r.key=key;r.ownerKey=addr(r.actor)
 pending[#pending+1]=r;pendingKeys[key]=true
end
local function scanActor(actor,world,player)
 local cls=find("/Script/Engine.StaticMeshComponent")
 if not valid(cls)or not valid(actor)then return end
 local list=call(actor,"GetComponentsByClass",cls)
 if type(list)=="table"then for _,c in ipairs(list)do enqueue(unwrap(c),world,player,actor)end
 elseif list then call(list,"ForEach",function(_,c)enqueue(unwrap(c),world,player,actor)end)end
end
local function make(r)
 local b=bounds(r.mesh);if not b then failed[r.key]=true;return end
 local p=componentPosition(r);if not p then return end
 local seed=math.floor(p.X*7+p.Y*17+p.Z*31)
 local ok,s=pcall(geometry.make,b,r.kind,seed)
 if not ok then failed[r.key]=true;return end
 local B=backend.new(api,silentBackend);r.backend=B;active[r.key]=r
 local applied,why=B.apply(r.childOf,r.actor,{s},"full",r.kind,material,false)
 if applied then
  created=created+1
  if r.kind:match("^wild")then totalWild=totalWild+1 elseif r.kind:match("^ore")then totalOre=totalOre+1 else totalMine=totalMine+1 end
  if created<=6 or created%12==0 or (r.kind:match("^ore") and totalOre<=12)then log("visual attached "..r.kind.." "..tostring(r.id).." mesh="..r.meshName.."; session wild="..totalWild.." mines="..totalMine.." ore="..totalOre)end
 else
  failed[r.key]=true
  if B.unsafe then paused=true;log("overlay creation could not be verified; new overlays paused until world reload")
  else log("original retained for "..tostring(r.id)..": "..tostring(why))end
  if B.poll()=="idle"then active[r.key]=nil end
 end
end
local function tick()
 if os.time()<resumeAt then return end
 local w,p=localWorld();if not w or not p then return end
 if worldKey and worldKey~=w then cleanup();return end
 worldKey=w
 local n=0
 for k,r in pairs(active)do
  local phase=r.backend.poll()
  if phase=="idle"then active[k]=nil
  elseif phase=="waiting"or phase=="fault"or phase=="unsafe"then n=n+1
  elseif not ownedRecord(r,w)or dist(componentPosition(r),p)>config.ReleaseRadiusCm then
   parkOrRelease(r,true);n=n+1
  else
   -- Parent visibility/collision tracks harvested or hidden native objects.
   r.backend.visibility(targetVisible(r));n=n+1
  end
 end
 if paused then return end
 if not api.class()then
  if not classWarned then classWarned=true;log("procedural mesh component not available; original nodes unchanged")end
  return
 end
 local now=os.time()
 for i=1,math.min(8,#actorQueue)do
  local actor=table.remove(actorQueue,1);if valid(actor)then scanActor(actor,w,p)end
 end
 if not scan and now>=scanAt then
  local all=try(FindAllOf,"StaticMeshComponent")
  if type(all)=="table"then scan={list=all,index=1}end
  scanAt=now+config.ScanEverySeconds
 end
 if scan then
  local cap=math.min(#scan.list,scan.index+config.ScanBatch-1)
  for i=scan.index,cap do enqueue(scan.list[i],w,p)end
  scan.index=cap+1;if scan.index>#scan.list then scan=nil;scanAt=now+config.ScanEverySeconds end
 end
 if n>=config.MaxActive then return end
 local budget=math.min(config.MaxCreatePerTick,config.MaxActive-n)
 for _=1,math.min(budget,#pending)do
  local r=table.remove(pending,1);pendingKeys[r.key]=nil
  if not active[r.key]and not failed[r.key]and ownedRecord(r,w)and targetVisible(r)and dist(componentPosition(r),p)<=config.RadiusCm then make(r)end
 end
end
if type(RegisterLoadMapPreHook)=="function"then RegisterLoadMapPreHook(cleanup)end
-- Existing known Pal map-object callback, queued only; no native component
-- installation inside this callback. Batch discovery is the fallback.
local hook="/Script/Pal.PalMapObject:BP_OnSetConcreteModel"
if type(RegisterHook)=="function"and valid(find(hook))then
 pcall(RegisterHook,hook,function()end,function(context)
  if #actorQueue>=120 then return end
  local actor=unwrap(context);local id=valid(actor)and idOf(actor)
  local cls=valid(actor)and name(actor):match("^(%S+) ")
  if (type(cls)=="string"and cls:match("^BP_MapObject_DamagableRock%d+_C$"))or id=="BB01_PaldiumMiningSite"or id=="BB01_PaldiumMiningSiteII"then actorQueue[#actorQueue+1]=actor end
 end)
end
if type(LoopInGameThreadWithDelay)=="function"then
 LoopInGameThreadWithDelay(500,function()local ok,err=pcall(tick);if not ok then paused=true;log("runtime paused: "..tostring(err))end end)
 log("ready v0.7.25 wild iron and sulfur overlays; coal and quartz use original appearance; Paldium unchanged")
else log("disabled: safe game-thread scheduling unavailable")end
