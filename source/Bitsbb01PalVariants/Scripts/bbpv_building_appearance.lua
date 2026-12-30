-- Original standalone building appearance experiment. No changes to construction,
-- collision, replication, durability, recipes, actors or save data.
local M={}
local function try(f,...) local ok,r=pcall(f,...);if ok then return r,true end;return nil,false,tostring(r) end
local function get(o,k)return try(function()return o[k]end)end
local function call(o,k,...)local a=table.pack(...);return try(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function valid(o)return o~=nil and call(o,"IsValid")==true end
local function addr(o)return valid(o) and call(o,"GetAddress") or nil end
local function same(a,b)local x,y=addr(a),addr(b);return x~=nil and y~=nil and x==y end
local function name(o)local n=valid(o) and call(o,"GetFullName");return type(n)=="string" and n or "" end
local function find(path)return try(StaticFindObject,path)end
local api={get=get,call=call,valid=valid,addr=addr,same=same,name=name,find=find,none=function()return FName("None")end,
 class=function()local c=find("/Script/ProceduralMeshComponent.ProceduralMeshComponent");if valid(c) then return c end end}
local function player()
 local h=try(require,"UEHelpers");local pc=h and try(h.GetPlayerController)
 if not valid(pc) or call(pc,"HasAuthority")~=true then return end
 if call(pc,"IsLocalController")~=true and call(pc,"IsLocalPlayerController")~=true then return end
 local p=call(pc,"K2_GetPawn");if not valid(p) then return end
 local n=call(pc,"GetNetMode")
 if n~=nil and n~=0 and n~="Standalone" and n~="NM_Standalone" then return end
 if n==nil then
  local sys=find("/Script/Engine.Default__KismetSystemLibrary")
  if call(sys,"IsStandalone",p)~=true then
   local util=find("/Script/Pal.Default__PalUtility");local r=call(util,"GetNetMode",p)
   if r~=0 and r~="Standalone" and r~="NM_Standalone" and call(r,"ToString")~="Standalone" then return end
  end
 end
 return p
end
local function distance(a,b,A)
 local s=0
 for _,k in ipairs({"X","Y","Z"})do
  local x,y=A.get(a,k),A.get(b,k)
  if type(x)~="number" or type(y)~="number" or x~=x or y~=y then return math.huge end
  s=s+(x-y)^2
 end
 return math.sqrt(s)
end
local function meshOf(c,A)
 local m=A.call(c,"GetStaticMesh")
 if not A.valid(m) then m=A.get(c,"StaticMesh") end
 return m
end
local function visible(c,A)local v=A.call(c,"IsVisible");if v==nil then v=A.get(c,"bVisible")end;return v==true end
local function accepts(mode,kind) return mode=="All" or mode==kind or mode=="Both" and (kind=="Stone" or kind=="Metal")end
local modes={Original=true,Stone=true,Metal=true,Both=true,Wood=true,All=true}
local function readMode(path)
 local f=io.open(path,"rb");if not f then return nil end
 local s=f:read(32);f:close()
 local mode=s and s:match("^%s*(%a+)%s*$")
 return modes[mode] and mode or nil
end
local function writeMode(path,mode)
 if not modes[mode] then return false end
 local f=io.open(path,"wb");if not f then return false end
 local ok=f:write(mode.."\n");local closed=f:close()
 return ok~=nil and closed==true
end
local function rank(row,mode)
 -- Improve the initial visible change for timber: among nearby objects,
 -- prioritize wood walls/glazing over floors, while retaining distance order.
 if (mode=="Wood"or mode=="All")and row.spec.kind=="Wood" then
  if row.spec.name:find("Wall",1,true)or row.spec.name:find("Door",1,true)then return row.distance-600 end
 end
 return row.distance
end
function M.candidate(c,p,manifest,mode,A,timber,kit,diagnostic)
 if not A.valid(c) or not A.valid(p) then return end
 local cn=A.name(c)
 -- Restrict to known non-instanced placed building components; never target
 -- construction previews, terrain, map decoration, or arbitrary meshes.
 if not cn:match("^StaticMeshComponent ") or not cn:find("PersistentLevel.",1,true) or cn:find("Default__",1,true) or not cn:find("BP_BuildObject_",1,true) then return end
 local owner=A.call(c,"GetOwner")
 if not A.valid(owner) or not A.name(owner):match("^BP_BuildObject_[%w_]+_C ") or A.name(owner):find("Default__",1,true) or A.call(owner,"HasAuthority")~=true then return end
 local pn=A.name(p);local on=A.name(owner)
 -- Persistent-level names must match, if both expose their native paths.
 local a,b=pn:match(" ([^:]+):PersistentLevel%."),on:match(" ([^:]+):PersistentLevel%.")
 local pw,ow=A.call(p,"GetWorld"),A.call(owner,"GetWorld")
 if A.valid(pw) and A.valid(ow) then if not A.same(pw,ow) then return end
 elseif not a or not b or a~=b then return end
 if not visible(c,A) then return end
 local pos=A.call(c,"K2_GetComponentLocation") or A.call(owner,"K2_GetActorLocation")
 local d=distance(pos,A.call(p,"K2_GetActorLocation"),A)
 if d>2500 then return end
 local m=meshOf(c,A)
 local spec=A.valid(m) and manifest.meshes[A.name(m)]
 local fit
 if not spec and timber and (mode=="Wood"or mode=="All") then
  spec,fit=timber.match(m,owner,kit,A)
  if not spec and diagnostic and A.name(m):find("/Architecture_Wood",1,true) then diagnostic(A.name(m),fit or "wood identity not verified")end
 end
 if not spec or not accepts(mode,spec.kind) then return end
 local k=A.addr(c);if not k then return end
 return {owner=owner,component=c,mesh=m,spec=spec,key=k,distance=d,fit=fit}
end
function M.new(folder,log,deps)
 local A=deps and deps.api or api
 local P=deps and deps.player or player
 local scan=deps and deps.scan or function()return try(FindAllOf,"StaticMeshComponent")end
 local D=deps and deps.data or dofile(folder.."bbpv_building_geometry_data.lua")
 local manifest=deps and deps.manifest or dofile(folder.."bbpv_building_manifest.lua")
 local backend=deps and deps.backend or dofile(folder.."bbpv_terminal_geometry_backend.lua")
 local timber,kit
 if deps then timber=deps.timber;kit=deps.kit
 else
  local ok,t,k=pcall(function()return dofile(folder.."bbpv_timber_fit.lua"),dofile(folder.."bbpv_timber_manifest.lua")end)
  if ok then timber=t;kit=k else log("BUILDING timber module unavailable; previous modes unchanged")end
 end
 if kit then for k,v in pairs(kit.materials)do if not manifest.materials[k] then manifest.materials[k]=v end end end
 local now=deps and deps.now or os.time
 local self={};local wanted="Original";local active={};local cooldown={};local meshCache={};local textureCache={}
 local prefPath=deps and deps.preferencePath or folder.."bbpv-building-mode.txt"
 local preferred=readMode(prefPath)or (kit and "All" or "Both")
 if not kit and (preferred=="Wood"or preferred=="All")then preferred="Both" end
 local autoPending=preferred~="Original";local readySince=nil;local blocked=false;local lastWorld,retiredWorld=nil,nil
 local settle=8
 local function save(mode)
  if writeMode(prefPath,mode)then return true end
  log("BUILDING preference write failed; current choice not saved")
  return false
 end
 log("BUILDING startup preference="..preferred.."; applies only after standalone world is ready")
 local diagnosed={};local diagCount=0
 local function diagnostic(mesh,reason)if not diagnosed[mesh] and diagCount<20 then diagnosed[mesh]=true;diagCount=diagCount+1;log("BUILDING timber kept native: "..mesh.." ("..tostring(reason)..")")end end
 local cursor=1;local snapshot=nil;local best={};local queue={};local scanAt=0;local message=autoPending and "Saved style; waiting for standalone world" or "Original buildings";local failures=0
 local function nactive()local n=0;for _,b in pairs(active)do if b.backend.poll()=="live" then n=n+1 end end;return n end
 local function count()local n=0;for _ in pairs(active)do n=n+1 end;return n end
 local function resetScan()cursor=1;snapshot=nil;best={};queue={};scanAt=0 end
 local function releaseAll()for _,b in pairs(active)do local s=b.backend.poll();if s=="live" then b.backend.restore() elseif s=="fault" then b.backend.recover() end end end
 local function native(path)
  if type(path)~="string" or not path:match("^/Game/") and not path:match("^/Engine/") then return end
  local o=A.find(path)
  if not A.valid(o) then o=try(LoadAsset,path) end
  if A.valid(o) then return o end
 end
 local function fetch(child,s)
  if not s then return end
  if s.native then return native(s.native) end
  if type(s.file)~="string" or not s.file:match("^[%w_]+%.png$") then return end
  local old=textureCache[s.file];if A.valid(old) then return old end
  local path=folder.."../Buildings/Textures/"..s.file
  local f=io.open(path,"rb");if not f then return end
  local h=f:read(24);local size=f:seek("end");f:close()
  if not h or #h~=24 or h:sub(1,8)~="\137PNG\13\10\26\10" or h:sub(13,16)~="IHDR" or not size or size>8*1024*1024 then return end
  local w,ht=string.unpack(">I4I4",h,17);if w<1 or ht<1 or w>1024 or ht>1024 then return end
  local lib=A.find("/Script/Engine.Default__KismetRenderingLibrary")
  local tex=A.call(lib,"ImportFileAsTexture2D",child,path);local cls=A.find("/Script/Engine.Texture2D")
  if A.valid(tex) and A.valid(cls) and A.call(tex,"IsA",cls)==true then textureCache[s.file]=tex;return tex end
 end
 local function setTex(mid,k,v,required)
  local p=FName(k);local old=A.call(mid,"K2_GetTextureParameterValue",p)
  if not A.valid(v) or not A.valid(old) then return not required end
  if A.same(v,old) then return true end
  local _,ok=A.call(mid,"SetTextureParameterValue",p,v)
  if ok and A.same(A.call(mid,"K2_GetTextureParameterValue",p),v) then return true end
  A.call(mid,"SetTextureParameterValue",p,old);return not required
 end
 local function applyMaterial(child,spec)
  if not spec then return end
  if spec.glass then return native(spec.path) end -- stock glass, untouched
  local tex=fetch(child,spec.base);if not A.valid(tex) then log("BUILDING base texture unavailable: "..tostring(spec.path));return end
  local lib=A.find("/Script/Engine.Default__KismetMaterialLibrary")
  local donor=native(spec.path)
  if not A.valid(donor) then donor=native("/Game/Pal/Material/Prop/MI_PalPropBase.MI_PalPropBase") end
  if not A.valid(donor) then return end
  local mid=A.call(lib,"CreateDynamicMaterialInstance",child,donor,A.none(),0)
  if not A.valid(mid) or A.same(mid,donor) or not setTex(mid,"Base Texture",tex,true) then return end
  -- Normal and packed masks intentionally resolve only native textures in this
  -- initial preview. Runtime PNG import has not proven linear compression.
  setTex(mid,"Normal Map",fetch(child,spec.normal),false)
  setTex(mid,"MetallicRoughnessOcclusionSpecularTexture",fetch(child,spec.mask),false)
  for k,v in pairs(spec.scalars or {})do
   local p=FName(k);local old=A.call(mid,"K2_GetScalarParameterValue",p)
   if type(old)=="number" and math.abs(old-v)>.001 then
    local _,ok=A.call(mid,"SetScalarParameterValue",p,v);local n=A.call(mid,"K2_GetScalarParameterValue",p)
    if not ok or type(n)~="number" or math.abs(n-v)>.002 then A.call(mid,"SetScalarParameterValue",p,old);log("BUILDING scalar not verified: "..k)end
   end
  end
  for k,v in pairs(spec.colors or {})do
   local p=FName(k);local old=A.call(mid,"K2_GetVectorParameterValue",p)
   local function near(a,b)for _,c in ipairs({"R","G","B","A"})do local x,y=A.get(a,c),A.get(b,c);if type(x)~="number" or type(y)~="number" or math.abs(x-y)>.002 then return false end end;return true end
   if type(A.get(old,"R"))=="number" and not near(old,v) then
    local before={R=A.get(old,"R"),G=A.get(old,"G"),B=A.get(old,"B"),A=A.get(old,"A")}
    local _,ok=A.call(mid,"SetVectorParameterValue",p,v)
    if not ok or not near(A.call(mid,"K2_GetVectorParameterValue",p),v) then A.call(mid,"SetVectorParameterValue",p,before);log("BUILDING vector not verified: "..k)end
   end
  end
  return mid
 end
 local createMaterial=(deps and deps.material) or applyMaterial
 local function apply(r)
  local s=r.spec;local sections=meshCache[s.file]
  if not sections then
   local ok,res=pcall(function()return D.sections(D.read(folder.."../Buildings/Geometry/"..s.file))end)
   if not ok then log("BUILDING payload rejected "..s.name..": "..tostring(res));return false end
   sections=res;meshCache[s.file]=sections
  end
  if r.fit then
   local ok,res=pcall(timber.fit,sections,r.fit);if not ok then log("BUILDING timber fit rejected "..s.name);return false end;sections=res
  end
  -- Sections carry native source material slot, not section index.
  for _,section in ipairs(sections)do if not s.slots[section.slot+1] or not manifest.materials[s.slots[section.slot+1]] then return false end end
  local b=backend.new(A,log);active[r.key]={backend=b,target=r}
  log("BUILDING target "..s.name.." "..A.name(r.component).." triangles="..s.triangles.." sections="..#sections)
  local ok,msg=b.apply(r.component,r.owner,sections,"full","Designer",function(child,_,surface)
   local slot=tonumber(surface);local key=slot and s.slots[slot+1]
   return key and createMaterial(child,manifest.materials[key])
  end,true)
  if not ok then log("BUILDING failed: "..s.name.." "..tostring(msg)) end
  return ok
 end
 local function process(p)
  if not snapshot and now()>=scanAt then
   local list=scan()
   if type(list)~="table" then scanAt=now()+8;message="No building component scan available";return end
   snapshot=list;cursor=1;best={}
  end
  if snapshot then
   -- An incremental scan limits UE object reads per tick in dense worlds.
   for i=cursor,math.min(#snapshot,cursor+299)do
    local r=M.candidate(snapshot[i],p,manifest,wanted,A,timber,kit,diagnostic)
    if r and not active[r.key] and (cooldown[r.key] or 0)<=now() then best[#best+1]=r end
   end
   cursor=cursor+300
   if cursor>#snapshot then
    table.sort(best,function(a,b)return rank(a,wanted)<rank(b,wanted)end)
    queue=best;snapshot=nil;best={};scanAt=now()+8
    log("BUILDING nearby candidates="..#queue.." mode="..wanted)
   end
  end
 end
 function self.status()
  local n=nactive()
  local breakdown={Wood=0,Stone=0,Metal=0}
  for _,row in pairs(active)do
   if row.backend.poll()=="live" then local k=row.target.spec.kind;breakdown[k]=(breakdown[k]or 0)+1 end
  end
  return {mode=preferred,appliedMode=wanted,waiting=autoPending,blocked=blocked,live=n,pending=count()-n,message=message,failed=failures,wood=breakdown.Wood,stone=breakdown.Stone,metal=breakdown.Metal}
 end
 local function begin(mode)
  wanted=mode;autoPending=false;readySince=nil
  failures=0;cooldown={};diagnosed={};diagCount=0;resetScan()
  if mode=="Original" then
   releaseAll();if count()==0 then textureCache={} end
   message="Original appearance / restoring"
  else
   message="Scanning nearby building pieces"
   log("BUILDING applying saved/style selection="..mode)
  end
 end
 local function stopUnsafe(reason)
  local first=not blocked
  blocked=true;preferred="Original";autoPending=false;readySince=nil
  wanted="Original";resetScan();releaseAll()
  if first then save("Original");message=reason end
 end
 function self.select(mode)
  if not modes[mode] then return false,"Unknown appearance" end
  if (mode=="Wood"or mode=="All")and not kit then return false,"Timber module unavailable"end
  if mode~="Original" and not P() then return false,"Enter standalone world first" end
  if mode~="Original"and blocked then return false,"Appearance safety stop; restart after checking log" end
  if not save(mode)then return false,"Could not save building appearance preference"end
  preferred=mode
  if mode==wanted and not autoPending then return true,message end
  begin(mode)
  return true,message
 end
 local function tick()
  if wanted=="Original" and count()==0 and not autoPending then return end
  local p=(wanted~="Original" or autoPending) and P() or nil
  if p then
   local w=A.call(p,"GetWorld")
   local key=A.valid(w) and A.addr(w) or nil
   if key~=lastWorld then
    if lastWorld and wanted~="Original" then
     wanted="Original";resetScan();autoPending=preferred~="Original" and not blocked
    end
    readySince=nil;lastWorld=key
   end
   if retiredWorld and key~=retiredWorld then retiredWorld=nil end
  else
   retiredWorld=nil;lastWorld=nil
   if wanted~="Original" then
    wanted="Original";resetScan()
    autoPending=preferred~="Original"and not blocked
   end
   readySince=nil
  end
  local unsafe=false
  for k,row in pairs(active)do
   local b,r=row.backend,row.target;local state=b.poll()
   if state=="idle" then active[k]=nil
   elseif state=="unsafe" then unsafe=true
   elseif state=="live" then
    local use=wanted~="Original" and accepts(wanted,r.spec.kind) and p and A.valid(r.owner) and A.valid(r.component) and A.same(meshOf(r.component,A),r.mesh) and visible(r.component,A)
    if use then
     local d=distance(A.call(r.component,"K2_GetComponentLocation") or A.call(r.owner,"K2_GetActorLocation"),A.call(p,"K2_GetActorLocation"),A)
     use=d<=3500
    end
    if not use then b.restore()
    elseif r.spec.kind=="Wood"and not row.checked then
     -- Once, on the next scheduled tick: use the same verified read-only
     -- API as the attachment backend. Record post-attachment state for
     -- testing; do not change the original's visibility/collision.
     row.checked=true
     if b.active and b.active.child then
      log("BUILDING timber retained "..r.spec.name..
       " childVisible="..tostring(A.call(b.active.child,"IsVisible"))..
       " sections="..tostring(A.call(b.active.child,"GetNumSections"))..
       " originalMainPass="..tostring(A.get(r.component,"bRenderInMainPass")))
     end
    end
   elseif state=="fault" then b.recover()end
  end
  if unsafe then stopUnsafe("Uncertain component creation; style disabled");return end
  if wanted=="Original" then
   if count()==0 then
    textureCache={}
    if autoPending then
     if not p or not lastWorld or retiredWorld==lastWorld then message="Saved style; waiting for standalone world";return end
     local t=now();readySince=readySince or t
     if t-readySince<settle then message="Saved style; waiting for world to settle";return end
     begin(preferred) -- never before the local world and old cleanup are verified
    else
     if not blocked then message="Original buildings restored" end
     return
    end
   else return end
  end
  process(p)
  if count()<16 then
   for i=1,math.min(#queue,32)do
    local old=table.remove(queue,1);local r=M.candidate(old.component,p,manifest,wanted,A,timber,kit,diagnostic)
    if r and A.same(old.mesh,r.mesh) and not active[r.key] and (cooldown[r.key] or 0)<=now() then
     if not apply(r) then
      cooldown[r.key]=now()+60;failures=failures+1
      if failures>=3 then stopUnsafe("Three replacement failures; original restored");log("BUILDING disabled after three failed attempts");return end
     end
     break -- one expensive native component creation per tick
    end
   end
  end
  message=tostring(nactive()).." / 16 nearby visual replacements"
 end
 function self.tick()
  local ok,err=pcall(tick)
  if not ok then
   log("BUILDING tick failed; reverting: "..tostring(err))
   pcall(stopUnsafe,"Appearance stopped after error")
  end
 end
 function self.cleanup()
  wanted="Original";resetScan();releaseAll()
  -- A map transition restores old components but not the saved preference.
  autoPending=preferred~="Original" and not blocked;readySince=nil;retiredWorld=lastWorld
  message=autoPending and "Saved style; waiting for next world" or "Restoring original building renders"
 end
 return self
end
return M
