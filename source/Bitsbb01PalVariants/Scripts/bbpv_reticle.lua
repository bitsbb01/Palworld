-- Original collection artwork. Visual only; no aiming or weapon changes.
local M={}
local themes={"Original","Ghost","Inferno","Cyberpunk","Survivor","Royal","Frozen","Dragon","Stealth","Toxic","Celestial"}
local function try(f,...)if type(f)~="function" then return nil end;local ok,r=pcall(f,...);if ok then return r end end
local function get(o,k)return try(function()return o[k]end)end
local function call(o,k,...)local a=table.pack(...);return try(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function valid(o)return o~=nil and call(o,"IsValid")==true end
local function addr(o)return valid(o) and call(o,"GetAddress") or nil end
local function file(p)local f=io.open(p,"rb");if f then f:close();return true end;return false end
local function read(p)local f=io.open(p,"rb");if not f then return nil end;local b=f:read(50);f:close();return b end
local function save(p,s)local f=io.open(p,"wb");if not f then return false end;local a=f:write(s);local b=f:close();return a and b and read(p)==s end
function M.new(root,folder,log)
 local path=folder.."bbpv-reticle-theme.txt";local sizePath=folder.."bbpv-reticle-size.txt"
 local choice=1;for i,t in ipairs(themes) do if t==read(path) then choice=i end end
 local size=tonumber(read(sizePath)) or .75;if size~=.5 and size~=.75 and size~=1 then size=.75 end
 local self={};local lease;local cached;local pause=false;local ticks=0
 local function blocked()return file(root.."ReticleOverhaul/Scripts/main.lua") end
 local function restore()
  if not lease then return true end
  local l=lease
  if valid(l.image) then call(l.image,"RemoveFromParent") end
  if valid(l.aim) and call(l.aim,"GetRenderOpacity")==0 then
   call(l.aim,"SetRenderOpacity",l.opacity)
   if call(l.aim,"GetRenderOpacity")~=l.opacity then pause=true;return false end
  end
  lease=nil;return true
 end
 local function localHUD()
  if valid(cached) and call(cached,"IsVisible")==true then return cached end
  cached=nil
  if ticks%5~=1 then return nil end
  local list=try(FindAllOf,"WBP_PlayerUI_C")
  local chosen
  for _,h in ipairs(type(list)=="table" and list or {}) do
   local owner=call(h,"GetOwningPlayer")
   if valid(h) and valid(owner) and call(owner,"IsLocalController")==true and call(h,"IsVisible")==true then
    if chosen then return nil end;chosen=h
   end
  end
  cached=chosen;return chosen
 end
 function self.status()return {theme=themes[choice],size=tostring(size),blocked=blocked(),paused=pause} end
 function self.next()
  if blocked() then return false,"Remove old ReticleOverhaul from active Mods first" end
  local next=choice%#themes+1
  if not restore() then return false,"Reticle cleanup failed; restart the game" end
  if not save(path,themes[next]) then return false,"Unable to save reticle choice" end
  choice=next;pause=false;return true,"Reticle: "..themes[choice]
 end
 function self.original()
  if not restore() then return false,"Cleanup failed; restart" end
  if not save(path,"Original") then return false,"Unable to save selection" end
  choice=1;pause=false;return true,"Original reticle selected"
 end
 function self.scale()
  local next=size==.5 and .75 or size==.75 and 1 or .5
  if not restore() or not save(sizePath,tostring(next)) then return false,"Could not change reticle size" end
  size=next;pause=false;return true,"Reticle scale "..size
 end
 function self.cleanup()restore();cached=nil end
 function self.tick()
  ticks=ticks+1
  if choice==1 or blocked() or pause then restore();return end
  local hud=localHUD()
  local aim,overlay,tree=get(hud,"WBP_PalAim"),get(hud,"Overlay_Aim"),get(hud,"WidgetTree")
  if not valid(hud) or not valid(aim) or not valid(overlay) or not valid(tree) or call(overlay,"IsVisible")~=true or call(aim,"IsVisible")~=true then restore();return end
  if lease and addr(lease.aim)~=addr(aim) then if not restore() then return end end
  if lease then
   -- If the game or another system changes opacity, release rather than override.
   if call(aim,"GetRenderOpacity")~=0 then restore() end
   return
  end
  local ok,err=pcall(function()
   local opacity=call(aim,"GetRenderOpacity");if type(opacity)~="number" or opacity<=0 then return end
   local render=StaticFindObject("/Script/Engine.Default__KismetRenderingLibrary")
   local textureClass=StaticFindObject("/Script/Engine.Texture2D")
   local imageClass=StaticFindObject("/Script/UMG.Image")
   local p=folder.."../Textures/Reticles/"..themes[choice]..".png"
   assert(valid(render) and valid(textureClass) and valid(imageClass) and file(p),"Reticle assets/API missing")
   local tex=render:ImportFileAsTexture2D(hud,p)
   assert(valid(tex) and call(tex,"IsA",textureClass)==true,"Reticle PNG import failed")
   local icon=StaticConstructObject(imageClass,tree,0,0,0,nil,false,false,nil)
   assert(valid(icon),"Reticle image unavailable")
   lease={image=icon,aim=aim,opacity=opacity,texture=tex}
   icon:SetBrushFromTexture(tex,true);icon:SetRenderScale({X=size,Y=size});icon:SetVisibility(3)
   -- Native overlay inherits the game's hide/show state (HUD, menus and dialogue).
   local slot=overlay:AddChildToOverlay(icon)
   assert(valid(slot),"Native aiming overlay unavailable")
   slot:SetHorizontalAlignment(2);slot:SetVerticalAlignment(2)
   aim:SetRenderOpacity(0)
   assert(call(aim,"GetRenderOpacity")==0,"Native opacity readback failed")
   log("RETICLE "..themes[choice].." attached; no targeting changes")
  end)
  if not ok then restore();pause=true;log("RETICLE preview paused: "..tostring(err)) end
 end
 return self
end
return M
