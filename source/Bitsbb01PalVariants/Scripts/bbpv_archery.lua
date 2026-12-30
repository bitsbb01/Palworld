-- An original PalSchema compatibility patch using verified native arrow identifiers.
local M={}
local function read(p)local f=io.open(p,"rb");if not f then return nil end;local s=f:read(16385) or "";f:close();return s end
local function try(f,...)if type(f)~="function" then return nil end;local ok,r=pcall(f,...);if ok then return r end end
local function call(o,k,...)local a=table.pack(...);return try(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function get(o,k)return try(function()return o[k]end)end
function M.new(root,log)
 local base=root.."PalSchema/mods/Bitsbb01Archery/"
 local on=base.."blueprints/elemental_arrows.json";local off=base.."elemental_arrows.bbpv-disabled"
 local function status()
  local a,b=read(on),read(off)
  if read(root.."PalSchema/mods/UpperBowsElementalArrows/blueprints/compound_bow.jsonc") then return "Old provider conflict",false end
  if a and b then return "Conflict (two files)",false end
  if a then return "ON (restart)",true end
  if b then return "OFF",true end
  return "Missing patch",false
 end
 local self={}
 function self.status()local s,a=status();return {selected=s,available=a}end
 function self.toggle()
  local s,a=status();if not a then return false,s end
  local from,to=on,off;if s=="OFF" then from,to=off,on end
  local b=read(from);if not b or read(to)~=nil or not os.rename(from,to) then return false,"Patch move failed" end
  if read(to)~=b then return false,"Patch verification failed; check files" end
  return true,"Archery patch "..(s=="OFF" and "ON" or "OFF").."; fully restart"
 end
 function self.scan()
  local count=0
  for _,c in ipairs({"BP_WeakerBow_C","BP_Bow_Triple_C","BP_Bowgun_C","BP_CompoundBow_C","BP_SFBow_C","BP_SkyBow_C"}) do
   local o=try(FindFirstOf,c)
   if call(o,"IsValid")==true then
    count=count+1;log("ARCHERY "..c.." SupportedBulletMap type="..type(get(o,"SupportedBulletMap")))
    local map=get(o,"SupportedBulletMap")
    -- Read only, no native TMap writes.
    local n=0
    pcall(function()map:ForEach(function(k,v)
      if n>=20 then return end;n=n+1
      local key=call(k,"get");local value=call(v,"get")
      log("ARCHERY MAP "..c.." key="..tostring(call(get(key,"Key"),"ToString") or "?").." value="..tostring(call(value,"GetFullName") or "?"))
    end)end)
   end
  end
  return true,"Archery diagnostic logged; "..count.." loaded classes"
 end
 return self
end
return M
