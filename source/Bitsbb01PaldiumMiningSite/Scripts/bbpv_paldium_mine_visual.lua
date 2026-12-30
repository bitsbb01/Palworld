-- Instance-only visual preview: never edit a shared mesh asset, a native ore
-- site, a blueprint default object, the platform, or the resource data.
local M={}
local function safe(f,...) local ok,v=pcall(f,...);if ok then return v end;return nil end
local function get(o,k)return safe(function()return o[k]end)end
local function call(o,k,...)local a=table.pack(...);return safe(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function unwrap(o)return call(o,"get") or o end
local function valid(o)return call(o,"IsValid")==true end
local function fullname(o)return valid(o) and call(o,"GetFullName")or nil end
local function finite(v)return type(v)=="number"and v==v and math.abs(v)<100000 end
local function same(a,b)local x,y=fullname(a),fullname(b);return x~=nil and x==y end
local allowed={
 BB01_PaldiumMiningSite="BP_BuildObject_CopperPit_C",
 BB01_PaldiumMiningSiteII="BP_BuildObject_CopperPit_2_C"
}
-- Only a mesh whose own game resource package and basename identify a Paldium
-- deposit is eligible for auto-discovery. No arbitrary crystal/ore substitution.
local names={sm_paldium=true,sm_paldiumrock=true,sm_paldium_rock=true,sm_paldiumdeposit=true,sm_paldium_deposit=true,
 sm_palcrystal=true,sm_palcrystalrock=true,sm_palcrystal_rock=true,sm_pal_crystal=true,sm_pal_crystal_rock=true}
function M.isCandidate(mesh)
 local full=fullname(mesh)
 if type(full)~="string"or not full:match("^StaticMesh /Game/Pal/")then return false end
 local lower=full:lower()
 if not lower:find("/resource/",1,true)then return false end
 local name=lower:match("%.([^%.]+)$")
 return names[name]==true
end
local function dimensions(mesh)
 local b=call(mesh,"GetBounds");local ext=get(b,"BoxExtent");local origin=get(b,"Origin")
 local d={}
 for _,k in ipairs({"X","Y","Z"})do
  local e,o=get(ext,k),get(origin,k)
  if not finite(e)or e<5 or not finite(o)then return end
  d[k]=e;d["o"..k]=o
 end
 return d
end
-- Conservative fit check. Keep the slot transform unchanged and never let
-- a replacement rock become substantially larger or offset into the floor.
function M.fits(old,new)
 local a,b=dimensions(old),dimensions(new)
 if not a or not b then return false end
 for _,k in ipairs({"X","Y","Z"})do
  if b[k]>a[k]*1.20 or b[k]<a[k]*.35 or math.abs(b["o"..k]-a["o"..k])>a[k]*.45 then return false end
 end
 return true
end
local slots={"SM_StonePit_SM_StonePit_RockA","SM_StonePit_2_SM_StonePit_2_RockA","SM_StonePit2_SM_StonePit2_RockA","SM_StonePit_2_RockA","SM_StonePit2_RockA"}
local function components(actor)
 local c=safe(StaticFindObject,"/Script/Engine.StaticMeshComponent")
 local a=valid(c) and call(actor,"GetComponentsByClass",c)
 local list={}
 if type(a)=="table" then for _,o in pairs(a)do list[#list+1]=unwrap(o)end
 elseif a then safe(function()a:ForEach(function(_,o)list[#list+1]=unwrap(o)end)end)end
 return list
end
local function findSlot(actor,log)
 local options={}
 for _,slot in ipairs(slots)do
  local c=unwrap(get(actor,slot))
  if valid(c) and same(call(c,"GetOwner"),actor)then options[fullname(c)]=c end
 end
 -- Strict name match only: avoid touching floor, scaffold, walls, supports,
 -- collision-only components, or any other part of the original facility.
 for _,c in ipairs(components(actor))do
  local n=call(c,"GetName")
  if type(n)=="string"and n:lower():match("^sm_.*rocka$")and same(call(c,"GetOwner"),actor)then
   options[fullname(c)]=c
  end
 end
 local count,selected=0,nil
 for _,v in pairs(options)do count=count+1;selected=v end
 if count==1 then return selected end
 return nil
end
local function meshFor(c)return unwrap(call(c,"GetStaticMesh")or get(c,"StaticMesh"))end
local function safeMaterial(mesh,index)return unwrap(call(mesh,"GetMaterial",index))end
local function replace(actor,comp,new)
 if not (valid(comp) and same(call(comp,"GetOwner"),actor) and valid(new))then return false,"unverified component"end
 local old=meshFor(comp)
 if same(old,new)then return true,"already matched"end
 if not valid(old)or not M.fits(old,new)then return false,"mesh bounds incompatible/unavailable"end
 -- Avoid retaining wrong UV/texture overrides or touching multi-material
 -- rock slots; use the single actual native Paldium material only.
 local oldmat=unwrap(call(comp,"GetMaterial",0));local newmat=safeMaterial(new,0)
 if call(comp,"GetNumMaterials")~=1 or not valid(oldmat)or not valid(newmat)or valid(safeMaterial(new,1))then return false,"material slots unverified"end
 local function rollback()
  call(comp,"SetStaticMesh",old);call(comp,"SetMaterial",0,oldmat)
 end
 local set=call(comp,"SetStaticMesh",new)
 if set~=true or not same(meshFor(comp),new)then
  if same(meshFor(comp),new)then rollback()end
  return false,"native mesh set failed"
 end
 call(comp,"SetMaterial",0,newmat)
 if not same(unwrap(call(comp,"GetMaterial",0)),newmat)then rollback();return false,"material readback failed"end
 return true,"crystal deposit applied"
end
function M.new(config,log)
 local self={};local cached,checkedAt,seen
 function self.reset()cached=nil;checkedAt=nil;seen={}end
 self.reset()
 local function find()
  if valid(cached)then return cached end
  local now=os.time();if checkedAt and now-checkedAt<3 then return end
  checkedAt=now
  local path=config.PaldiumDepositMesh
  if type(path)=="string"and path:match("^/Game/Pal/")then
   local mesh=unwrap(safe(StaticFindObject,path))
   if not valid(mesh)and type(LoadAsset)=="function"then mesh=unwrap(safe(LoadAsset,path))end
   local n=fullname(mesh);if type(n)=="string"and n=="StaticMesh "..path then cached=mesh;return mesh end
   return
  end
  local all=safe(FindAllOf,"StaticMesh")
  local matches={}
  for _,o in ipairs(type(all)=="table"and all or {})do
   if M.isCandidate(o)then matches[fullname(o)]=o end
  end
  local count,selected=0,nil
  for _,v in pairs(matches)do count=count+1;selected=v end
  if count==1 then cached=selected;return selected end
  return nil
 end
 function self.apply(actor,site)
  if type(site)~="table"or site.PaldiumVisual~=true or not valid(actor)or allowed[site.BuildingId]~=site.SourceBuildClass then return false end
  if call(call(actor,"GetClass"),"GetName")~=site.SourceBuildClass then
   local cls=call(call(actor,"GetClass"),"GetFName")
   if call(cls,"ToString")~=site.SourceBuildClass then return false end
  end
  -- Verify the concrete model or actor's exact custom build ID again.
  local model=unwrap(call(actor,"GetModel"))
  local id=call(unwrap(call(model,"TryGetMapObjectId")),"ToString")or call(unwrap(get(actor,"BuildObjectId")),"ToString")
  if id~=site.BuildingId then return false end
  local key=fullname(actor);if not key then return false end
  if seen[key]=="done"then return true end
  local comp=findSlot(actor,log)
  local mesh=comp and find()
  if not comp or not mesh then
   if not seen[key]then
    seen[key]="logged";log("PALDIUM visual kept native; "..site.BuildingId.."; "..(not comp and "rock slot not uniquely identified"or "native Paldium deposit mesh not uniquely available"))
    for i,o in ipairs(components(actor))do
     if i>20 then break end
     log("PALDIUM component "..tostring(call(o,"GetName")).." mesh="..tostring(fullname(meshFor(o))))
    end
   end
   return false
  end
  local ok,why=replace(actor,comp,mesh)
  if ok then seen[key]="done";log("PALDIUM visual "..site.BuildingId..": "..why.."; "..tostring(fullname(mesh)))
  elseif not seen[key]then seen[key]="logged";log("PALDIUM visual kept native; "..site.BuildingId..": "..why)end
  return ok
 end
 return self
end
return M
