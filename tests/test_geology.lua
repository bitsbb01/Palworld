local dir="source/Bitsbb01PaldiumCrystals/Scripts/"
local G=dofile(dir.."bbpv_crystal_geometry.lua")
local S=dofile(dir.."bbpv_crystal_scope.lua")
local B=dofile(dir.."bbpv_crystal_backend.lua")
local cfg=dofile(dir.."bbpv_crystal_config.lua")
local root="StaticMesh /Game/Pal/Model/Prop/Resource/PalCrystal/"
for _,x in ipairs({"L","M","S"})do
 local asset=root.."SM_PalCrystal"..x..".SM_PalCrystal"..x
 for _,class in ipairs({"BP_MapObject_DamagableRock0005_C","BP_MapObject_DamagableRock0017_C"})do
  assert(S.kind(asset,nil,class,true,false,cfg)=="wild"..x)
 end
 assert(not S.kind(asset,nil,"BP_MapObject_CommonDropItem3D_C",true,false,cfg))
 assert(not S.kind(asset,nil,"BP_Item_Paldium_C",true,false,cfg))
 assert(not S.kind(asset,nil,"BP_MapObject_DamagableRock0005_C",true,true,cfg))
 assert(not S.kind(asset,nil,"BP_MapObject_DamagableRock0005_C",false,false,cfg))
end
local oreRoot="StaticMesh /Game/Pal/Model/Prop/Resource/Rock/"
local itemRoot="StaticMesh /Game/Pal/Model/Prop/Resource/Ore/"
local verified={Steel="0002",Sulfur="0006"}
for x,n in pairs(verified)do
 local asset=oreRoot.."SM_Rock"..x..".SM_Rock"..x
 local cls="BP_MapObject_DamagableRock"..n.."_C"
 assert(S.possible(asset))
 assert(S.kind(asset,nil,cls,true,false,cfg)=="ore"..x)
 assert(not S.kind(asset,nil,"BP_MapObject_DamagableRock0012_C",true,false,cfg))
 assert(not S.kind(asset,nil,"BP_MapObject_CommonDropItem3D_C",true,false,cfg))
 assert(not S.kind(asset,nil,"BP_Item_Ore_"..x.."_C",true,false,cfg))
 assert(not S.kind(asset,nil,"BP_PalMapObjectSpawner_PalCrystal_C",true,false,cfg))
 assert(not S.kind(asset,nil,cls,true,true,cfg))
 assert(not S.kind(asset,nil,cls,true,false,{WildNodes=true,WildOre=false,MiningSites=true}))
 assert(not S.kind(asset,nil,cls,false,false,cfg))
 assert(not S.kind(asset,nil,cls,true,nil,cfg))
 local item=itemRoot.."SM_Ore_"..x..".SM_Ore_"..x
 assert(not S.possible(item))
 assert(not S.kind(item,nil,cls,true,false,cfg))
