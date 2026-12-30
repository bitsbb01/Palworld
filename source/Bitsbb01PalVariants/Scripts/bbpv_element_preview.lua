-- Original, no-PAK visual proof of concept for one verified Lamball body.
-- Never writes CharacterID, type, spawn, capture, stats or saves.
local M={}
local types={"Fire","Water","Grass","Electric","Ice","Ground","Dragon","Dark","Neutral"}
local body="MaterialInstanceConstant /Game/Pal/Model/Character/Monster/SheepBall/MI_Sheepball_Body.MI_Sheepball_Body"
local texName="Texture2D /Game/Pal/Model/Character/Monster/SheepBall/T_Sheepball_Body_B.T_Sheepball_Body_B"
local function safe(f,...) if type(f)~="function" then return end;local ok,r=pcall(f,...);if ok then return r end end
local function get(o,k)return safe(function()return o[k]end)end
local function call(o,k,...)local a=table.pack(...);return safe(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function valid(o)return o~=nil and call(o,"IsValid")==true end
local function addr(o)return valid(o) and call(o,"GetAddress") or nil end
local function same(a,b)local x,y=addr(a),addr(b);return x~=nil and x==y end
local function name(o)return valid(o) and (call(o,"GetFullName") or "") or "" end
local function file(p)local f=io.open(p,"rb");if f then f:close();return true end;return false end
local function png(p)
 local f=io.open(p,"rb");if not f then return false end
 local b=f:read(24);local n=f:seek("end");f:close()
 if not b or #b~=24 or b:sub(1,8)~="\137PNG\13\10\26\10" or b:sub(13,16)~="IHDR" or not n or n>32*1024*1024 then return false end
 local x,y=string.unpack(">I4I4",b,17);return x>0 and y>0 and x<=4096 and y<=4096
end
local function pos(o)
 local p=call(o,"K2_GetActorLocation");local x,y,z=get(p,"X"),get(p,"Y"),get(p,"Z")
 if type(x)=="number" and type(y)=="number" and type(z)=="number" then return {x,y,z} end
end
local function localPawn()
 local h=safe(require,"UEHelpers");local pc=h and safe(h.GetPlayerController)
 if not valid(pc) or call(pc,"HasAuthority")~=true or call(pc,"IsLocalController")~=true or call(pc,"GetNetMode")~=0 then return nil end
 return call(pc,"K2_GetPawn")
end
function M.new(root,folder,log)
 local dir=folder.."../Textures/SheepBall/"
 local choice=4;local lease
 local self={}
 local function blocked()return file(root.."ElementalVariantsSkin/Scripts/main.lua") and file(root.."ElementalVariantsSkin/enabled.txt") end
 local function restore()
  if not lease then return true end
  local l=lease
  if not valid(l.mesh) or not same(call(l.mesh,"GetMaterial",l.slot),l.mid) then lease=nil;return true end
  if not valid(l.old) then return false end
  call(l.mesh,"SetMaterial",l.slot,l.old)
  if same(call(l.mesh,"GetMaterial",l.slot),l.old) then lease=nil;return true end
  return false
 end
 function self.status()
  return {theme=types[choice],ready=png(dir..types[choice]..".png"),active=lease~=nil,blocked=blocked()}
 end
 function self.next()choice=choice%#types+1;return true,"Selected "..types[choice].." visual preview" end
 function self.restore()local ok=restore();return ok,ok and "Original appearance restored" or "Restore failed; restart to clear transient effect" end
 function self.apply(random)
  if blocked() then return false,"Disable old ElementalVariants skin mod first" end
  if not restore() then return false,"Previous preview could not be restored" end
  if random then
   local available={};for i,t in ipairs(types) do if png(dir..t..".png") then available[#available+1]=i end end
   if #available==0 then return false,"No Lamball PNGs installed" end
   choice=available[math.random(#available)]
  end
  local path=dir..types[choice]..".png"
  if not png(path) then return false,"Need "..types[choice]..".png from Lamball body export" end
  local pawn=localPawn();local p=pos(pawn);if not p then return false,"Standalone local player required" end
  local nearest,dist=nil,1200^2
  local list=safe(FindAllOf,"BP_SheepBall_C")
  for _,a in ipairs(type(list)=="table" and list or {}) do
   if valid(a) and name(a):match("^BP_SheepBall_C ") and name(get(a,"Controller")):match("^BP_MonsterAIController_Wild_C ") then
    local q=pos(a);if q then local d=(p[1]-q[1])^2+(p[2]-q[2])^2+(p[3]-q[3])^2;if d<dist then nearest,dist=a,d end end
   end
  end
  if not nearest then return false,"Stand within 12 m of a wild Lamball" end
  local mesh=get(nearest,"Mesh")
  local count=call(mesh,"GetNumMaterials")
  if not valid(mesh) or type(count)~="number" or count<1 or count>16 then return false,"Unrecognized mesh" end
  local slot,old
  for i=0,count-1 do
   local m=call(mesh,"GetMaterial",i);local node=m
   for _=1,5 do
    if name(node)==body then if slot~=nil then return false,"Ambiguous body slots" end;slot,old=i,m;break end
    node=get(node,"Parent")
   end
  end
  if slot==nil or not valid(old) then return false,"Verified body material unavailable" end
  local param=safe(FName,"Base Texture");local none=safe(FName,"None")
  if param==nil or none==nil then return false,"FName unavailable" end
  local original=call(old,"K2_GetTextureParameterValue",param)
  if name(original)~=texName then return false,"Original body texture did not match" end
  local render=safe(StaticFindObject,"/Script/Engine.Default__KismetRenderingLibrary")
  local material=safe(StaticFindObject,"/Script/Engine.Default__KismetMaterialLibrary")
  local textureClass=safe(StaticFindObject,"/Script/Engine.Texture2D")
  if not valid(render) or not valid(material) or not valid(textureClass) then return false,"Runtime material libraries unavailable" end
  local tex=call(render,"ImportFileAsTexture2D",nearest,path)
  if not valid(tex) or call(tex,"IsA",textureClass)~=true then return false,"PNG import failed" end
  local mid=call(material,"CreateDynamicMaterialInstance",mesh,old,none,0)
  if not valid(mid) or same(mid,old) or not same(call(mid,"K2_GetTextureParameterValue",param),original) then return false,"Private MID preflight failed" end
  call(mid,"SetTextureParameterValue",param,tex)
  if not same(call(mid,"K2_GetTextureParameterValue",param),tex) then return false,"Texture readback failed" end
  if not same(call(mesh,"GetMaterial",slot),old) then return false,"Body changed during preview" end
  lease={mesh=mesh,old=old,mid=mid,slot=slot,texture=tex}
  call(mesh,"SetMaterial",slot,mid)
  if not same(call(mesh,"GetMaterial",slot),mid) then restore();return false,"Body assignment not verified" end
  log("ELEMENT visual preview "..types[choice].." on "..name(nearest).."; gameplay unchanged")
  return true,types[choice].." visual preview; actual element unchanged"
 end
 return self
end
return M
