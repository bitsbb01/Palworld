-- Bitsbb01PalVariants v0.1: read-only evidence collection, no gameplay writes.
local function log(s) print("[Bitsbb01PalVariants] "..s.."\n") end
local function attempt(f,...) if type(f)~="function" then return nil end;local ok,r=pcall(f,...); if ok then return r end end
local function get(o,k) if o~=nil then return attempt(function() return o[k] end) end end
local function call(o,k,...) local f=get(o,k);if f~=nil then return attempt(function(...) return f(o,...) end,...) end end
local function valid(o) return call(o,"IsValid")==true end
local function name(o) if valid(o) then return call(o,"GetFullName") or "?" end;return "?" end
local function str(o) if o==nil then return "?" end; return call(o,"ToString") or tostring(o) end
local targets={BP_PinkCat_C=true,BP_SheepBall_C=true,BP_ColorfulBird_C=true,BP_Kitsunebi_C=true,BP_Carbunclo_C=true}
local function actor(o) return targets[name(o):match("^(%S+) ")]==true end
local function material(m)
 local seen={}
 for depth=1,5 do
  local path=name(m);if path=="?" or seen[path] then break end;seen[path]=true
  log("  MATERIAL "..path)
  for _,key in ipairs({"VectorParameterValues","TextureParameterValues","ScalarParameterValues"}) do
   local arr=get(m,key);local n=0
   if arr~=nil then call(arr,"ForEach",function(_,el)
    n=n+1;if n>48 then return true end
    local e=call(el,"get");local info=get(e,"ParameterInfo")
    local p=str(get(info,"Name"))
    if p~="?" then
     local v=get(e,"ParameterValue")
     local value=key=="TextureParameterValues" and name(v) or key=="VectorParameterValues" and table.concat({str(get(v,"R")),str(get(v,"G")),str(get(v,"B")),str(get(v,"A"))},",") or str(v)
     log("    "..key.." "..p.." = "..value)
    end
    return false
   end) end
  end
  m=get(m,"Parent")
 end
end
local scanCount=0
local function scan()
 scanCount=scanCount+1
 local rows=attempt(FindAllOf,"SkeletalMeshComponent") or {}
 local seen={};local found=0
 for _,c in ipairs(rows) do
  if valid(c) then
   local o=call(c,"GetOwner")
   if actor(o) then
    local cls=name(o):match("^(%S+) ")
    if not seen[cls] then
     seen[cls]=true;found=found+1
     local mesh=call(c,"GetSkeletalMeshAsset") or get(c,"SkeletalMesh")
     log("PAL "..cls.." mesh="..name(mesh))
     for _,k in ipairs({"Controller","CharacterParameterComponent","StaticCharacterParameterComponent","IndividualCharacterParameter","Mesh"}) do
      log("  property "..k.." = "..name(get(o,k)))
     end
     local count=call(c,"GetNumMaterials")
     if type(count)=="number" and count>=0 and count<=32 then
      for i=0,count-1 do log("  SLOT "..i);material(call(c,"GetMaterial",i)) end
     end
    end
   end
  end
 end
 log("SCAN "..scanCount.." target species="..found.." (read only)")
 return found
end
local hookPaths={
 "/Script/Pal.PalCharacterParameterComponent:OnInitialize_AfterSetIndividualParameter",
 "/Script/Pal.PalIndividualCharacterParameter:OnRep_SaveParameter",
 "/Game/Pal/Blueprint/Controller/Monster/BP_MonsterAIController_Wild.BP_MonsterAIController_Wild_C:Set Spawnd Info"
}
local hooked,counts={},{}
local function hooks()
 for _,path in ipairs(hookPaths) do
  if not hooked[path] and valid(attempt(StaticFindObject,path)) then
   local ok=pcall(RegisterHook,path,function(ctx)
    local n=(counts[path] or 0)+1;counts[path]=n
    if n<=8 then
     local object=call(ctx,"get")
     log("EVENT "..path.." #"..n.." context="..name(object))
    end
   end)
   if ok then hooked[path]=true;log("HOOK ready "..path) end
  end
 end
end
local ticks,successful=0,0
local function tick()
 ticks=ticks+1;hooks()
 -- Bound expensive searches; no persistent engine object references.
 if ticks<=20 and successful<2 then if scan()>0 then successful=successful+1 end end
end
if type(LoopInGameThreadWithDelay)=="function" then
 local ok=pcall(LoopInGameThreadWithDelay,15000,tick)
 if not ok then log("Automatic scan registration failed") end
else log("LoopInGameThreadWithDelay unavailable") end
if type(RegisterConsoleCommandHandler)=="function" and type(ExecuteInGameThread)=="function" then
 pcall(RegisterConsoleCommandHandler,"bitsvariants_scan",function() ExecuteInGameThread(function()hooks();scan() end);return true end)