end
local coal=oreRoot.."SM_RockCoal.SM_RockCoal"
assert(not S.possible(coal))
assert(not S.kind(coal,nil,"BP_MapObject_DamagableRock0004_C",true,false,cfg))
assert(not S.kind(coal,nil,"BP_MapObject_DamagableRock0002_C",true,false,cfg))
assert(not S.kind(coal,nil,"BP_MapObject_DamagableRock0006_C",true,false,cfg))
assert(not S.possible(oreRoot.."SM_RockQuartz.SM_RockQuartz"))
assert(not S.kind(oreRoot.."SM_RockQuartz.SM_RockQuartz",nil,"BP_MapObject_DamagableRock0007_C",true,false,cfg))
assert(not S.possible(itemRoot.."SM_Ore_Quartz.SM_Ore_Quartz"))
assert(not S.possible(oreRoot.."SM_RockUnknown.SM_RockUnknown"))
local D=dofile(dir.."bbpv_ore_diagnostic.lua")
assert(D.relevant(oreRoot.."SM_RockQuartz.SM_RockQuartz",false))
assert(D.relevant("StaticMesh /Game/Pal/Model/Prop/Resource/New/SM_Future.SM_Future",true))
assert(not D.relevant("StaticMesh /Game/Pal/Model/Prop/Resource/EggHarvestingSpot/SM_EggHarvestingSpot.SM_EggHarvestingSpot",false))
assert(not D.record(itemRoot,"BP_MapObject_CommonDropItem3D_C"))
assert(D.record(oreRoot,"BP_MapObject_DamagableRock0006_C"))
local r="StaticMesh /Game/Pal/Model/Prop/Architecture/StonePit/SM_StonePit_SM_StonePit_RockA.SM_StonePit_SM_StonePit_RockA"
local l="StaticMesh /Game/Pal/Model/Prop/Architecture/StonePitLarge/SM_StonePitLarge.SM_StonePitLarge"
assert(S.kind(r,"BB01_PaldiumMiningSite","BP_BuildObject_CopperPit_C",true,true,cfg)=="mineI")
assert(S.kind(l,"BB01_PaldiumMiningSiteII","BP_BuildObject_CopperPit_2_C",true,true,cfg)=="mineII")
assert(not S.kind(r,"CopperPit","BP_BuildObject_CopperPit_C",true,true,cfg))
assert(not S.kind(l,"CopperPit_2","BP_BuildObject_CopperPit_2_C",true,true,cfg))
local bound={origin={X=0,Y=0,Z=25},extent={X=60,Y=80,Z=60}}
for _,kind in ipairs({"wildL","wildM","wildS","mineI","mineII","oreSteel","oreSulfur"})do
 local s=G.make(bound,kind,12345);local other=G.make(bound,kind,54321)
 assert(#s.vertices==#s.indices and #s.vertices==#s.normals and #s.vertices==#s.uv and #s.vertices==#s.tangents and #s.vertices<=1000)
 assert(#s.indices%3==0 and #s.indices>0)
 assert(s.vertices[1].X~=other.vertices[1].X or s.vertices[1].Y~=other.vertices[1].Y)
 local top=-math.huge
 for i,p in ipairs(s.vertices)do
  assert(math.abs(p.X)<1000 and math.abs(p.Y)<1000 and math.abs(p.Z)<1000)
  local n=s.normals[i];assert(math.abs(n.X^2+n.Y^2+n.Z^2-1)<1e-5)
  assert(s.indices[i]==i-1);assert(s.uv[i].X>=0 and s.uv[i].X<=1 and s.uv[i].Y>=0 and s.uv[i].Y<=1);top=math.max(top,p.Z)
 end
 if kind:match("^wild") or kind:match("^ore")then assert(top>bound.origin.Z+bound.extent.Z,"crystals should protrude")end
 print(kind,#s.vertices,math.floor(top))
end
-- Check dimensions representative of several wild outcrops and verify
-- original generated surfaces are finite and deterministic.
for _,kind in ipairs({"oreSteel","oreSulfur"})do
 for _,e in ipairs({{X=60,Y=80,Z=60},{X=100,Y=65,Z=80},{X=35,Y=45,Z=38}})do
  for seed=1,20 do
   local b={origin={X=10,Y=-10,Z=20},extent=e}
   local s=G.make(b,kind,seed);local t=G.make(b,kind,seed)
   local top=-math.huge;local bottom=math.huge
   for j,v in ipairs(s.vertices)do
    assert(v.X==t.vertices[j].X and v.Y==t.vertices[j].Y and v.Z==t.vertices[j].Z)
    top=math.max(top,v.Z);bottom=math.min(bottom,v.Z)
   end
   assert(top>b.origin.Z+e.Z and bottom<b.origin.Z+e.Z*.3)
  end
 end
end
local function newO()
 return {alive=true,IsValid=function(self)return self.alive end}
end
local actor,parent,child,cls,mid=newO(),newO(),newO(),newO(),newO()
parent.visible=true;parent.collision=2
function actor:AddComponentByClass(c,manual,t,deferred) assert(c==cls and manual and deferred);child.owner=self;return child end
function actor:FinishAddComponent(c,manual,t)assert(c==child and manual);child.finished=true end
function child:GetOwner()return self.owner end
function child:GetAttachParent()return self.parent end
function child:SetVisibility(x)self.visible=x end
function child:IsVisible()return self.visible end
function child:SetCollisionEnabled(x)self.collision=x end
function child:GetCollisionEnabled()return self.collision end
function child:SetGenerateOverlapEvents(x)assert(x==false)end
function child:SetIsReplicated(x)self.rep=x end
function child:GetIsReplicated()return self.rep end
function child:K2_AttachToComponent(p,n,a,b,c,weld)assert(weld==false);self.parent=p;return true end
function child:CreateMeshSection_LinearColor(i,verts,indices,n,uv,a,b,c,d,t,col)assert(self.finished and col==false and self.collision==0 and #verts>0);self.count=i+1 end
function child:GetNumSections()return self.count end
function child:SetMaterial(i,m)self.mat=m end
function child:GetMaterial(i)return self.mat end
function child:ClearAllMeshSections()self.count=0 end
function child:K2_DestroyComponent(o)assert(o==actor);self.alive=false end
local api={call=function(o,k,...)local ok,res=pcall(o[k],o,...);if ok then return res,true end;return nil,false,res end,
 get=function(o,k)return o[k]end,valid=function(o)return o and o.alive==true end,
 same=function(a,b)return a==b end,class=function()return cls end,none=function()return "None"end}
local z=B.new(api,function()end)
assert(z.apply(parent,actor,{G.make(bound,"oreSteel",18)},"full","oreSteel",function(_,theme) assert(theme=="oreSteel");return mid end,false))
assert(child.visible==true and child.collision==0 and child.rep==false)
assert(parent.visible==true and parent.collision==2)
assert(z.visibility(false) and child.visible==false)
assert(z.visibility(true) and child.visible==true)
assert(z.restore()==true and child.alive==false and parent.visible and parent.collision==2)
-- Failure before geometry must preserve original parent and clean owned child.
child=newO();function child:GetOwner()return self.owner end
function child:SetVisibility(x)self.visible=x end
function child:SetCollisionEnabled()error("unavailable")end
function child:IsVisible()return self.visible end
function child:ClearAllMeshSections()end
function child:K2_DestroyComponent(o)assert(o==actor);self.alive=false end
local zz=B.new(api,function()end)
assert(not zz.apply(parent,actor,{G.make(bound,"wildM",19)},"full","Paldium",function()return mid end,false))
assert(parent.visible and parent.collision==2)
for f in io.popen("find source/Bitsbb01PaldiumCrystals -name '*.lua'"):lines()do assert(loadfile(f))end
print("PASS: stock coal and quartz excluded, exact wild and custom targets, original randomized facets, geometry validation, noncolliding/nonreplicated child, original state preserved, cleanup and failure handling.")
