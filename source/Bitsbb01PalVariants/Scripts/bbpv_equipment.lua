local M={}
local function try(fn,...)
    local result=table.pack(pcall(fn,...))
    if result[1] then return result[2],true end
    return nil,false,tostring(result[2])
end
local function get(o,k) return try(function() return o[k] end) end
local function call(o,k,...)
    local args=table.pack(...)
    return try(function() return o[k](o,table.unpack(args,1,args.n)) end)
end
local function valid(o)
    if o==nil then return false end
    local v,s=call(o,"IsValid"); return s and v==true
end
local function name(o)
    if not valid(o) then return "<invalid>" end
    local n=call(o,"GetFullName")
    return type(n)=="string" and n or "<unnamed>"
end
local function addr(o)
    if not valid(o) then return nil end
    local a=call(o,"GetAddress"); return a
end
local function same(a,b)
    local x,y=addr(a),addr(b); return x~=nil and y~=nil and x==y
end
local function mesh(c)
    for _,fn in ipairs({"GetSkeletalMeshAsset","GetSkinnedAsset","GetStaticMesh"}) do
        local m=call(c,fn); if valid(m) then return m end
    end
    for _,key in ipairs({"SkeletalMesh","SkinnedAsset","StaticMesh","SkeletalMeshAsset"}) do
        local m=get(c,key); if valid(m) then return m end
    end
