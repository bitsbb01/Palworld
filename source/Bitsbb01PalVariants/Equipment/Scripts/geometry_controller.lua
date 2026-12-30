-- v1.6.1 independent rigid cosmetic overlay controller; no game mesh replacement.
local data=require("geometry_data")
local backend=require("geometry_backend")
local M={}
M.order={"nailbat","vikingaxe","dwarvenpick"}
M.allOrder={"nailbat","vikingaxe","dwarvenpick","mantabow"}
M.themes={designer="Designer",ghost="Ghost",inferno="Inferno",cyberpunk="Cyberpunk",survivor="Survivor",royal="Royal",frozen="Frozen",dragon="Dragon",stealth="Stealth",toxic="Toxic",celestial="Celestial"}
local variants=require("equipment_model_variants")
local Bow=require("equipment_bow_detection")
local rows={
 nailbat={owner="BP_Bat2_C",owners={BP_Bat2_C=true,BP_Bat_C=true,BP_BackWeapon_Bat_C=true,BP_BackWeapon_Bat2_C=true},plainMesh="SkeletalMesh /Game/Pal/Model/Weapon/ClubWood/SK_ClubWood.SK_ClubWood_SM_ClubWood",mesh="SkeletalMesh /Game/Pal/Model/Weapon/Melee/SM_Weapon_Melee_002/SK_Weapon_Melee_002.SK_Weapon_Melee_002",file="NailBat.bbg"},
 vikingaxe={owner="BP_AxeTier0_C",owners={BP_AxeTier0_C=true,BP_AxeTier1_C=true,BP_BackWeapon_Axe_C=true},mesh="SkeletalMesh /Game/Pal/Model/Weapon/HarvestTool/SK_Weapon_HarvestTool_002/SK_HarvestTool_002.SK_HarvestTool_002",file="VikingAxe.bbg",replace=true},
 dwarvenpick={owner="BP_PickaxeTier0_C",owners={BP_PickaxeTier0_C=true,BP_PickaxeTier1_C=true,BP_BackWeapon_PickAxe_C=true},mesh="SkeletalMesh /Game/Pal/Model/Weapon/HarvestTool/SK_WeaponHarvestTool_001/SK_HarvestTool_001.SK_HarvestTool_001",file="DwarvenPick.bbg",replace=true},
 mantabow={owner="BP_BackWeapon_Bow_C",mesh="SkeletalMesh /Game/Pal/Model/Weapon/Bow/SK_Weapon_Bow_003/SK_Weapon_Bow_003.SK_Weapon_Bow_003",file="MantaBow.bbg",replace=true}
}
function M.new(api,dir,log,settings,only,role)
 local ids=only and {only} or M.order
 local self={status="Original geometry",pending=false,activeId=nil,failures={}}
 local backends={}
 for _,id in ipairs(ids) do backends[id]=backend.new(api,log) end
 local function standalone(p)
  local v=api.call(p,"GetNetMode")
  if v==nil and api.netmode then v=api.netmode() end
  if v~=nil then return v==0 or v=="Standalone" or v=="NM_Standalone" end
  local lib=api.find("/Script/Engine.Default__KismetSystemLibrary")
  return api.valid(lib) and api.call(lib,"IsStandalone",p)==true
 end
 local function eligible(c,p,id)
  local r=rows[id]
  if not r or not api.valid(c) or api.call(c,"IsVisible")~=true or api.get(c,"bHiddenInGame")==true then return nil end
  local o=api.call(c,"GetOwner");if not api.valid(o) or api.get(o,"bHidden")==true then return nil end
  local cls=api.name(o):match("^(%S+) ")
  if not (r.owners and r.owners[cls] or cls==r.owner) then return nil end
  local back=cls:match("^BP_BackWeapon_")~=nil
  if role and ((role=="back")~=back) then return nil end
  local mesh=api.mesh(c)
  if api.name(mesh)~=((cls=="BP_Bat_C" or cls=="BP_BackWeapon_Bat_C") and r.plainMesh or r.mesh) or not api.linked(c,p) then return nil end
  return o
 end
 local atlasCache,atlasLRU={},{}
 -- Do not retain an unbounded Lua cache of large transient imports.
 local function touch(path)
  for i=#atlasLRU,1,-1 do if atlasLRU[i]==path then table.remove(atlasLRU,i) end end
  atlasLRU[#atlasLRU+1]=path
  if #atlasLRU>6 then atlasCache[table.remove(atlasLRU,1)]=nil end
 end
 local function atlas(child,id,theme)
  local variant=variants.resolve(id,theme,rows[id].file)
  local path=dir.."../GeometryTextures/"..variant.atlasFamily.."/Base_"..assert(M.themes[theme])..".png"
  if api.valid(atlasCache[path]) then touch(path);return atlasCache[path] end
  local f=io.open(path,"rb");if not f then return nil end
  local h=f:read(24);local len=f:seek("end");f:close()
  if not h or #h~=24 or h:sub(1,8)~="\137PNG\13\10\26\10" or h:sub(13,16)~="IHDR" or len>32*1024*1024 then return nil end
  local w,v=string.unpack(">I4I4",h,17);if w~=v or (w~=1024 and w~=2048) then return nil end
  local render=api.find("/Script/Engine.Default__KismetRenderingLibrary")
  if not api.valid(render) then return nil end
  local tex=api.call(render,"ImportFileAsTexture2D",child,path)
  local cls=api.find("/Script/Engine.Texture2D")
  if not api.valid(tex) or not api.valid(cls) or api.call(tex,"IsA",cls)~=true then return nil end
  atlasCache[path]=tex;touch(path);return tex
 end
 local function material(child,id,theme,surface)
  local tex=atlas(child,id,theme)
  local mats=api.find("/Script/Engine.Default__KismetMaterialLibrary")
  if not api.valid(tex) or not api.valid(mats) then return nil end
  local skin="/Game/Pal/Material/Character/Common/MI_PalLit_HumanSkin.MI_PalLit_HumanSkin"
  local gold="/Game/Pal/Model/Weapon/PalSphere/PalSphere_001/Material/MI_PalSphere_Gold.MI_PalSphere_Gold"
  local donors={gold,skin}
  for _,path in ipairs(donors) do
   local donor=api.find(path)
   if not api.valid(donor) and api.load then donor=api.load(path) end
   if api.valid(donor) then
    local mid=api.call(mats,"CreateDynamicMaterialInstance",child,donor,api.none(),0)
    if api.valid(mid) and not api.same(mid,donor) then
     local param=FName("Base Texture")
     if api.valid(api.call(mid,"K2_GetTextureParameterValue",param)) then
      local _,ok=api.call(mid,"SetTextureParameterValue",param,tex)
      if ok and api.same(api.call(mid,"K2_GetTextureParameterValue",param),tex) then
       -- Same tested parameter names as the original skin mod; optional only.
       local finish=surface=="metal" and {Metallic=.68,Roughness=.40,Specular=.48}
         or surface=="enamel" and {Metallic=.18,Roughness=.46,Specular=.42}
         or surface=="organic" and {Metallic=0,Roughness=.78,Specular=.22}
         or {Metallic=.12,Roughness=.58,Specular=.4}
       for k,v in pairs(finish) do
        local f=FName(k);local initial=api.call(mid,"K2_GetScalarParameterValue",f)
        if type(initial)=="number" then
         local _,w=api.call(mid,"SetScalarParameterValue",f,v)
         local got=api.call(mid,"K2_GetScalarParameterValue",f)
         if not w or type(got)~="number" or math.abs(got-v)>.002 then api.call(mid,"SetScalarParameterValue",f,initial)
         else log("Geometry finish readback "..surface.." "..k.."="..v) end
        end
       end
       log("Geometry atlas verified: "..id.."/"..theme.." "..surface.." donor="..path);return mid
      end
     end
    end
   end
  end
  return nil
 end
 local function appearance()
  return settings.preview and "preview" or "full",settings.theme=="original" and "designer" or settings.theme
 end
 local function retint(child,mid,id,theme)
  local tex=atlas(child,id,theme);if not api.valid(tex) then return false end
  local param=FName("Base Texture")
  local old=api.call(mid,"K2_GetTextureParameterValue",param)
  if not api.valid(old) then return false end
  local _,ok=api.call(mid,"SetTextureParameterValue",param,tex)
  if ok and api.same(api.call(mid,"K2_GetTextureParameterValue",param),tex) then
   log("Geometry atlas updated: "..id.."/"..theme);return true
  end
  api.call(mid,"SetTextureParameterValue",param,old)
  if not api.same(api.call(mid,"K2_GetTextureParameterValue",param),old) then log("Atlas rollback unverified") end
  return false
 end
 function self.restore()
  self.pending=false;self.activeId=nil
  local all=true
  for _,id in ipairs(ids) do if not backends[id].restore() then all=false end end
  self.status=all and "Original geometry" or "Waiting for overlay cleanup"
  return all
 end
 function self.request()
  self.pending=true;self.status="Selection queued"
 end
 function self.recover()
  for _,id in ipairs(ids) do backends[id].recover() end
  self.failures={};self.pending=true;self.status="Recovery requested"
 end
 function self.indicator(id)
  local B=backends[id]
  if B.active then
   if B.active.phase~="live" then return "REMOVING" end
   if not B.active.parked then return "ACTIVE" end
  end
  if self.failures[id] then return "FAILED" end
  return settings[id] and "READY" or "OFF"
 end
 function self.tick(p)
  local mode,theme=appearance()
  local localWorld=p and standalone(p)
  local c,o,id,ambiguous,bowStatus,bowRole
  local anyEnabled=false;for _,key in ipairs(ids) do if settings[key] then anyEnabled=true;break end end
  if localWorld and anyEnabled then
   local list=api.list()
   if type(list)=="table" and only=="mantabow" then
    c,o,bowRole,bowStatus=Bow.select(api,list,p,settings.bowheld==true,role)
    if c then id="mantabow" end
    if bowStatus~=self.lastBowStatus then log("BOW DETECTION: "..bowStatus);self.lastBowStatus=bowStatus end
   elseif type(list)=="table" then
    for _,candidate in ipairs(list) do
     for _,key in ipairs(ids) do
      if settings[key] then
       local owner=eligible(candidate,p,key)
       if owner then
        if c and not api.same(c,candidate) then ambiguous=true end
        c,o,id=candidate,owner,key
       end
      end
     end
    end
   end
  end
  if ambiguous then c=nil;id=nil end
  local blocked=false
  -- At most one cached component per model. Park only proven local attachments;
  -- never reuse a child when owner or parent changes. Other models can proceed
  -- while a different, verified hidden child awaits native invalidation.
  for _,key in ipairs(ids) do
   local B=backends[key];local phase=B.poll();local a=B.active
   if phase=="unsafe" then blocked=true
   elseif phase=="live" and a then
    local retained=localWorld and settings[key] and a.mode==mode and api.valid(a.parent)
      and api.valid(a.owner) and api.linked(a.parent,p)
      and api.same(api.call(a.parent,"GetOwner"),a.owner)
      and (key~=id or (api.same(a.parent,c) and api.same(a.owner,o)))
      and (not a.variant or a.variant==variants.resolve(key,theme,rows[key].file).key)
    if not retained then
     B.restore()
     if B.active and not B.active.hidden then blocked=true end
    elseif key~=id then
     if not B.visibility(false) then
      B.restore();if B.active and not B.active.hidden then blocked=true end
     end
    end
   elseif phase~="idle" and (not a or not a.hidden) then blocked=true end
  end
  self.activeId=nil
  if blocked then
   -- Don't show another overlay when the old one cannot be proven hidden.
   for _,key in ipairs(ids) do local B=backends[key];if B.poll()=="live" then B.visibility(false) end end
   self.status="Cleanup uncertain; use Recover or restart";return
  end
  if not localWorld then self.status="Original geometry (standalone only)";return end
  if not c then self.status=ambiguous and "Ambiguous equipment" or (only=="mantabow" and (bowStatus or "Bow disabled / no visible bow") or "Waiting for matching local tool");return end
  local B=backends[id];local phase=B.poll()
  if phase=="live" then
   if self.failures[id] then self.status=id.." update failed; use Recover";return end
   local ok,err=B.recolor(theme,function(child,mid,t)return retint(child,mid,id,t) end)
   if not ok then B.restore();self.failures[id]=tostring(err);self.status=id.." atlas update failed; use Recover";return end
   if not B.visibility(true) then B.restore();self.failures[id]="visibility unverified";self.status=id.." visibility unverified; original restored";return end
   self.pending=false;self.activeId=id;self.status=id.." / "..theme.." active"..(bowRole and (" ("..bowRole..")") or "");return
  elseif phase~="idle" then self.status=id.." cleanup pending";return end
  if not (self.pending or settings.automatic) then self.status="Original geometry (manual)";return end
  if self.failures[id] then self.status=id.." failed; use Recover to retry";return end
  local variant=variants.resolve(id,theme,rows[id].file)
  local ok,v,i=pcall(data.read,dir.."../Geometry/"..variant.file)
  if not ok then self.status=id.." payload rejected";self.failures[id]=tostring(v);log(self.status..": "..tostring(v));return end
  local built,sections
  if variant.imported then
   built,sections=pcall(data.importedSections,v,i,dir.."../Geometry/"..variant.file:gsub("%.bbg$",".bbm"))
  else built,sections=pcall(rows[id].replace and data.toolSections or data.sections,v,i) end
  if not built then self.failures[id]=tostring(sections);self.status=id.." section preparation failed";return end
  self.pending=false
  log("EQUIPMENT GEOMETRY TARGET: "..api.name(o).." "..(role or bowRole or "held").." "..variant.file)
  local success,err=B.apply(c,o,sections,mode,theme,function(child,t,surface) return material(child,id,t,surface) end,rows[id].replace or (id=="nailbat" and (api.name(o):match("^BP_Bat_C ")~=nil or api.name(o):match("^BP_BackWeapon_Bat_C ")~=nil)))
  if success then B.active.variant=variant.key;self.activeId=id;self.status=id.." / "..theme.." active"..(bowRole and (" ("..bowRole..")") or "")
  else self.failures[id]=tostring(err);self.status=id.." failed; other models remain available" end
 end
 return self
end
return M
