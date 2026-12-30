-- Exact observed Old Bow and Three Shot Bow actor/mesh combinations.
-- Held rigid mode is opt-in. Original skeletal mesh and its animation/gameplay
-- remain untouched; only render flags are leased by the existing backend.
local M={}
local meshName="SkeletalMesh /Game/Pal/Model/Weapon/Bow/SK_Weapon_Bow_003/SK_Weapon_Bow_003.SK_Weapon_Bow_003"
local held={BP_WeakerBow_C=true,BP_Bow_Triple_C=true}
function M.select(api,list,p,allowHeld,wantRole)
 local ready,back={},{};local localHeld,localBack,hidden=0,0,0
 for _,c in ipairs(list) do
  if api.valid(c) then
   local o=api.call(c,"GetOwner")
   local cls=api.valid(o) and api.name(o):match("^(%S+) ")
   local role=held[cls] and "held" or cls=="BP_BackWeapon_Bow_C" and "back"
   if role and api.name(api.mesh(c))==meshName and api.linked(c,p) then
    if role=="held" then localHeld=localHeld+1 else localBack=localBack+1 end
    if api.call(c,"IsVisible")==true and api.get(c,"bHiddenInGame")~=true and api.get(o,"bHidden")~=true then
     local rows=role=="held" and ready or back
     local duplicate=false
     for _,r in ipairs(rows) do if api.same(r[1],c) then duplicate=true end end
     if not duplicate then rows[#rows+1]={c,o} end
    else hidden=hidden+1 end
   end
  end
 end
 if wantRole=="back" then ready={} elseif wantRole=="held" then back={} end
 if #ready>1 then return nil,nil,nil,"Ambiguous held bows; original retained" end
 if #ready==1 then
  if allowHeld then return ready[1][1],ready[1][2],"held rigid","Held bow detected (rigid test)" end
  return nil,nil,nil,"Held bow detected; animated original (enable held test for imported shape)"
 end
 if #back>1 then return nil,nil,nil,"Ambiguous holstered bows; original retained" end
 if #back==1 then return back[1][1],back[1][2],"back","Visible holstered bow detected" end
 if localHeld+localBack>0 then return nil,nil,nil,"Bow detected but hidden ("..hidden.." components); equip or holster" end
 return nil,nil,nil,"No matching local Old/Three Shot Bow"
end
return M