end
-- Only the pawn's component, or a component owned/attached by a pawn-linked
-- actor, can be edited. A weapon elsewhere in the world is diagnostic-only.
local function is_local_component(c,p)
    local queue={}; local seen={}
    local function enqueue(o)
        local a=addr(o); if a and not seen[a] then seen[a]=true; queue[#queue+1]=o end
    end
    enqueue(c)
    local i=1
    while i<=#queue and i<=20 do
        local o=queue[i]; i=i+1
        if same(o,p) then return true end
        for _,fn in ipairs({"GetOwner","GetAttachParent","GetAttachParentActor"}) do enqueue(call(o,fn)) end
    end
    return false
end
local ids={"nailbat","vikingaxe","dwarvenpick","mantabow"}
local order={"designer","ghost","inferno","cyberpunk","survivor","royal","frozen","dragon","stealth","toxic","celestial"}
function M.new(root,folder,log)
 local dir=folder.."../Equipment/Scripts/"
 package.path=dir.."?.lua;"..package.path
 local Geometry=require("geometry_controller")
 local path=folder.."bbpv-equipment-state.txt"
 local settings={theme="designer",nailbat=true,vikingaxe=true,dwarvenpick=true,mantabow=true,bowheld=true,automatic=true,preview=false}
 local function read(p) local f=io.open(p,"rb");if not f then return nil end;local b=f:read(1024);f:close();return b end
 local raw=read(path) or read(path..".bak")
 if raw then
  for k,v in raw:gmatch("(%w+)=(%w+)") do
   if k=="theme" and Geometry.themes[v] then settings.theme=v
   elseif type(settings[k])=="boolean" and (k=="bowheld" or k=="nailbat" or k=="vikingaxe" or k=="dwarvenpick" or k=="mantabow") then
    if v=="true" or v=="false" then settings[k]=v=="true" end
   end
  end
 end
 local function save()
  local lines={"theme="..settings.theme,"bowheld="..tostring(settings.bowheld)}
  for _,id in ipairs(ids) do lines[#lines+1]=id.."="..tostring(settings[id]) end
  local data=table.concat(lines,"\n").."\n"
  local f=io.open(path..".new","wb");if not f then return false end
  local w=f:write(data);local c=f:close();if not w or not c then return false end
  os.remove(path..".bak")
  if read(path) and not os.rename(path,path..".bak") then return false end
  if not os.rename(path..".new",path) then os.rename(path..".bak",path);return false end
  return read(path)==data
 end
 local function pc()
  local helpers=try(require,"UEHelpers")
  if helpers then return try(helpers.GetPlayerController) end
 end
 local function pawn()
  local c=pc()
  if not valid(c) or call(c,"IsLocalController")~=true then return nil end
  local p=call(c,"K2_GetPawn");if not valid(p) then p=get(c,"Pawn") end
  if valid(p) then return p end
 end
 local snapshot=nil
 local reports={}
 local api={valid=valid,same=same,call=call,get=get,name=name,mesh=mesh,linked=is_local_component,
  find=function(p)return try(StaticFindObject,p) end,load=function(p)return try(LoadAsset,p) end,none=function()return FName("None")end,
  list=function()return snapshot end,
  netmode=function()return call(pc(),"GetNetMode")end,
  class=function()local c=try(StaticFindObject,"/Script/ProceduralMeshComponent.ProceduralMeshComponent");if valid(c) then return c end end}
 local controllers={}
 for _,id in ipairs(ids) do controllers[id]={held=Geometry.new(api,dir,log,settings,id,"held"),back=Geometry.new(api,dir,log,settings,id,"back")} end
 local self={}
 local function blocked()return read(root.."Bitsbb01EquipmentSkins/Scripts/main.lua")~=nil end
 function self.status()
  local out={theme=Geometry.themes[settings.theme],blocked=blocked(),bowheld=settings.bowheld and "ON (rigid)" or "OFF (animated)"}
  for _,id in ipairs(ids) do out[id]=settings[id] and ("ON | H: "..controllers[id].held.indicator(id).." B: "..controllers[id].back.indicator(id)) or "OFF" end
  return out
 end
 function self.tick()
  local p=not blocked() and pawn() or nil
  snapshot=p and try(FindAllOf,"SkeletalMeshComponent") or nil
  if p and type(snapshot)=="table" then
   for _,c in ipairs(snapshot) do
    local o=call(c,"GetOwner")
    local cls=name(o):match("^(%S+) ")
    if cls and (cls:match("^BP_AxeTier%d+_C$") or cls:match("^BP_PickaxeTier%d+_C$") or cls:match("^BP_Bat%d*_C$") or cls:find("Bow",1,true) or cls:match("^BP_BackWeapon_")) and is_local_component(c,p) then
     local key=cls.." | "..name(mesh(c))
     if not reports[key] then reports[key]=true;log("Equipment mapping: "..key) end
    end
   end
  end
  for _,id in ipairs(ids) do
   for role,c in pairs(controllers[id]) do
   local ok,err=pcall(c.tick,p)
   if not ok then
    if c.lastError~=tostring(err) then log("Equipment "..id.."/"..role.." error: "..tostring(err));c.lastError=tostring(err) end
    pcall(c.restore)
   end
   end
  end
  snapshot=nil
 end
 function self.cleanup() for _,id in ipairs(ids) do for _,c in pairs(controllers[id]) do pcall(c.restore) end end end
 function self.action(key)
  if blocked() then return false,"Move old EquipmentSkins folder outside Mods first" end
  if key=="theme" then
   for i,v in ipairs(order) do if v==settings.theme then settings.theme=order[i%#order+1];break end end
  elseif key=="original" then for _,id in ipairs(ids) do settings[id]=false end
  elseif key=="defaults" then
   for _,id in ipairs(ids) do settings[id]=true;for _,c in pairs(controllers[id]) do c.recover() end end
   settings.theme="designer";settings.bowheld=true
  elseif key=="bowheld" then settings.bowheld=not settings.bowheld
  elseif controllers[key] then settings[key]=not settings[key];if settings[key] then for _,c in pairs(controllers[key]) do c.recover() end end
  else return false,"Unknown equipment action" end
  local saved=save()
  for _,id in ipairs(ids) do for _,c in pairs(controllers[id]) do c.request() end end
  self.tick()
  return saved,saved and ("Saved | "..Geometry.themes[settings.theme]) or "Applied for this session; settings could not be saved"
 end
 log("Integrated equipment ready; Designer defaults ON; held bow rigid ON (visual test)"..(blocked() and "; old provider files detected" or ""))
 return self
end
return M
