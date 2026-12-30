-- Diagnostic classification only. No game objects read or modified here.
local M={}
function M.relevant(mesh,knownRock)
 if type(mesh)~="string" or not mesh:match("^StaticMesh /Game/")then return false end
 local n=mesh:lower()
 if n:find("/resource/palcrystal/",1,true)then return false end
 if knownRock then return true end
 for _,k in ipairs({"/resource/ore/","/resource/rock/","sm_ore","ore_steel","ore_coal","ore_quartz","ore_sulfur","sulfur","coal","quartz","steel"})do
  if n:find(k,1,true)then return true end
 end
 return false
end
function M.record(mesh,actor)
 if type(actor)~="string"or actor==""or actor:match("^BP_Item_")or actor=="BP_MapObject_CommonDropItem3D_C"then return nil end
 return mesh.."|"..actor
end
return M
