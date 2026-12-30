-- Original Workshop F6 gallery, attached to the native player HUD.
-- No dependency on Lazy Builder or a copied UI. Only our own widgets are removed.
local M={}
local btn="/Game/Pal/Blueprint/UI/UserInterface/ESCMenu/WBP_MenuESC_Button_S.WBP_MenuESC_Button_S_C"
local event=btn..":BndEvt__WBP_MenuESC_Button_WBP_PalInvisibleButton_K2Node_ComponentBoundEvent_0_CommonButtonBaseClicked__DelegateSignature"
local function try(f,...)if type(f)~="function"then return end;local ok,v=pcall(f,...);if ok then return v end end
local function get(o,k)return try(function()return o[k]end)end
local function invoke(o,k,...)local a=table.pack(...);return pcall(function()return o[k](o,table.unpack(a,1,a.n))end)end
local function call(o,k,...)local ok,v=invoke(o,k,...);if ok then return v end end
local function valid(o)return call(o,"IsValid")==true end
local function addr(o)return valid(o)and call(o,"GetAddress")or nil end
local function same(a,b)return addr(a)~=nil and addr(a)==addr(b)end
local function need(o,k,...)local ok,v=invoke(o,k,...);assert(ok,k..": "..tostring(v));return v end
local function readFile(p)local f=io.open(p,"rb");if f then f:close();return true end end
local function find(p)return try(StaticFindObject,p)end
local function hud()
 local h=try(require,"UEHelpers");local pc=h and try(h.GetPlayerController)
 if not valid(pc)or(call(pc,"IsLocalPlayerController")~=true and call(pc,"IsLocalController")~=true)or call(pc,"HasAuthority")~=true then return end
 local pawn=call(pc,"K2_GetPawn");if not valid(pawn)then return end
 local mode=call(pc,"GetNetMode")
 if mode~=0 and mode~="Standalone"and mode~="NM_Standalone"and call(find("/Script/Engine.Default__KismetSystemLibrary"),"IsStandalone",pawn)~=true then return end
 local matches={}
 for _,w in ipairs(try(FindAllOf,"WBP_PlayerUI_C")or{})do
  if valid(w)and same(call(w,"GetOwningPlayer"),pc)and call(w,"IsVisible")==true then matches[#matches+1]=w end
 end
 if #matches==1 then return matches[1],pc end
end
local function widget(tree,cls)local c=find("/Script/UMG."..cls);assert(valid(c),cls.." missing");local w=StaticConstructObject(c,tree,0,0,0,nil,false,false,nil);assert(valid(w),cls.." creation failed");return w end
local function label(w,s)need(w,"SetText",FText(s))end
local function color(r,g,b,a)return {R=r,G=g,B=b,A=a or 1}end
local function at(page,w,x,y,width,height,absolute)
 local slot=need(page,"AddChildToCanvas",w);assert(valid(slot),"Canvas slot unavailable")
 local a=absolute and 0 or .5
 need(slot,"SetAnchors",{Minimum={X=a,Y=a},Maximum={X=a,Y=a}})
 need(slot,"SetAlignment",{X=0,Y=0});need(slot,"SetPosition",{X=x,Y=y});need(slot,"SetSize",{X=width,Y=height})
 return slot
end
local function rootPanel(h,tree)
 local root=get(tree,"RootWidget")or call(h,"GetRootWidget")
 local canvas=find("/Script/UMG.CanvasPanel");local overlay=find("/Script/UMG.Overlay")
 if valid(root)and(call(root,"IsA",canvas)==true or call(root,"IsA",overlay)==true)then return root end
 -- Prefer a native full-screen canvas, not an arbitrary nested button panel.
 local direct=get(h,"CanvasPanel_0")
 if valid(direct)and call(direct,"IsA",canvas)==true then return direct end
end
local function mount(parent,panel)
 local slot
 if call(parent,"IsA",find("/Script/UMG.CanvasPanel"))==true then
  slot=need(parent,"AddChildToCanvas",panel);assert(valid(slot))
  need(slot,"SetAnchors",{Minimum={X=0,Y=0},Maximum={X=1,Y=1}});need(slot,"SetOffsets",{Left=0,Top=0,Right=0,Bottom=0});need(slot,"SetZOrder",900)
 else
  slot=need(parent,"AddChildToOverlay",panel);assert(valid(slot));need(slot,"SetHorizontalAlignment",0);need(slot,"SetVerticalAlignment",0)
 end
end
local function text(s,body,x,y,w,h)
 local t=widget(s.tree,"TextBlock");label(t,body);at(s.panel,t,x,y,w,h);need(t,"SetVisibility",3);return t
end
local function border(s,x,y,w,h,col)
 local b=widget(s.tree,"Border");need(b,"SetBrushColor",col);at(s.panel,b,x,y,w,h);need(b,"SetVisibility",3);return b
end
local function button(s,title,key,x,y,w,h)
 local b=need(s.lib,"Create",s.hud,s.buttonClass,s.pc);assert(valid(b),"native button unavailable")
 local t=get(b,"Text_Main");assert(valid(t),"native button label unavailable");label(t,title)
 at(s.panel,b,x,y,w,h);s.actions[addr(b)]=key;return b
end
local function buttonText(b,title)label(get(b,"Text_Main"),title)end
local function lineCorners(t)
 local a=math.rad(t.Yaw);local c,s=math.cos(a),math.sin(a)
 local wall=t.kind=="wall"or t.kind=="door"or t.kind=="window"
 local corners=wall and {{-200,0,0},{200,0,0},{200,0,325},{-200,0,325}}or{{-200,-200,0},{200,-200,0},{200,200,0},{-200,200,0}}
 local out={}
 for _,v in ipairs(corners)do out[#out+1]={X=t.X+c*v[1]-s*v[2],Y=t.Y+s*v[1]+c*v[2],Z=t.Z+v[3]}end
 return out
end
M.lineCorners=lineCorners
function M.install(mods,folder,engine,log)
 local projection=dofile(folder.."bbpv_builder_projection.lua")
 local self={};local s=nil;local opened=false;local page,material=1,1;local hook=false;local registered=false;local galleryError=false;local lastStatus=""
 local function say(x)log("F6 BUILDER UI "..x)end
 local function close()
  opened=false
  if not s then return end
  if valid(s.gallery)then call(s.gallery,"SetVisibility",1)end
  if valid(s.pc)then
   if s.look then call(s.pc,"SetIgnoreLookInput",false);s.look=nil end
   if s.move then call(s.pc,"SetIgnoreMoveInput",false);s.move=nil end
   if s.input then
    call(s.lib,"SetInputMode_GameOnly",s.pc,false);s.input=nil
    pcall(function()s.pc.bShowMouseCursor=s.cursor end)
   end
  end
 end
 local function hideLines()
  if s then for _,r in ipairs(s.lines or{})do call(r.w,"SetVisibility",1)end end
 end
 function self.cleanup()
  close();hideLines()
  if s and valid(s.rootPanel or s.panel)then call(s.rootPanel or s.panel,"RemoveFromParent")end
  s=nil;lastStatus="";engine.cleanup()
 end
 local function refresh()
  if not s then return end
  label(s.pageLabel,"Page "..page.." / "..math.ceil(#engine.catalog/6).."   |   "..engine.materials[material].name)
  for i,c in ipairs(s.cards)do
   local idx=(page-1)*6+i;local d=engine.catalog[idx]
   need(c.image,"SetVisibility",d and 3 or 1);need(c.button,"SetVisibility",d and 0 or 1)
   need(c.detail,"SetVisibility",d and 3 or 1)
   if d then
    buttonText(c.button,d.name);local count=engine.describe and engine.describe(idx,material)
    label(c.detail,d.desc..(count and (" · "..tostring(count).." pcs")or ""))
    s.actions[addr(c.button)]="choose:"..idx
    local texture=s.textures[idx]
    if not valid(texture)then
     local source=folder.."../BuilderPreviews/"..(d.preview or string.format("%02d",idx)..".png")
     if readFile(source)then texture=call(s.renderer,"ImportFileAsTexture2D",s.hud,source);if valid(texture)then s.textures[idx]=texture end end
    end
    if valid(texture)then call(c.image,"SetBrushFromTexture",texture,true)end
   else s.actions[addr(c.button)]=nil end
  end
 end
 local function make(h,pc)
  local tree=get(h,"WidgetTree");assert(valid(tree),"HUD widget tree unavailable")
  local parent=rootPanel(h,tree);assert(valid(parent),"HUD root is not a supported panel")
  local lib=find("/Script/UMG.Default__WidgetBlueprintLibrary");local clazz=find(btn)
  if not valid(clazz)then clazz=try(LoadAsset,btn)end
  assert(valid(lib)and valid(clazz),"native button class missing")
  local panel=widget(tree,"CanvasPanel")
  s={hud=h,pc=pc,tree=tree,panel=panel,rootPanel=panel,lib=lib,buttonClass=clazz,renderer=find("/Script/Engine.Default__KismetRenderingLibrary"),projection=find("/Script/UMG.Default__WidgetLayoutLibrary"),actions={},cards={},textures={},lines={}}
  mount(parent,panel);need(panel,"SetVisibility",4)
  -- Fullscreen root for status and click-through projected plan; gallery is separate child.
  s.status=text(s,"",-490,248,980,34);need(s.status,"SetVisibility",1)
  s.reason=text(s,"",-490,285,980,34);need(s.reason,"SetVisibility",1)
  s.gallery=widget(tree,"CanvasPanel");local gs=need(panel,"AddChildToCanvas",s.gallery);assert(valid(gs))
  need(gs,"SetAnchors",{Minimum={X=0,Y=0},Maximum={X=1,Y=1}});need(gs,"SetOffsets",{Left=0,Top=0,Right=0,Bottom=0});need(gs,"SetZOrder",900)
  need(s.gallery,"SetVisibility",1)
  local root=s.panel;s.panel=s.gallery
  border(s,-505,-335,1010,670,color(.025,.045,.065,.97))
  border(s,-505,-335,1010,5,color(.08,.72,.69,1))
  text(s,"WORKSHOP BUILDER",-475,-312,630,42)
  text(s,"Choose a plan  •  F7 pin  •  F7 confirm placement",-475,-269,950,34)
  s.pageLabel=text(s,"",-475,-228,390,35)
  button(s,"Wood","mat:1",-70,-230,130,38)
  button(s,"Stone","mat:2",65,-230,130,38)
  button(s,"Metal","mat:3",200,-230,130,38)
  button(s,"Close  F6","close",335,-230,140,38)
  for i=1,6 do
   local col=(i-1)%3;local row=math.floor((i-1)/3)
   local x=-475+col*320;local y=-179+row*213
   border(s,x,y,305,205,color(.055,.09,.12,1))
   local im=widget(tree,"Image");at(s.gallery,im,x+8,y+8,289,133);need(im,"SetVisibility",3)
   local b=button(s,"","",x+8,y+144,289,36)
   local detail=text(s,"",x+12,y+181,285,24);s.cards[i]={image=im,button=b,detail=detail}
  end
  button(s,"Previous","prev",-475,260,160,42);button(s,"Next","next",315,260,160,42)
  text(s,"F7 pin and inspect  |  F8 stop  |  free placement test",-300,266,610,34)
  s.panel=root
  refresh()
 end
 local function open()
  galleryError=false
  local h,pc=hud();if not valid(h)then say("Open skipped: enter standalone gameplay");return false end
  if get(pc,"bShowMouseCursor")~=false then say("Open skipped: close other game menus first");return false end
  if s and(not same(s.hud,h)or not same(s.pc,pc))then self.cleanup()end
  if not s then local ok,e=pcall(make,h,pc);if not ok then self.cleanup();say("Gallery unavailable: "..tostring(e));galleryError=true;return false end end
  s.cursor=false;s.input=true
  local ok,e=pcall(function()
   need(s.gallery,"SetVisibility",0)
   pc.bShowMouseCursor=true
   need(s.lib,"SetInputMode_GameAndUIEx",pc,s.cards[1].button,0,false,false)
   need(pc,"SetIgnoreMoveInput",true);s.move=true
   need(pc,"SetIgnoreLookInput",true);s.look=true
   refresh()
  end)
  if not ok then close();say("Input mode rejected: "..tostring(e));return false end
  opened=true;hideLines();say("Gallery open");return true
 end
 local function click(c)
  if not opened or not s then return end
  local obj=call(c,"get")or c;local k=s.actions[addr(obj)];if not k then return end
  local ok,e=pcall(function()
   if k=="close"then close()
   elseif k=="prev"then page=math.max(1,page-1);refresh()
   elseif k=="next"then page=math.min(math.ceil(#engine.catalog/6),page+1);refresh()
   elseif k:sub(1,4)=="mat:"then material=tonumber(k:sub(5));refresh()
   elseif k:sub(1,7)=="choose:"then
    local result,msg=engine.choose(tonumber(k:sub(8)),material)
    if result then close()else say(tostring(msg))end
   end
  end)
  if not ok then say("Click failed: "..tostring(e));close()end
 end
 local function project(world)
  local out={}
  if call(s.projection,"ProjectWorldLocationToWidgetPosition",s.pc,world,out,false)~=true then return end
  local x,y=out.X,out.Y
  if type(x)=="number"and type(y)=="number"and x==x and y==y and math.abs(x)<12000 and math.abs(y)<12000 then return {X=x,Y=y}end
 end
 local function wire(st)
  if not s or not valid(s.projection)or not st.preview or opened then hideLines();return end
  local used,created=0,0
  local cache={}
  local function screen(p)
   local k=projection.pointKey(p);if cache[k]==nil then cache[k]=project(p)or false end
   return cache[k]or nil
  end
  local segments=projection.segments(st.preview,256)
  for _,edge in ipairs(segments)do
   local a,b=screen(edge.a),screen(edge.b)
   if a and b then
    local dx,dy=b.X-a.X,b.Y-a.Y;local length=math.sqrt(dx*dx+dy*dy)
    if length>1 and length<5000 then
     local r=s.lines[used+1]
     if not r then
      -- Keep the old maximum of 256 projected widgets. Grow the reusable
      -- pool gradually (rather than create a full blueprint in one frame).
      if created>=32 then break end
      local w=widget(s.tree,"Border");local slot=at(s.panel,w,0,0,1,2,true)
      need(w,"SetRenderTransformPivot",{X=0,Y=.5})
      r={w=w,slot=slot};s.lines[used+1]=r;created=created+1
     end
     used=used+1
     local rgb=not st.valid and color(1,.19,.12,.86)or edge.kind=="window" and color(.40,.85,1,.95)or edge.kind=="door"and color(.98,.84,.38,.95)or color(.12,.95,.8,edge.detail and .45 or .86)
     local thick=edge.detail and 1 or 2
     call(r.w,"SetBrushColor",rgb);call(r.slot,"SetPosition",{X=a.X,Y=a.Y-thick/2});call(r.slot,"SetSize",{X=length,Y=thick})
     call(r.w,"SetRenderTransformAngle",math.deg(math.atan(dy,dx)));call(r.w,"SetVisibility",3)
    end
   end
  end
  for i=used+1,#s.lines do call(s.lines[i].w,"SetVisibility",1)end
 end
 local function binding(key,fn)
  if Key and Key[key]and type(RegisterKeyBind)=="function"then local ok,e=pcall(RegisterKeyBind,Key[key],function()ExecuteInGameThread(function()local success,err=pcall(fn);if not success then say("Key "..key.." failed: "..tostring(err));close();engine.cancel()end end)end);if not ok then say("Unable to bind "..key..": "..tostring(e))end;return ok end
 end
 local function key6()
  if opened then close();return end
  if engine.status().phase=="build"then say("Build active; F8 cancels queue");return end
  open()
 end
 function self.setup()
  if registered then return true end
  if readFile(mods.."LazyBuilder/Scripts/main.lua")then say("Existing LazyBuilder detected; Workshop F6 disabled to avoid conflict");registered=true;return false end
  if type(RegisterKeyBind)~="function"or not Key or not Key.F6 then return false end
  if not hook then
   try(LoadAsset,btn)
   if not valid(find(btn))then return false end
   local ok,e=pcall(RegisterHook,event,click);if not ok then say("Click hook unavailable: "..tostring(e));return false end
   hook=true
  end
  binding("F6",key6)
  binding("F7",function()if not opened then local p=engine.status().phase;if p=="aim"or p=="pinned"then engine.commit()end end end)
  binding("F8",function()if opened then close()end;if engine.status().phase~="idle"then engine.cancel();hideLines()end end)
  binding("LEFT_ARROW",function()if not opened then engine.rotate(-90)end end)
  binding("RIGHT_ARROW",function()if not opened then engine.rotate(90)end end)
  binding("UP_ARROW",function()if not opened then engine.raise(25)end end)
  binding("DOWN_ARROW",function()if not opened then engine.raise(-25)end end)
  registered=true;say("F6 gallery / F7 pin then confirm / F8 cancel registered");return true
 end
 function self.tick()
  if not s then return end
  if not valid(s.hud)or not valid(s.pc)or call(s.hud,"IsVisible")~=true then self.cleanup();return end
  if opened then
   if get(s.pc,"bShowMouseCursor")~=true then close()end
   return
  end
  local st=engine.status()
  if st.phase=="aim"or st.phase=="pinned"then engine.aimTick();st=engine.status()end
  if st.phase=="idle"and st.reason=="Choose a blueprint with F6"then call(s.status,"SetVisibility",1);call(s.reason,"SetVisibility",1);hideLines();return end
  local previewing=st.phase=="aim"or st.phase=="pinned"
  local msg=previewing and (engine.catalog[st.design].name.." · "..engine.materials[st.material].name.." · "..(st.size or "").." · "..(st.phase=="pinned"and "PINNED"or "AIM").." · "..st.done.."/"..st.total.." pieces")or st.reason
  if lastStatus~=msg then label(s.status,msg);lastStatus=msg end
  call(s.status,"SetVisibility",3)
  local instructions=st.phase=="aim"and (st.reason.." | F7 pin · arrows rotate/height") or st.phase=="pinned"and (st.reason.." | F8 cancel") or st.phase=="build"and "Remaining pieces outlined | F8 stops" or "F6 opens the catalogue"
  label(s.reason,instructions);call(s.reason,"SetVisibility",3)
  local ok,e=pcall(wire,st);if not ok then hideLines();if not galleryError then say("Screen-projected wireframe unavailable: "..tostring(e));galleryError=true end end
 end
 return self
end
return M
