-- Exact asset evidence from the user's local FModel export and runtime log. No original
-- game data or geometry is included in this mod.
local M={}
local resource="/Game/Pal/Model/Prop/Resource/PalCrystal/"
local oreRoot="/Game/Pal/Model/Prop/Resource/Rock/"
local rock="/Game/Pal/Model/Prop/Architecture/StonePit/"
local large="/Game/Pal/Model/Prop/Architecture/StonePitLarge/SM_StonePitLarge.SM_StonePitLarge"
local function full(dir,n)return "StaticMesh "..dir..n.."."..n end
local wild={
 [full(resource,"SM_PalCrystalL")]="wildL",
 [full(resource,"SM_PalCrystalM")]="wildM",
 [full(resource,"SM_PalCrystalS")]="wildS"
}
-- Verified wild rock meshes, NOT dropped item meshes.
-- Coal deliberately uses the stock visual; quartz is intentionally untouched.
-- Keep diagnostics read-only, and admit only steel and sulfur.
local ores={
 [full(oreRoot,"SM_RockSteel")]={kind="oreSteel",class="BP_MapObject_DamagableRock0002_C"},
 [full(oreRoot,"SM_RockSulfur")]={kind="oreSulfur",class="BP_MapObject_DamagableRock0006_C"}
}
local basic={}
for _,x in ipairs({"A","B","C"})do basic[full(rock,"SM_StonePit_SM_StonePit_Rock"..x)]="mineI" end
function M.kind(mesh,id,actorClass,isMapObject,isBuild,enabled)
 if isMapObject~=true then return end
 -- Runtime log confirms the actual wild class and nil model ID:
 -- BP_MapObject_DamagableRock0005_C / 0017_C. Exact mesh + exact
 -- native rock class; dropped items reuse these meshes and MUST be excluded.
 if isBuild==false and type(actorClass)=="string"and actorClass:match("^BP_MapObject_DamagableRock%d+_C$")then
  if enabled.WildNodes and wild[mesh]then return wild[mesh]end
  local ore=ores[mesh]
  if enabled.WildOre and ore and actorClass==ore.class then return ore.kind end
 end
 if isBuild~=true or not enabled.MiningSites then return end
 if id=="BB01_PaldiumMiningSite"and actorClass=="BP_BuildObject_CopperPit_C"then return basic[mesh]end
 if id=="BB01_PaldiumMiningSiteII"and actorClass=="BP_BuildObject_CopperPit_2_C"and mesh=="StaticMesh "..large then return "mineII"end
end
function M.possible(mesh)return wild[mesh]~=nil or ores[mesh]~=nil or basic[mesh]~=nil or mesh=="StaticMesh "..large end
return M
