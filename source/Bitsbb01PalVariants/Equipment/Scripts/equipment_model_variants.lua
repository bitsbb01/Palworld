-- Model and atlas are resolved together; no arbitrary path from preferences.
local M={}
local families={
 vikingaxe={file="ScornaAxe.bbg",atlasFamily="scornaaxe"},
 dwarvenpick={file="TekPick.bbg",atlasFamily="tekpick"},
 mantabow={file="MantaBow.bbg",atlasFamily="mantabow"}}
function M.resolve(id,theme,fixed)
 local v=families[id]
 if theme=="cyberpunk" and id=="vikingaxe" then v={file="CyberAxe.bbg",atlasFamily="cyberaxe"} end
 if theme=="cyberpunk" and id=="dwarvenpick" then v={file="CyberPick.bbg",atlasFamily="cyberpick"} end
 if id=="vikingaxe" and theme=="dragon" then v={file="RuneAxe.bbg",atlasFamily="runeaxe"} end
 if id=="mantabow" and theme=="royal" then v={file="GlowyBow.bbg",atlasFamily="glowybow"} end
 if id=="mantabow" and (theme=="cyberpunk" or theme=="toxic") then v={file="EnergyBow.bbg",atlasFamily="energybow"} end
 if id=="mantabow" and theme=="celestial" then v={file="CelestialBow.bbg",atlasFamily="celestialbow"} end
 if not v then return {key=id..":fixed",file=fixed,atlasFamily=id} end
 return {key=id..":"..v.file,file=v.file,atlasFamily=v.atlasFamily,imported=true}
end
return M
