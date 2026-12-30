local M={}
local esc="/Game/Pal/Blueprint/UI/UserInterface/ESCMenu/WBP_MenuESC.WBP_MenuESC_C"
local btn="/Game/Pal/Blueprint/UI/UserInterface/ESCMenu/WBP_MenuESC_Button_S.WBP_MenuESC_Button_S_C"
local event=btn..":BndEvt__WBP_MenuESC_Button_WBP_PalInvisibleButton_K2Node_ComponentBoundEvent_0_CommonButtonBaseClicked__DelegateSignature"
local function try(f,...) local ok,r=pcall(f,...);if ok then return r end end
local function get(o,k) if o then return try(function()return o[k] end) end end
local function call(o,k,...) local args=table.pack(...);return try(function()return o[k](o,table.unpack(args,1,args.n)) end) end
local function valid(o) return call(o,"IsValid")==true end
local function id(o) return valid(o) and call(o,"GetAddress") or nil end
local function invoke(o,k,...) assert(valid(o),"Invalid widget");return o[k](o,...) end
local function ctx(c) return call(c,"get") end
local function find(m,k)
 local direct=get(m,k);if valid(direct) then return direct end
 local tree=get(m,"WidgetTree");local q={get(tree,"RootWidget")};local seen={}
 for i=1,512 do
  local w=q[i];if not w then break end
  local a=id(w)
  if a and not seen[a] then
   seen[a]=true;if call(call(w,"GetFName"),"ToString")==k then return w end
   local n=call(w,"GetChildrenCount");if type(n)=="number" then for j=0,math.min(n,100)-1 do local ch=call(w,"GetChildAt",j);if valid(ch) then q[#q+1]=ch end end end
  end
 end
end
local function label(w,s) invoke(w,"SetText",FText(s)) end
local function buttonLabel(w,s) label(get(w,"Text_Main"),s) end
function M.install(bridge,diagnose,log,native,base,terminal,rock,dungeon,progression,qol,element,reticle,bag,archery,ranch,character,world,mods,independent,humans,equipment,palColors,doors,classic,wildForms,titleBg,phase2,buildings,blueprints,autoGear,tech)
 local states={};local ready=false
 local expLoop=try(function()
  local path=debug.getinfo(1,"S").source:gsub("^@",""):match("^(.*[/\\])")
  return dofile(path.."bbpv_expedition_loop.lua").new(log)
 end)
 if not expLoop then log("Expedition repeat module unavailable") end
 local function widget(class,tree)
  local c=StaticFindObject("/Script/UMG."..class);assert(valid(c))
  local o=StaticConstructObject(c,tree,0,0,0,nil,false,false,nil);assert(valid(o));return o
 end
 local function button(s,title)
  local lib=StaticFindObject("/Script/UMG.Default__WidgetBlueprintLibrary")
  local c=StaticFindObject(btn);assert(valid(c) and valid(lib))
  local w=invoke(lib,"Create",s.menu,c,invoke(s.menu,"GetOwningPlayer"));assert(valid(w));buttonLabel(w,title);return w
 end
 local function at(s,w,x,y,width,height)
  local slot=invoke(s.page,"AddChildToCanvas",w);assert(valid(slot))
  invoke(slot,"SetAnchors",{Minimum={X=.5,Y=.5},Maximum={X=.5,Y=.5}})
  invoke(slot,"SetPosition",{X=x,Y=y});invoke(slot,"SetAlignment",{X=0,Y=0});invoke(slot,"SetSize",{X=width,Y=height})
 end
 local function text(s,body,x,y,width,height)
  local w=widget("TextBlock",s.tree);label(w,body);at(s,w,x,y,width,height);return w
 end
 local function make(s,title,key,x,y,width,height)
  local w=button(s,title);at(s,w,x,y,width,height or 45);local a=id(w);assert(a);s.actions[a]=key;return w
 end
 local function close(s)
  if s.open then
   s.open=false;call(s.page,"SetVisibility",1)
   for _,r in ipairs(s.previous or {}) do if valid(r[1]) then call(r[1],"SetVisibility",r[2]) end end
   s.previous=nil
  end
 end
 local function dispose(s)
  close(s);for _,w in pairs({s.entry,s.page}) do if valid(w) then call(w,"RemoveFromParent") end end
 end
 local function boolean(x) return x=="true" and "ON" or x=="false" and "OFF" or "Unavailable" end
 local function rows(s)
  local d=bridge.status();local n=native.status()
  if s.tab=="equipment" then
   local e=equipment.status();local function action(k)return e.blocked and "" or "equip_"..k end
   return {
    {"Collection",e.blocked and "Old provider conflict" or e.theme,action("theme")},
    {"Nail-studded club",e.nailbat,action("nailbat")},
    {"Fantasy hatchet",e.vikingaxe,action("vikingaxe")},
    {"Fantasy pickaxe",e.dwarvenpick,action("dwarvenpick")},
    {"Fantasy bow",e.mantabow,action("mantabow")},
    {"Held bow visual (rigid)",e.bowheld,action("bowheld")},
    {"Restore all original models","Restore",action("original")},
    {"Enable default fantasy models","Designer / ON",action("defaults")}}
  elseif s.tab=="pal" then return {
   {"Element variants","Open settings","element"},
   {"Lucky & progression","Open settings","progress"},
   {"Classic Throwing",classic.status()=="OFF" and "OFF" or "ON","classic_toggle"},
   {"Sphere appearance","Open settings","spheres"},
   {"Pal diagnostics","Scan nearby variants","scan"},
   {"Ranch variety and XP","Open settings","palranch"},
   {"Progressive Pal loot","Open settings","loot"},
   {"New skill fruit sources",d.fruits.selected.." (restart)",d.fruits.available and "fruits_toggle" or ""}}
  elseif s.tab=="spheres" then return {
   {"Independent summon sphere",n.blocked and "FSS conflict" or n.tier,n.blocked and "" or "native_tier"},
   {"Custom summon sphere shell",n.custom,"native_shell"},
   {"Custom held capture sphere",n.capture,"native_capture"},
   {"Restore original spheres","Restore","native_reset"},
   {"Pal customization","Back","pal"}}
  elseif s.tab=="element" then local e=element.status();return {
   {"Species-wide type shuffle (optional)",d.elements.selected.." (restart)",d.elements.available and "elements_toggle" or ""},
   {"Automatic elemental colors",palColors.status().selected,"palcolors_toggle"},
   {"Patterned body fallback",palColors.fallbackStatus(),"palcolor_fallback"},
   {"Elemental wild forms",wildForms.status(),"wildforms_toggle"},
   {"Elemental spawn chance",wildForms.rateStatus(),"wildforms_rate"},
   {"Pal customization","Back","pal"}}
  elseif s.tab=="loot" then local status,available=bridge.allStatus();return {
   {"Progressive Pal loot (738 rows)",(d.drops.display or d.drops.selected),d.drops.available and "loot_toggle" or ""},
   {"Progressive merchants (5 shops)",d.merchant.selected.." (restart)",d.merchant.available and "merchant_toggle" or ""},
   {"World bonus loot (4 regions)",d.world.selected.." (restart)",d.world.available and "world_toggle" or ""},
   {"Ranch variety (55 species)",d.ranch.selected.." (restart)",d.ranch.available and "ranch_toggle" or ""},
   {"Tool schematic drops",d.tools.selected.." (restart)",d.tools.available and "tools_toggle" or ""},
   {"All 7 data experiments",status,available and "all_data_toggle" or ""},
   {"Live rows / startup changes","See each option",""},
   {"Pal customization","Back","pal"}}
  elseif s.tab=="progress" then return {
   {"Lucky Pal spawn rate",independent.status("rare"),"rare_next"},
   {"Lucky humans (new NPCs)",humans.status(),"humans_next"},
   {"Quality of life","Open settings","qol"},
   {"Auto-unlock Pal gear",autoGear.status(),"auto_gear_toggle"},
   {"Technology points","Open settings","tech"},
   {"Level cap diagnostics","Run read-only scan","progress_scan"},
   {"Skip mod caution",d.caution.selected,d.caution.available and "caution_toggle" or ""},
   {"Pal customization","Back","pal"}}
  elseif s.tab=="tech" then return {
   {"Technology reward rate",tech.status(),""},
   {"Multiplier 1x–5x","Apply slider selection","tech_apply"},
   {"Future level / travel / boss rewards","Native settings, where available",""},
   {"Existing point balance","Unchanged",""},
   {"Lucky & progression","Back","progress"}}
  elseif s.tab=="qol" then local q=qol.status();return {
   {"Installed provider",q.provider,""},
   {"Independent wear indicator",q.selected,q.available and "qol_toggle" or ""},
   {"Equipped item condition","Read condition","qol_scan"},
   {"Collection reticles","Open settings","reticle"},
   {"Inventory and archery","Open settings","inventory"},
   {"Character appearance","Open diagnostics","character"},
   {"Title backgrounds",titleBg.status(),"titlebg_next"},
   {"Lucky & progression","Back","progress"}}
  elseif s.tab=="reticle" then local a=reticle.status();return {
   {"Collection reticle",a.blocked and "Old provider conflict" or a.theme,a.blocked and "" or "reticle_next"},
   {"Size",a.size,"reticle_size"},
   {"Original reticle","Restore","reticle_original"},
   {"Runtime preview",a.paused and "Paused; select again" or "Experimental",""},
   {"Aiming behavior","Unchanged",""},
   {"Quality of life","Back","qol"}}
  elseif s.tab=="inventory" then local b=bag.status();local a=archery.status();return {
   {"Pouch weight bonus",b.blocked and "Old provider conflict" or b.mode,"bag_next"},
   {"Current pouch weight bonus",tostring(b.bonus) .. (b.bonus==0 and " (needs pouch)" or ""),""},
   {"Fire and poison arrows",a.selected,a.available and "archery_toggle" or ""},
   {"Arrow mappings","Scan loaded weapons","archery_scan"},
   {"Advanced arrows","Native support unchanged",""},
   {"Quality of life","Back","qol"}}
  elseif s.tab=="character" then return {
   {"Original character","Unchanged",""},
   {"Custom eye designs","Runtime research",""},
   {"New hairstyles","Mesh and animation research",""},
   {"Character meshes and materials","Run read-only scan","character_scan"},
   {"Quality of life","Back","qol"}}
  elseif s.tab=="palranch" then return {
   {"Ranch variety (55 species)",d.ranch.selected.." (restart)",d.ranch.available and "ranch_toggle" or ""},
   {"Ranch XP",ranch.status(),"ranch_xp"},
   {"Ranch assignments","Run scan","ranch_scan"},
   {"Pal customization","Back","pal"}}
  elseif s.tab=="ranch" then return {
   {"Ranch variety (55 species)",d.ranch.selected.." (restart)",d.ranch.available and "ranch_toggle" or ""},
   {"Ranch XP",ranch.status(),"ranch_xp"},
   {"Tool schematic drops",d.tools.selected.." (restart)",d.tools.available and "tools_toggle" or ""},
   {"Pal bed recovery multiplier",independent.status("beds"),"beds_next"},
   {"Base & Building","Back","base"}}
  elseif s.tab=="base" then return {
   {"Advanced building","Open settings","builder"},
   {"Radius 1x–5x","Apply slider selection","radius"},
   {"Base radius status",base.status(),""},
   {"Ranch, beds and tools","Open settings","ranch"},
   {"Automatic base doors","Open settings","doors"},
   {"Crusher recipes",d.crusher.selected.." (restart)",d.crusher.available and "crusher_toggle" or ""},
   {"Pal recovery & work","Open settings","base_recovery"},
   {"Base diagnostic","Read current sizes","base_scan"}}
  elseif s.tab=="builder" then return {
   {"Rapid build (10 stations)",(d.builder.display or d.builder.selected),d.builder.available and "builder_toggle" or ""},
   {"Free structures (safety repair)",(d.structures.display or d.structures.selected),d.structures.available and "structures_toggle" or ""},
   {"Building appearance","Open settings","building_looks"},
   {"Building blueprints","Press F6 in gameplay",""},
   {"Base & Building","Back","base"}}
  elseif s.tab=="building_looks" then local b=buildings.status();return {
   {"Stone & metal",b.mode=="Both" and "Selected" or "Select","build_looks_both"},
   {"All three collections (default)",b.mode=="All" and "Selected" or "Select","build_looks_all"},
   {"Timber & glass only",b.mode=="Wood" and "Selected" or "Select","build_looks_wood"},
   {"Stone only",b.mode=="Stone" and "Selected" or "Select","build_looks_stone"},
   {"Metal only",b.mode=="Metal" and "Selected" or "Select","build_looks_metal"},
   {"Restore original buildings",b.mode=="Original" and "Selected" or "Restore","build_looks_original"},
   {"Nearby replacements",b.waiting and "Waiting for world" or b.blocked and "Safety stop" or tostring(b.live).." / 16 | W "..tostring(b.wood or 0).." | S "..tostring(b.stone or 0).." | M "..tostring(b.metal or 0),""},
   {"Advanced building","Back","builder"}}
  elseif s.tab=="base_recovery" then return {
   {"Palbox revive timer",phase2.reviveStatus(),"revive_toggle"},
   {"Pal work speed (1–10x)",phase2.workStatus(),"work_toggle"},
   {"Pal bed recovery multiplier",independent.status("beds"),"beds_next"},
   {"Item weight (precise)",phase2.weightStatus(),"weight_toggle"},
   {"Title limits / gather max 5",phase2.titleStatus(),"title_limits"},
   {"Native fields diagnostic","Run read-only scan","phase2_scan"},
   {"Base & Building","Back","base"}}
  elseif s.tab=="doors" then local d=doors.status();return {
   {"Automatic opening",d.open,"doors_open"},
   {"Automatic closing",d.close,"doors_close"},
   {"Close delay",d.delay,"doors_delay"},
   {"Approached doors",tostring(d.observed),""},
   {"Base & Building","Back","base"}}
  elseif s.tab=="term" then local t=terminal.status();return {
   {"Current Palbox appearance",t.mode,""},
   {"Terminal preview","Show next to Palbox","terminal_preview"},
   {"Computer terminal (default)","Enable / all loaded","terminal_replace"},
   {"Original Palbox","Restore / save OFF","terminal_restore"},
   {"Display animation",terminal.flickerStatus(),"terminal_flicker"},
   {"Palbox diagnostic","Read target","terminal_scan"},
   {"Starting-area passage","Open controls","passage"}}
  elseif s.tab=="passage" then return {
   {"Remove starting-area rock group",rock.status(),"rock_toggle"},
   {"Trace aimed rock / under feet","Run collision trace","rock_trace"},
   {"Broad rock diagnostic","Scan nearby mesh objects","rock_scan"},
   {"Restore original passage","Restore","rock_restore"},
   {"Base Terminal","Back to terminal","term"}}
  elseif s.tab=="fast" then return {
   {"Fast expeditions",(d.fast.display or d.fast.selected),d.fast.available and "fast_toggle" or ""},
   {"Regular missions","6–18 mins",""},
   {"Hard missions","25 mins",""},
   {"New missions use current rows","Existing missions unchanged",""},
   {"Expeditions","Back","exp"}}
  elseif s.tab=="dungeon" then return {
   {"Current reset choice",dungeon.status(),""},
   {"5 minutes","Select","dungeon_5"},
   {"10 minutes","Select","dungeon_10"},
   {"Full time","Vanilla","dungeon_full"},
   {"Dungeon diagnostics","Run read-only scan","dungeon_scan"},
   {"Expeditions","Back","exp"}}
  elseif s.tab=="loop" then return {
   {"Repeat count",expLoop and expLoop.count() or "Unavailable",expLoop and "exp_loop_next" or ""},
   {"Loop status",expLoop and expLoop.status() or "Unavailable",""},
   {"Reward collection","Native expedition box",""},
   {"Stop repeating","Keep current mission",expLoop and "exp_loop_stop" or ""},
   {"Expeditions","Back","exp"}}
  else return {
   {"Expedition repeat","Open settings","loop"},
   {"Dungeon reset cooldown","Open settings","dungeon"},
   {"Fast expeditions","Open settings","fast"}}
  end
 end
 local function refresh(s,periodic)
  local r=rows(s)
  for i=1,8 do
   local x=r[i];local row=s.rows[i]
   if x then
    label(row.label,x[1]);buttonLabel(row.button,x[2]);s.actions[id(row.button)]=x[3]
    invoke(row.label,"SetVisibility",0)
    local active=x[3]~=""
    invoke(row.button,"SetVisibility",active and 0 or 1)
    label(row.value,x[2]);invoke(row.value,"SetVisibility",active and 1 or 4)
    if active then call(row.button,"SetIsEnabled",true) end
   else
    invoke(row.label,"SetVisibility",1);invoke(row.button,"SetVisibility",1);invoke(row.value,"SetVisibility",1);s.actions[id(row.button)]=""
   end
  end
  if valid(s.slider) then
   call(s.slider,"SetVisibility",(s.tab=="base" or s.tab=="tech") and 0 or 1)
   if not periodic then
    if s.tab=="tech" then call(s.slider,"SetStepSize",.25);call(s.slider,"SetValue",(tech.value()-1)/4)
    elseif s.tab=="base" then call(s.slider,"SetStepSize",.0625);call(s.slider,"SetValue",(base.value()-1)/4) end
   end
  end
  label(s.status,s.message or (s.tab=="base" and base.status()) or (s.tab=="base_recovery" and "Saved preferences | check applied status") or (s.tab=="ranch" and independent.status("beds")) or (s.tab=="progress" and autoGear.detail()) or (s.tab=="equipment" and "Selection auto-applies and saves | local runtime visuals" or "Workshop | independent gameplay preview"))
  label(s.section,({equipment="Equipment collections",pal="Pal customization",base="Base & Building",builder="Advanced building",building_looks="Building appearance",base_recovery="Pal recovery & work",term="Base & Building / Terminal",exp="Expeditions",loop="Expedition repeat",passage="Base & Building / Starting Passage",dungeon="Dungeon reset cooldown",doors="Automatic base doors",loot="Progressive Pal loot",merchant="Progressive merchants",progress="Lucky & progression",tech="Technology points",fast="Fast expeditions",qol="Quality of life",element="Element variants",reticle="Collection reticles",inventory="Inventory and archery",character="Character appearance",world="Progressive world loot",ranch="Ranch, beds and tools",palranch="Ranch variety and experience",spheres="Pal spheres",doors="Automatic base doors"})[s.tab])
 end
 local function onClick(c)
  local a=id(ctx(c));if not a then return end
  for _,s in pairs(states) do
   local k=s.actions[a]
   if k and k~="" then
    local ok,e=pcall(function()
     if k=="open" then
      if s.open then return end
      s.previous={}
      for _,w in ipairs({s.buttons,s.content}) do local old=invoke(w,"GetVisibility");assert(type(old)=="number");s.previous[#s.previous+1]={w,old} end
      s.open=true;invoke(s.buttons,"SetVisibility",1);invoke(s.content,"SetVisibility",1);invoke(s.page,"SetVisibility",0)
     elseif not s.open then return
     elseif k=="back" then close(s);return
     elseif k=="pal" or k=="base" or k=="exp" or k=="loop" or k=="term" or k=="passage" or k=="dungeon"  or k=="loot"  or k=="progress" or k=="fast" or k=="qol" or k=="element" or k=="reticle" or k=="inventory" or k=="character"  or k=="ranch" or k=="equipment" or k=="doors" or k=="palranch" or k=="spheres" or k=="builder" or k=="building_looks" or k=="base_recovery" or k=="tech" then s.tab=k;s.message=nil
     elseif k=="exp_loop_next" then local _,msg=expLoop.next();s.message=msg
     elseif k=="exp_loop_stop" then local _,msg=expLoop.stop();s.message=msg
     elseif k:sub(1,6)=="equip_" then local _,msg=equipment.action(k:sub(7));s.message=msg
     elseif k=="titlebg_next" then local _,msg=titleBg.next();s.message=msg
     elseif k=="reticle_next" then local _,msg=reticle.next();s.message=msg
     elseif k=="reticle_size" then local _,msg=reticle.scale();s.message=msg
     elseif k=="reticle_original" then local _,msg=reticle.original();s.message=msg
     elseif k=="bag_next" then local _,msg=bag.next();s.message=msg
     elseif k=="archery_toggle" then local _,msg=archery.toggle();s.message=msg
     elseif k=="archery_scan" then local _,msg=archery.scan();s.message=msg
     elseif k=="character_scan" then local _,msg=character.scan();s.message=msg
     elseif k=="world_toggle" then local _,msg=world.toggle();s.message=msg
     elseif k=="humans_next" then local _,msg=humans.next();s.message=msg
     elseif k=="rare_next" then local _,msg=independent.next("rare");s.message=msg
     elseif k=="beds_next" then local ok2,msg=independent.next("beds");s.message=not ok2 and msg or nil
     elseif k=="ranch_xp" then local _,msg=ranch.next();s.message=msg
     elseif k=="auto_gear_toggle" then local ok,msg=autoGear.toggle();s.message=ok and ("Auto-unlock Pal gear: "..msg) or msg
     elseif k=="classic_toggle" then local ok,msg=classic.toggle();s.message=ok and ("Classic Throwing: "..(classic.status()=="OFF" and "OFF" or "ON")) or msg
     elseif k=="native_capture" then local _,msg=native.toggleCapture();s.message=msg
     elseif k=="native_shell" then local _,msg=native.toggleShell();s.message=msg
     elseif k=="palcolor_fallback" then local _,msg=palColors.toggleFallback();s.message=msg
     elseif k=="ranch_scan" then local _,msg=ranch.scan();s.message=msg
     elseif k=="element_next" then local _,msg=element.next();s.message=msg
     elseif k=="wildforms_rate" then local _,msg=wildForms.nextRate();s.message=msg
     elseif k=="wildforms_toggle" then local _,msg=wildForms.toggle();s.message=msg
     elseif k=="palcolors_toggle" then local _,msg=palColors.toggle();s.message=msg
     elseif k=="element_apply" then local _,msg=element.apply(false);s.message=msg
     elseif k=="element_random" then local _,msg=element.apply(true);s.message=msg
     elseif k=="element_restore" then local _,msg=element.restore();s.message=msg
     elseif k=="qol_toggle" then local _,msg=qol.toggle();s.message=msg
     elseif k=="qol_scan" then local _,msg=qol.scan();s.message=msg
     elseif k=="progress_scan" then local _,msg=progression.scan();s.message=msg
     elseif k=="scan" then local n=palColors.scanNearby();diagnose();s.message="Nearby variant groups: "..n.." (UE4SS.log)"
     elseif k=="native_tier" then local _,msg=native.next();s.message=msg
     elseif k=="native_reset" then local _,msg=native.reset();s.message=msg
     elseif k=="revive_toggle" then local ok2,msg=phase2.reviveToggle();s.message=not ok2 and msg or nil
     elseif k=="title_limits" then local _,msg=phase2.titleToggle();s.message=msg
     elseif k=="phase2_scan" then local _,msg=phase2.scan();s.message=msg
     elseif k=="work_toggle" then local ok2,msg=phase2.workToggle();s.message=not ok2 and msg or nil
     elseif k=="weight_toggle" then local ok2,msg=phase2.weightToggle();s.message=not ok2 and msg or nil
     elseif k=="tech_apply" then
      local v=valid(s.slider) and call(s.slider,"GetValue") or nil
      local wanted=type(v)=="number" and math.floor(1+4*v+.5) or tech.value()%5+1
      local _,msg=tech.select(wanted);s.message=msg
     elseif k=="radius" then local v=valid(s.slider) and call(s.slider,"GetValue") or nil;if type(v)=="number" then v=1+4*v else v=base.value()+.25;if v>5 then v=1 end end;local ok2,msg=base.plan(v);s.message=not ok2 and msg or nil
     elseif k=="doors_open" or k=="doors_close" or k=="doors_delay" then local _,msg=doors.toggle(k:sub(7));s.message=msg
     elseif k=="base_scan" then base.scan();s.message="Base evidence written to UE4SS.log"
     elseif k:sub(1,12)=="build_looks_" then
      local mode=({wood="Wood",stone="Stone",metal="Metal",both="Both",all="All",original="Original"})[k:sub(13)]
      local _,msg=buildings.select(mode);s.message=msg
     elseif k=="terminal_preview" then local _,msg=terminal.setMode("Preview");s.message=msg
     elseif k=="terminal_replace" then local _,msg=terminal.setMode("Replacement test");s.message=msg
     elseif k=="terminal_restore" then local _,msg=terminal.setMode("Original");s.message=msg
     elseif k=="terminal_flicker" then local ok2,msg=terminal.toggleFlicker();s.message=not ok2 and msg or nil
     elseif k=="terminal_scan" then local _,msg=terminal.scan();s.message=msg
     elseif k=="rock_scan" then local _,msg=rock.scan();s.message=msg
     elseif k=="rock_trace" then local _,msg=rock.trace();s.message=msg
     elseif k=="rock_toggle" then local _,msg=rock.toggle();s.message=msg
     elseif k=="rock_restore" then local _,msg=rock.restore();s.message=msg
     elseif k=="dungeon_5" then local _,msg=dungeon.select(300);s.message=msg
     elseif k=="dungeon_10" then local _,msg=dungeon.select(600);s.message=msg
     elseif k=="dungeon_full" then local _,msg=dungeon.select(0);s.message=msg
     elseif k=="dungeon_scan" then local _,msg=dungeon.scan();s.message=msg
     else local ok2,msg=bridge.action(k);s.message=(ok2 and "" or "Not changed: ")..msg;log(s.message) end
     refresh(s)
    end)
    if not ok then close(s);log("Hub action failed: "..tostring(e)) end
    return
   end
  end
 end
 local function inject(menu)
  for a,s in pairs(states) do if not valid(s.menu) then dispose(s);states[a]=nil end end
  local a=id(menu);if not a or states[a] then return end
  if not ready then RegisterHook(event,onClick);ready=true end
  local s={menu=menu,tree=get(menu,"WidgetTree"),buttons=find(menu,"Canvas_Buttons"),content=find(menu,"Canvas_Content"),actions={},rows={},tab="pal"}
  local root,col=find(menu,"CanvasPanel_0"),find(menu,"VerticalBox_148")
  assert(valid(s.tree) and valid(root) and valid(col) and valid(s.buttons) and valid(s.content),"ESC layout not recognized")
  states[a]=s;s.page=widget("CanvasPanel",s.tree);invoke(s.page,"SetVisibility",1)
  local slot=invoke(root,"AddChildToCanvas",s.page);assert(valid(slot))
  invoke(slot,"SetAnchors",{Minimum={X=0,Y=0},Maximum={X=1,Y=1}});invoke(slot,"SetOffsets",{Left=0,Top=0,Right=0,Bottom=0});invoke(slot,"SetZOrder",56)
  text(s,"Bitsbb01 Workshop",-470,-305,940,40)
  make(s,"Pal customization","pal",-470,-250,181);make(s,"Base & Building","base",-280,-250,181);make(s,"Base Terminal","term",-90,-250,181);make(s,"Expeditions","exp",100,-250,181);make(s,"Equipment","equipment",290,-250,180)
  s.section=text(s,"Pal customization",-470,-190,940,36)
  for i=1,8 do local y=-145+(i-1)*42;s.rows[i]={label=text(s,"",-470,y,420,40),button=make(s,"","row"..i,-15,y,475,40),value=text(s,"",-15,y,475,40)} end
  local okSlider=pcall(function()
   local w=widget("Slider",s.tree);invoke(w,"SetValue",(base.value()-1)/4);call(w,"SetStepSize",.0625);at(s,w,-245,-145+42,220,40);invoke(w,"SetVisibility",1);s.slider=w
  end)
  if not okSlider then log("Radius slider unavailable; quarter-step button fallback") end
  s.status=text(s,"",-470,195,940,42);make(s,"Back","back",-470,244,940)
  s.entry=button(s,"Bitsbb01 Workshop");local es=invoke(col,"AddChildToVerticalBox",s.entry);assert(valid(es));s.actions[id(s.entry)]="open"
  refresh(s);log("Workshop entry added")
 end
 ExecuteInGameThread(function()
  local ok,e=pcall(function()
   LoadAsset(btn);LoadAsset(esc)
   RegisterHook(esc..":Construct",function(c)local menu=ctx(c);local success,err=pcall(inject,menu);if not success then local a=id(menu);if a and states[a] then dispose(states[a]);states[a]=nil end;log("Workshop injection failed: "..tostring(err)) end end)
   RegisterHook(esc..":Destruct",function(c)local a=id(ctx(c));if a and states[a] then dispose(states[a]);states[a]=nil end end)
  end)
  if not ok then log("Workshop native menu unavailable: "..tostring(e)) end
  if expLoop and type(RegisterLoadMapPreHook)=="function" then RegisterLoadMapPreHook(expLoop.cleanup) end
  if type(LoopInGameThreadWithDelay)=="function" then
   LoopInGameThreadWithDelay(1200,function()
    if expLoop then local ok,e=pcall(expLoop.tick); if not ok then expLoop.stop();log("Expedition loop stopped: "..tostring(e))end end
    for _,s in pairs(states) do if s.open and valid(s.menu) and (s.tab=="equipment" or s.tab=="base" or s.tab=="ranch" or s.tab=="base_recovery" or s.tab=="term" or s.tab=="building_looks" or s.tab=="tech" or s.tab=="loot" or s.tab=="builder" or s.tab=="fast" or s.tab=="loop") then pcall(refresh,s,true) end end
   end)
  end
 end)
end
return M
