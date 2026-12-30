-- Bitsbb01 original QoL: a small, read-only wear indicator.
-- No Palished code, images, widget styles or config are imported.
local M={}
local function safe(f,...)if type(f)~="function" then return nil end;local ok,r=pcall(f,...);if ok then return r end end
local function field(o,k)return safe(function()return o[k]end)end
local function call(o,k,...)local a=table.pack(...);return safe(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function valid(o)return o~=nil and call(o,"IsValid")==true end
local function has(p)local f=io.open(p,"rb");if f then f:close();return true end;return false end
local function read(p)local f=io.open(p,"rb");if not f then return nil end;local s=f:read(12);f:close();return s end
local function finite(n)return type(n)=="number" and n==n and math.abs(n)<math.huge end
local function getHUD()
 local candidates=safe(FindAllOf,"WBP_Ingame_PlayerGauge_Separated_C")
 local chosen=nil
 for _,hud in ipairs(type(candidates)=="table" and candidates or {}) do
  if valid(hud) and call(hud,"IsVisible")==true then
   local owner=call(hud,"GetOwningPlayer")
   if valid(owner) and call(owner,"IsLocalController")==true and valid(field(hud,"Canvas_WeaponInfo")) then
    if chosen then return nil end
    chosen=hud
   end
  end
 end
 return chosen
end
local function measure(hud,system)
 if not valid(hud) or field(hud,"isRiding")==true then return nil end
 if call(field(hud,"Canvas_WeaponInfo"),"IsVisible")~=true or call(field(hud,"Icon_Weapon"),"IsVisible")~=true then return nil end
 if not valid(system) then return nil end
 local ref=field(hud,"nowHasWeapon")
 if ref==nil then return nil end
 local weapon=call(system,"Conv_SoftObjectReferenceToObject",ref)
 if not valid(weapon) then return nil end
 local dyn=field(weapon,"ownWeaponDynamicData")
 if not valid(dyn) then return nil end
 local current,maximum=call(dyn,"GetDurability"),call(dyn,"GetMaxDurability")
 if not finite(current) or not finite(maximum) or maximum<=0 or current<0 or current>maximum then return nil end
 return math.floor(100*current/maximum+0.5),current,maximum
end
function M.new(root,folder,log,api)
 local prefs=folder.."bbpv-qol-wear.txt"
 local enabled=read(prefs)=="on"
 local self={}
 local ui,hudAddress,last,failed
 local externalPath=root.."Palished/Scripts/main.lua"
 local function wearOff()
  local f=io.open(root.."Palished/config.lua","rb")
  if not f then return false end
  local b=f:read(65537);f:close()
  if not b or #b>65536 then return false end
  local hits,v=0,nil
  for line in b:gmatch("[^\r\n]+") do
   local value=line:match("^%s*durabilityBar%s*=%s*(%a+)%s*,")
   if value then hits=hits+1;v=value end
  end
  return hits==1 and v=="false"
 end
 local externalAtStart=has(externalPath)
 local externalWearOff=externalAtStart and wearOff()
 local function blocked()
  return has(externalPath) and (not externalWearOff or not wearOff())
 end
 local function cleanup()
  if valid(ui) then call(ui,"RemoveFromParent") end
  ui,hudAddress,last=nil,nil,nil
 end
 local function system()
  if api then return api.system() end
  local helper=safe(require,"UEHelpers")
  if helper then return safe(helper.GetKismetSystemLibrary) end
 end
 function self.status()
  return {provider=has(externalPath) and (blocked() and "Palished wear active / unknown" or "Palished wear off") or "Workshop only",
   selected=blocked() and "Disable Palished wear; restart" or enabled and (failed and "Error; toggle to retry" or "ON (test)") or "OFF",available=not blocked()}
 end
 function self.toggle()
  if blocked() then return false,"Disable Palished durability bar and restart, or remove Palished safely" end
  local next=not enabled;local s=next and "on" or "off"
  local f=io.open(prefs,"wb");if not f then return false,"Could not save QoL preference" end
  local ok=f:write(s);local closed=f:close();if not ok or not closed or read(prefs)~=s then return false,"QoL preference save failed" end
  enabled=next;failed=nil
  if not enabled then cleanup() end
  return true,enabled and "Independent wear indicator enabled (test)" or "Wear indicator removed"
 end
 function self.cleanup() cleanup() end
 function self.scan()
  local hud=getHUD()
  local p,c,m=measure(hud,system())
  if p then
   log("QOL wear current="..c.." maximum="..m.." percent="..p)
   return true,"Equipped wear: "..p.."% ("..string.format("%.0f / %.0f",c,m)..")"
  end
  log("QOL wear source unavailable or multiple HUDs; no writes")
  return false,"Wear unavailable; equip a durable tool and retry"
 end
 local function create(hud)
  local canvas,tree=field(hud,"Canvas_WeaponInfo"),field(hud,"WidgetTree")
  assert(valid(canvas) and valid(tree),"HUD tree not available")
  local c=StaticFindObject("/Script/UMG.TextBlock")
  assert(valid(c),"Text widget not available")
  local w=StaticConstructObject(c,tree,0,0,0,nil,false,false,nil)
  assert(valid(w),"Could not create wear widget")
  ui=w
  local slot=canvas:AddChildToCanvas(w)
  assert(valid(slot),"Could not attach wear widget")
  -- Compact percentage at the lower left inside the weapon panel, no base HUD edits.
  slot:SetAnchors({Minimum={X=0,Y=1},Maximum={X=0,Y=1}})
  slot:SetPosition({X=4,Y=-4})
  slot:SetAlignment({X=0,Y=1})
  slot:SetSize({X=56,Y=23})
  pcall(function()local font=w.Font;font.Size=14;w:SetFont(font)end)
  w:SetJustification(0)
  w:SetVisibility(3)
  hudAddress=call(hud,"GetAddress")
  assert(hudAddress~=nil,"Missing HUD identity")
 end
 function self.tick()
  if not enabled or blocked() or failed then cleanup();return end
  local ok,err=pcall(function()
   local hud=getHUD()
   local p=measure(hud,system())
   if not p then if valid(ui) then call(ui,"SetVisibility",1) end;last=nil;return end
   local address=call(hud,"GetAddress")
   if not address then cleanup();return end
   if address~=hudAddress or not valid(ui) then cleanup();create(hud) end
   if last~=p then
    ui:SetText(FText(p.."%"))
    -- Single amber low-wear state; no borrowed icon or style.
    local col=p<=20 and {R=1,G=.62,B=.18,A=1} or {R=.92,G=.95,B=1,A=1}
    call(ui,"SetColorAndOpacity",{SpecifiedColor=col,ColorUseRule=0})
    ui:SetVisibility(3);last=p
   end
  end)
  if not ok then failed=true;cleanup();log("QOL wear indicator paused: "..tostring(err)) end
 end
 return self
end
return M