end
log("Workshop diagnostic subsystem active.")

-- Native Workshop menu; terminal installation isolated from existing systems.
do
 local src=debug.getinfo(1,"S").source
 local folder=type(src)=="string" and src:sub(1,1)=="@" and src:sub(2):match("^(.*[/\\])")
 local mods=folder and folder:match("^(.*[/\\])Bitsbb01PalVariants[/\\]Scripts[/\\]$")
 if mods and type(ExecuteInGameThread)=="function" then
  local ok,err=pcall(function()
   package.path=folder.."?.lua;"..package.path
   local caution=dofile(folder.."bbpv_caution.lua").new(mods,folder,log)
   caution.install()
   if type(LoopInGameThreadWithDelay)=="function" then LoopInGameThreadWithDelay(500,caution.poll) end
   local titleOK,titleBg=pcall(function()return dofile(folder.."bbpv_title_background.lua").new(folder,log) end)
   if not titleOK then log("TITLE BG module unavailable: "..tostring(titleBg));titleBg={status=function()return "Unavailable"end,next=function()return false,"Title background unavailable"end,install=function()end,poll=function()end} end
   titleBg.install()
   if type(LoopInGameThreadWithDelay)=="function" then LoopInGameThreadWithDelay(1500,titleBg.poll) end
   local manifest=dofile(folder.."bbpv_workshop_manifest.lua")
   local data=dofile(folder.."bbpv_workshop_data.lua")
   local gates={}
   for key,name in pairs({loot="Bitsbb01ProgressiveLoot",merchant="Bitsbb01ProgressiveMerchants",fast="Bitsbb01FastExpeditions",world="Bitsbb01WorldLoot",tools="Bitsbb01ToolBlueprints",ranch="Bitsbb01RanchVariety",elements="Bitsbb01ElementShuffle",fruits="Bitsbb01SkillFruits",crusher="Bitsbb01CrusherRecipes",builder="Bitsbb01RapidConstruction",structures="Bitsbb01FreeStructures"}) do
    gates[key]=data.new(mods.."PalSchema/mods/"..name.."/",manifest[name],log)
   end
   local liveData=dofile(folder.."bbpv_live_data.lua")
   local plans=dofile(folder.."bbpv_live_data_plan.lua")
   local live={}
   for key,plan in pairs(plans) do
    local g=liveData.new(key,plan,gates[key],folder,log)
    gates[key]=g;live[#live+1]=g
   end
   gates.structures=liveData.retire(gates.structures,log)
   if type(LoopInGameThreadWithDelay)=="function" then
    LoopInGameThreadWithDelay(5000,function()for _,g in ipairs(live)do local ok,err=pcall(g.tick);if not ok then log("LIVE DATA error: "..tostring(err))end end end)
   end
   if type(RegisterLoadMapPreHook)=="function" then RegisterLoadMapPreHook(function()for _,g in ipairs(live)do pcall(g.cleanup)end end)end
   local phase2=dofile(folder.."bbpv_phase2.lua").new(folder,log)
   local wOK,wErr=pcall(function()
    if not phase2.titleActive() and not phase2.workActive() then return end
    local worldLimits=dofile(folder.."bbpv_world_limits.lua").new(log,phase2)
    worldLimits.install()
    if type(LoopInGameThreadWithDelay)=="function" then LoopInGameThreadWithDelay(1500,worldLimits.install) end
   end)
   if not wOK then log("World limits unavailable: "..tostring(wErr)) end
   local dOK,doors=pcall(function()return dofile(folder.."bbpv_doors.lua").new(folder,log) end)
   if not dOK then
    log("Door module unavailable: "..tostring(doors))
    doors={status=function()return {open="Unavailable",close="Unavailable",delay="Unavailable",observed=0}end,toggle=function()return false,"Door module unavailable"end,tick=function()end,cleanup=function()end}
   end
   if type(LoopInGameThreadWithDelay)=="function" then LoopInGameThreadWithDelay(200,doors.tick) end
   if type(RegisterLoadMapPreHook)=="function" then RegisterLoadMapPreHook(function()if doors.disarm then doors.disarm()else doors.cleanup()end end) end
   local tech=dofile(folder.."bbpv_tech_points.lua").new(folder,log)
   if type(LoopInGameThreadWithDelay)=="function" then LoopInGameThreadWithDelay(3000,tech.tick)end
   if type(RegisterLoadMapPreHook)=="function" then RegisterLoadMapPreHook(tech.cleanup)end
   local mineOK,mineOrder=pcall(function()return dofile(folder.."bbpv_mine_order.lua").new(log)end)
   if mineOK then
    if type(LoopInGameThreadWithDelay)=="function" then LoopInGameThreadWithDelay(3000,mineOrder.tick)end
    if type(RegisterLoadMapPreHook)=="function" then RegisterLoadMapPreHook(mineOrder.reset)end
   else log("MINE order module unavailable: "..tostring(mineOrder))end
   local progression=dofile(folder.."bbpv_progression.lua").new(log)
   local qol=dofile(folder.."bbpv_qol.lua").new(mods,folder,log)
   local element=dofile(folder.."bbpv_element_preview.lua").new(mods,folder,log)
   local palColors=dofile(folder.."bbpv_pal_colors.lua").new(folder,gates.elements,log)
   local wildForms=dofile(folder.."bbpv_wild_forms.lua").new(folder,gates.elements,log)
   if type(LoopInGameThreadWithDelay)=="function" then LoopInGameThreadWithDelay(5000,wildForms.tick) end
   if type(RegisterLoadMapPreHook)=="function" then RegisterLoadMapPreHook(wildForms.cleanup) end
   local reticle=dofile(folder.."bbpv_reticle.lua").new(mods,folder,log)
   local bag=dofile(folder.."bbpv_bag.lua").new(mods,folder,log)
   local archery=dofile(folder.."bbpv_archery.lua").new(mods,log)
   local ranch=dofile(folder.."bbpv_ranch.lua").new(mods,log,folder)
   local classic=dofile(folder.."bbpv_classic_throw.lua").new(folder,log);classic.install()
   if type(LoopInGameThreadWithDelay)=="function" then LoopInGameThreadWithDelay(500,ranch.tick);LoopInGameThreadWithDelay(1000,classic.tick) end
   if type(RegisterLoadMapPreHook)=="function" then RegisterLoadMapPreHook(ranch.cleanup);RegisterLoadMapPreHook(classic.mapCleanup) end
   local gearOK,autoGear=pcall(function()return dofile(folder.."bbpv_gear_autounlock.lua").new(folder,log)end)
   if not gearOK then
    log("AUTO PAL GEAR unavailable: "..tostring(autoGear))
    autoGear={status=function()return "Unavailable"end,detail=function()return "Module unavailable"end,toggle=function()return false,"Unavailable"end,tick=function()end,cleanup=function()end}
   end
   if type(LoopInGameThreadWithDelay)=="function" then LoopInGameThreadWithDelay(5000,autoGear.tick)end
   if type(RegisterLoadMapPreHook)=="function" then RegisterLoadMapPreHook(autoGear.cleanup)end
   local character=dofile(folder.."bbpv_character_cosmetics.lua").new(log)
   local world=gates.world
   local independent=dofile(folder.."bbpv_independent.lua").new(folder,log)
   local humans=dofile(folder.."bbpv_lucky_humans.lua").new(folder,log)
   humans.install()
   local bridge=dofile(folder.."bbpv_settings_bridge.lua").new(gates,caution)
   local native=dofile(folder.."bbpv_native_spheres.lua").new(mods,folder,log)
   classic.setAppearance(native.paintClassic)
   local base=dofile(folder.."bbpv_base_radius.lua").new(folder,log)
   if type(LoopInGameThreadWithDelay)=="function" then LoopInGameThreadWithDelay(2500,base.tick);LoopInGameThreadWithDelay(3000,phase2.tick) end
   if type(RegisterLoadMapPreHook)=="function" then RegisterLoadMapPreHook(function()base.cleanup();phase2.cleanup()end) end
   local terminalModule=dofile(folder.."bbpv_terminal_controller.lua")
   local terminal=terminalModule.new(folder,log)
   local buildingOK,buildings=pcall(function()return dofile(folder.."bbpv_building_appearance.lua").new(folder,log) end)
   if not buildingOK then
    log("Building appearance unavailable: "..tostring(buildings))
    buildings={status=function()return {mode="Unavailable",live=0,pending=0,failed=0,message="Building appearance unavailable"}end,select=function()return false,"Building appearance unavailable"end,tick=function()end,cleanup=function()end}
   end
   if type(LoopInGameThreadWithDelay)=="function" then LoopInGameThreadWithDelay(2000,buildings.tick) end
   if type(RegisterLoadMapPreHook)=="function" then RegisterLoadMapPreHook(buildings.cleanup) end
   -- Standalone F6 builder: separate native HUD catalogue, no ESC submenu.
   local blueprintOK,blueprints=pcall(function()return dofile(folder.."bbpv_builder_runtime.lua").new(folder,log)end)
   if blueprintOK then
    local uiOK,builderUI=pcall(function()return dofile(folder.."bbpv_builder_menu.lua").install(mods,folder,blueprints,log)end)
    if uiOK then
     pcall(builderUI.setup)
     if type(LoopInGameThreadWithDelay)=="function" then
      LoopInGameThreadWithDelay(2000,function()local ok,e=pcall(builderUI.setup);if not ok then log("F6 setup unavailable: "..tostring(e))end end)
      LoopInGameThreadWithDelay(500,function()local ok,e=pcall(builderUI.tick);if not ok then builderUI.cleanup();log("F6 BUILDER UI stopped: "..tostring(e))end end)
      LoopInGameThreadWithDelay(1000,function()local ok,e=pcall(blueprints.tick);if not ok then blueprints.cancel();log("F6 BUILDER stopped: "..tostring(e))end end)
     end
     if type(RegisterLoadMapPreHook)=="function" then RegisterLoadMapPreHook(builderUI.cleanup)end
    else log("F6 builder UI unavailable: "..tostring(builderUI))end
   else log("F6 builder runtime unavailable: "..tostring(blueprints))end
   local rock=dofile(folder.."bbpv_starter_rock.lua").new(folder,log)
   local dungeon=dofile(folder.."bbpv_dungeon_reset.lua").new(folder,log)
   local eqOK,equipment=pcall(function()return dofile(folder.."bbpv_equipment.lua").new(mods,folder,log) end)
   if not eqOK then
    log("Equipment module unavailable: "..tostring(equipment))
    equipment={status=function()return {blocked=true,theme="Unavailable",nailbat="Unavailable",vikingaxe="Unavailable",dwarvenpick="Unavailable",mantabow="Unavailable",bowheld="Unavailable"}end,action=function()return false,"Equipment unavailable"end,tick=function()end,cleanup=function()end}
   end
   if type(LoopInGameThreadWithDelay)=="function" then LoopInGameThreadWithDelay(1500,equipment.tick) end
   if type(RegisterLoadMapPreHook)=="function" then RegisterLoadMapPreHook(equipment.cleanup) end
   local function fullScan()
    scan()
    local ok,err=pcall(function()dofile(folder.."bbpv_variant_gear.lua").scan(folder,log)end)
    if not ok then log("VARIANT GEAR scan unavailable: "..tostring(err))end
   end
   dofile(folder.."bbpv_hub_menu.lua").install(bridge,fullScan,log,native,base,terminal,rock,dungeon,progression,qol,element,reticle,bag,archery,ranch,character,world,mods,independent,humans,equipment,palColors,doors,classic,wildForms,titleBg,phase2,buildings,blueprints,autoGear,tech)
   if type(LoopInGameThreadWithDelay)=="function" then LoopInGameThreadWithDelay(15000,dungeon.hooks);LoopInGameThreadWithDelay(4000,dungeon.tick) end
   if type(LoopInGameThreadWithDelay)=="function" then LoopInGameThreadWithDelay(1000,qol.tick) end
   if type(RegisterLoadMapPreHook)=="function" then RegisterLoadMapPreHook(dungeon.cleanup);RegisterLoadMapPreHook(qol.cleanup);RegisterLoadMapPreHook(element.restore) end
   if type(RegisterLoadMapPreHook)=="function" then RegisterLoadMapPreHook(rock.cleanup) end
   if type(LoopInGameThreadWithDelay)=="function" then LoopInGameThreadWithDelay(4000,rock.tick) end
   if type(LoopInGameThreadWithDelay)=="function" then LoopInGameThreadWithDelay(1500,terminal.tick);LoopInGameThreadWithDelay(1000,function()local ok,e=pcall(terminal.animate);if not ok then log("TERMINAL animation error: "..tostring(e))end end) end
   if type(RegisterLoadMapPreHook)=="function" then RegisterLoadMapPreHook(terminal.cleanup) end
   if type(LoopInGameThreadWithDelay)=="function" then LoopInGameThreadWithDelay(500,reticle.tick);LoopInGameThreadWithDelay(2000,bag.tick) end
   if type(RegisterLoadMapPreHook)=="function" then RegisterLoadMapPreHook(reticle.cleanup);RegisterLoadMapPreHook(bag.cleanup) end
   if type(LoopInGameThreadWithDelay)=="function" then LoopInGameThreadWithDelay(3000,independent.tick);LoopInGameThreadWithDelay(5500,palColors.tick);LoopInGameThreadWithDelay(500,palColors.previewTick) end
   if type(RegisterLoadMapPreHook)=="function" then RegisterLoadMapPreHook(independent.disarm);RegisterLoadMapPreHook(humans.cleanup);RegisterLoadMapPreHook(palColors.cleanup) end
   log("v0.7.12 Workshop ready; mod caution skip and starter passage default ON")
   if type(LoopInGameThreadWithDelay)=="function" then LoopInGameThreadWithDelay(3000,native.setup);LoopInGameThreadWithDelay(1000,native.captureTick) end
   if type(RegisterLoadMapPreHook)=="function" then RegisterLoadMapPreHook(native.cleanup) end
  end)
  if not ok then log("Workshop setup failed: "..tostring(err)) end
 end
end
