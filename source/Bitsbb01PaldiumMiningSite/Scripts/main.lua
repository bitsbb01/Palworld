-- Private Workshop adaptation of the user-provided AncientBoneMiningSite by its original author.
-- Bitsbb01PaldiumMiningSite runtime integration for Palworld.
--
-- PalSchema defines 7 endgame mining/logging facilities under JinChaoJiu_*.
-- This event-driven Lua helper binds each reused native pit/logging actor
-- instance solely to its matching custom product row and runs a guarded
-- reflected output fallback only when native completion adds neither item.

local config = require("bbpv_paldium_mine_config")
local visual_ok, visual_module = pcall(require,"bbpv_paldium_mine_visual")
local paldium_visual

local PREFIX = "[Bitsbb01PaldiumMiningSite] "
local PRODUCT_CLASS = "PalMapObjectProductItemModel"
local PRODUCT_PATH = "/Script/Pal.PalMapObjectProductItemModel"
local REFRESH_WORKABLE_PATH = PRODUCT_PATH .. ":OnUpdateContainerContent"
local FINISH_WORK_PATH = PRODUCT_PATH .. ":OnFinishWorkInServer"
local SET_CONCRETE_MODEL_PATH = "/Script/Pal.PalMapObject:BP_OnSetConcreteModel"
local PRODUCT_COMPONENT_CLASS_PATH =
    "/Script/Pal.PalMapObjectItemSimpleProductParameterComponent"

local enabled = config.Enabled == true
local enabled_sites = {}
local enabled_site_count = 0
local active_source_classes = {}

for building_id, site in pairs(config.Sites or {}) do
    if type(site) == "table" and site.Enabled == true then
        local entry = {
            BuildingId = building_id,
            ProductDataRowId = site.ProductDataRowId or building_id,
            ProductItemId = site.ProductItemId,
            SourceBuildClass = site.SourceBuildClass,
            SourceNativeItemId = site.SourceNativeItemId,
            RequiredWorkAmount = tonumber(site.RequiredWorkAmount) or 20000.0,
            Visual = type(site.Visual) == "table" and site.Visual or nil,
            PaldiumVisual = site.PaldiumVisual == true,
        }
        if type(entry.ProductItemId) == "string" and entry.ProductItemId ~= "" and
                type(entry.SourceBuildClass) == "string" and entry.SourceBuildClass ~= "" then
            enabled_sites[building_id] = entry
            active_source_classes[entry.SourceBuildClass] = true
            enabled_site_count = enabled_site_count + 1
        end
    end
end

local initialized_models = {}
local product_binding_logged = {}
local product_row_binding_logged = {}
local finish_counts_by_model = {}
local production_logs_by_building = {}
local patch_warnings_by_building = {}
local visual_patched_actors = {}
local visual_warnings_by_building = {}
local asset_cache = {}
local last_registry_count = nil
local world_generation = 0
local dedicated_server_cached = nil
local schedule_registry_scan

local function log(message)
    print(PREFIX .. message .. "\n")
end

if visual_ok then
    local ok, helper = pcall(visual_module.new,config,log)
    if ok then paldium_visual = helper end
end

local function verbose(message)
    if config.VerboseLogging == true then log(message) end
end

local function unwrap(value)
    if value == nil then return nil end
    local value_type = type(value)
    if value_type ~= "userdata" and value_type ~= "table" then return value end
    local ok, result = pcall(function() return value:get() end)
    return ok and result or value
end

local function valid(object)
    local ok, result = pcall(function()
        return object ~= nil and object:IsValid()
    end)
    return ok and result == true
end

local function fname(value)
    value = unwrap(value)
    local ok, result = pcall(function() return value:ToString() end)
    if ok and type(result) == "string" and result ~= "" and result ~= "None" then
        return result
    end
    return nil
end

local function object_key(object)
    if not valid(object) then return nil end
    local ok, result = pcall(function() return object:GetFullName() end)
    return ok and type(result) == "string" and result or nil
end

local function get_site_for_model(model)
    if not valid(model) then return nil end
    local ok, map_object_id = pcall(function()
        return fname(model:TryGetMapObjectId())
    end)
    if not ok or type(map_object_id) ~= "string" then return nil end
    return enabled_sites[map_object_id]
end

local function get_model_work(model)
    local work
    local ok = pcall(function()
        local module = unwrap(model:GetWorkeeModule())
        assert(valid(module), "workee module unavailable")
        work = unwrap(module:GetWork())
        assert(valid(work), "work unavailable")
    end)
    return ok and valid(work) and work or nil
end

local function force_actor_net_update(model)
    if not valid(model) then return end
    pcall(function()
        local actor = unwrap(model:GetActor())
        if valid(actor) then actor:ForceNetUpdate() end
    end)
end

local function mark_slot_dirty(slot)
    if not valid(slot) then return end
    pcall(function()
        local dm = slot.DirtyMap
        if dm == nil then return end
        if type(dm.ForEach) == "function" then
            local keys = {}
            dm:ForEach(function(k, _) keys[#keys + 1] = k end)
            for i = 1, #keys do
                pcall(function() dm[keys[i]] = true end)
            end
        elseif type(dm) == "table" then
            for k in pairs(dm) do dm[k] = true end
        end
    end)
end

local function notify_container_module(model, container)
    if not valid(model) or not valid(container) then return end
    pcall(function()
        local cmod = unwrap(model:GetItemContainerModule())
        if valid(cmod) then cmod:OnUpdateContents(container) end
    end)
end

local function notify_slot_replicated(model, container, selected, item_id_changed)
    mark_slot_dirty(selected)
    if item_id_changed then selected:OnRep_ItemId() end
    selected:OnRep_StackCount()
    container:OnUpdateSlotContent(selected)
    model:OnUpdateContainerContent(container)
    notify_container_module(model, container)
    force_actor_net_update(model)
end

local function patch_product_model(model)
    local site = get_site_for_model(model)
    if not site then return false, nil end

    local ok, failure = pcall(function()
        local current_product = fname(model.ProductItemId)
        if current_product ~= site.ProductItemId then
            model.ProductItemId = FName(site.ProductItemId)
            pcall(function() model:OnRep_CurrentProductItemId() end)
        end

        local work = get_model_work(model)
        assert(valid(work), "product work unavailable")
        local required = tonumber(work:GetRequiredWorkAmount())
        if required == nil or math.abs(required - site.RequiredWorkAmount) > 0.01 then
            work.RequiredWorkAmount = site.RequiredWorkAmount
            pcall(function() work:OnRep_CurrentWorkAmount() end)
            force_actor_net_update(model)
        end
    end)

    if not ok and not patch_warnings_by_building[site.BuildingId] then
        patch_warnings_by_building[site.BuildingId] = true
        log(string.format("ERROR: %s product binding failed (%s): %s",
            site.BuildingId, tostring(site.ProductItemId), tostring(failure)))
    end
    if ok then
        local key = object_key(model)
        if key and not product_binding_logged[key] then
            product_binding_logged[key] = true
            local product = "unknown"
            local required = "unknown"
            pcall(function() product = fname(model:GetProductItemId()) or "None" end)
            pcall(function()
                local work = get_model_work(model)
                if valid(work) then required = tostring(work:GetRequiredWorkAmount()) end
            end)
            log(string.format("product model bound; building=%s product=%s required_work=%s",
                site.BuildingId, product, required))
        end
    end
    return ok, site
end

local function get_site_for_actor(actor, concrete_model)
    if not valid(actor) then return nil end
    local class_name
    pcall(function() class_name = actor:GetClass():GetFName():ToString() end)
    if not active_source_classes[class_name] then return nil end

    concrete_model = unwrap(concrete_model)
    local site = valid(concrete_model) and get_site_for_model(concrete_model) or nil
    if not site then
        local build_id
        pcall(function() build_id = fname(actor.BuildObjectId) end)
        if type(build_id) == "string" then
            site = enabled_sites[build_id]
        end
    end
    if not site or site.SourceBuildClass ~= class_name then
        return nil
    end
    return site
end

local function load_asset_cached(path)
    if type(path) ~= "string" or path == "" then return nil end
    local cached = asset_cache[path]
    if valid(cached) then return cached end

    local found = nil
    pcall(function() found = unwrap(StaticFindObject(path)) end)
    if not valid(found) and type(LoadAsset) == "function" then
        pcall(function() found = unwrap(LoadAsset(path)) end)
    end
    if valid(found) then
        asset_cache[path] = found
        return found
    end
    return nil
end

local function apply_slot_transform(comp, slot)
    if type(slot.Location) == "table" then
        local ok_loc = pcall(function()
            comp:K2_SetRelativeLocation(slot.Location, false, {}, true)
        end)
        if not ok_loc then
            pcall(function() comp.RelativeLocation = slot.Location end)
        end
    end
    if type(slot.Rotation) == "table" then
        local ok_rot = pcall(function()
            comp:K2_SetRelativeRotation(slot.Rotation, false, {}, true)
        end)
        if not ok_rot then
            pcall(function() comp.RelativeRotation = slot.Rotation end)
        end
    end
    if type(slot.Scale) == "table" then
        local ok_scale = pcall(function()
            comp:SetRelativeScale3D(slot.Scale)
        end)
        if not ok_scale then
            pcall(function() comp.RelativeScale3D = slot.Scale end)
        end
    end
end

local function is_dedicated_server(world_ctx)
    if dedicated_server_cached ~= nil then
        return dedicated_server_cached
    end
    local kismet = nil
    pcall(function()
        kismet = unwrap(StaticFindObject("/Script/Engine.Default__KismetSystemLibrary"))
    end)
    if valid(kismet) then
        local ok_run, running = pcall(function() return kismet:IsRunningDedicatedServer() end)
        if ok_run and type(running) == "boolean" then
            dedicated_server_cached = running
            return running
        end
        local ctx = unwrap(world_ctx)
        if valid(ctx) then
            local ok_ds, is_ds = pcall(function() return kismet:IsDedicatedServer(ctx) end)
            if ok_ds and type(is_ds) == "boolean" then
                dedicated_server_cached = is_ds
                return is_ds
            end
        end
        if type(FindFirstOf) == "function" then
            local ok_m, mode = pcall(FindFirstOf, "PalGameMode")
            mode = ok_m and unwrap(mode) or nil
            if valid(mode) then
                local ok_ds, is_ds = pcall(function() return kismet:IsDedicatedServer(mode) end)
                if ok_ds and type(is_ds) == "boolean" then
                    dedicated_server_cached = is_ds
                    return is_ds
                end
            end
        end
    end
    return false
end

local function apply_site_visuals(actor, site)
    if is_dedicated_server(actor) then
        return false
    end
    if config.EnableVisualSwap == true and paldium_visual and site and site.PaldiumVisual then
        local ok, result = pcall(paldium_visual.apply,actor,site)
        return ok and result == true
    end
    if config.EnableVisualSwap ~= true or not valid(actor) or not site or
            type(site.Visual) ~= "table" then
        return false
    end
    local key = object_key(actor)
    if key and visual_patched_actors[key] then return true end

    local visual = site.Visual
    local mesh = load_asset_cached(visual.Mesh)
    if not valid(mesh) then
        if not visual_warnings_by_building[site.BuildingId] then
            visual_warnings_by_building[site.BuildingId] = true
            log(string.format("WARNING: visual mesh unavailable for %s (%s); keeping native mesh",
                site.BuildingId, tostring(visual.Mesh)))
        end
        return false
    end

    local loaded_materials = {}
    for idx, mat_path in ipairs(visual.Materials or {}) do
        local mat_obj = load_asset_cached(mat_path)
        if valid(mat_obj) then
            loaded_materials[idx] = mat_obj
        end
    end

    local updated_components = 0
    for _, slot in ipairs(visual.Slots or {}) do
        if type(slot) == "table" and type(slot.Component) == "string" then
            local comp_ok, comp_raw = pcall(function() return actor[slot.Component] end)
            local comp = comp_ok and unwrap(comp_raw) or nil
            if valid(comp) then
                pcall(function() comp:SetMobility(2) end)
                local mesh_ok = pcall(function() comp:SetStaticMesh(mesh) end)
                if mesh_ok then
                    for idx, mat_obj in pairs(loaded_materials) do
                        pcall(function() comp:SetMaterial(idx - 1, mat_obj) end)
                    end
                    apply_slot_transform(comp, slot)
                    updated_components = updated_components + 1
                end
            end
        end
    end

    if updated_components > 0 then
        if key then visual_patched_actors[key] = true end
        log(string.format("visuals applied; building=%s components=%d mesh=%s",
            site.BuildingId, updated_components, tostring(visual.Mesh)))
        return true
    end
    return false
end

local function bind_product_row(actor_param, concrete_model_param)
    local actor = unwrap(actor_param)
    local concrete_model = unwrap(concrete_model_param)
    local site = get_site_for_actor(actor, concrete_model)
    if not site then return false end

    local ok, failure = pcall(function()
        local component_class = StaticFindObject(PRODUCT_COMPONENT_CLASS_PATH)
        assert(valid(component_class), "product parameter component class unavailable")
        local component = unwrap(actor:GetComponentByClass(component_class))
        assert(valid(component), "product parameter component unavailable")
        component.ItemProductId.Key = FName(site.ProductDataRowId)

        local key = object_key(actor)
        if key and not product_row_binding_logged[key] then
            product_row_binding_logged[key] = true
            log(string.format("native product row bound; building=%s row=%s",
                site.BuildingId, site.ProductDataRowId))
            if schedule_registry_scan then
                schedule_registry_scan(tonumber(config.RegistryHookFollowUpScanMs) or 0,
                    "after-row-binding")
                schedule_registry_scan(1000, "after-row-binding-1s")
            end
        end
    end)
    if not ok then
        log(string.format("ERROR: native product-row binding failed for %s: %s",
            site.BuildingId, tostring(failure)))
    end
    if valid(concrete_model) then
        patch_product_model(concrete_model)
    end
    apply_site_visuals(actor, site)
    return ok
end

local function patch_product_component_before_model_binding(context, concrete_model_param)
    bind_product_row(context, concrete_model_param)
end

local function get_product_counts(model, site)
    local target = 0
    local source = 0
    local ok, failure = pcall(function()
        local container = unwrap(model:GetItemContainer())
        assert(valid(container), "item container unavailable")
        target = tonumber(container:GetItemStackCount64(FName(site.ProductItemId))) or 0
        if type(site.SourceNativeItemId) == "string" and site.SourceNativeItemId ~= "" and
                site.SourceNativeItemId ~= site.ProductItemId then
            source = tonumber(container:GetItemStackCount64(FName(site.SourceNativeItemId))) or 0
        end
    end)
    return ok, target, source, failure
end

local function slot_static_item_id(slot)
    local item_id
    local ok = pcall(function()
        item_id = fname(slot:GetItemId().StaticId)
    end)
    return ok and item_id or nil
end

local function add_one_product_reflected(model, site, expected_before, should_log)
    local ok, result_or_failure = pcall(function()
        local container = unwrap(model:GetItemContainer())
        assert(valid(container), "item container unavailable")
        local slot_count = tonumber(container:Num()) or 0
        assert(slot_count > 0, "item container has no slots")

        local selected
        local selected_is_empty = false
        for index = 0, slot_count - 1 do
            local slot = unwrap(container:Get(index))
            if valid(slot) then
                local static_id = slot_static_item_id(slot)
                if static_id == site.ProductItemId then
                    local is_max = false
                    pcall(function() is_max = slot:IsMaxStack() end)
                    if not is_max then
                        selected = slot
                        selected_is_empty = false
                        break
                    end
                elseif not selected then
                    local is_empty = false
                    pcall(function() is_empty = slot:IsEmpty() end)
                    if is_empty then
                        selected = slot
                        selected_is_empty = true
                    end
                end
            end
        end
        assert(valid(selected), "no writable output slot")

        local old_stack = tonumber(selected:GetStackCount()) or 0
        if selected_is_empty then
            selected.ItemId.StaticId = FName(site.ProductItemId)
            assert(slot_static_item_id(selected) == site.ProductItemId,
                "item id write did not persist")
        end
        selected.StackCount = old_stack + 1
        mark_slot_dirty(selected)
        if selected_is_empty then selected:OnRep_ItemId() end
        selected:OnRep_StackCount()
        container:OnUpdateSlotContent(selected)
        model:OnUpdateContainerContent(container)
        notify_container_module(model, container)
        force_actor_net_update(model)

        local final_count = tonumber(
            container:GetItemStackCount64(FName(site.ProductItemId))) or 0
        assert(final_count == expected_before + 1,
            string.format("container verification failed: expected=%d actual=%d",
                expected_before + 1, final_count))
        return string.format("slot_count=%d %s=%d", slot_count, site.ProductItemId, final_count)
    end)

    if ok then
        if should_log then
            log(string.format("reflected output fallback inserted one %s (%s); %s",
                site.ProductItemId, site.BuildingId, tostring(result_or_failure)))
        end
        return true
    end
    log(string.format("ERROR: reflected output fallback failed (%s / %s): %s",
        site.BuildingId, site.ProductItemId, tostring(result_or_failure)))
    return false
end

local function convert_stale_native_slots(model, site, should_log)
    local src_id = site and site.SourceNativeItemId
    if type(src_id) ~= "string" or src_id == "" or src_id == site.ProductItemId then
        return 0
    end
    local converted = 0
    local ok, failure = pcall(function()
        local container = unwrap(model:GetItemContainer())
        assert(valid(container), "item container unavailable")
        local slot_count = tonumber(container:Num()) or 0
        local target_slot = nil
        for index = 0, slot_count - 1 do
            local slot = unwrap(container:Get(index))
            if valid(slot) and slot_static_item_id(slot) == site.ProductItemId then
                local is_max = false
                pcall(function() is_max = slot:IsMaxStack() end)
                if not is_max then
                    target_slot = slot
                    break
                end
            end
        end
        for index = 0, slot_count - 1 do
            local slot = unwrap(container:Get(index))
            if valid(slot) and slot_static_item_id(slot) == src_id then
                local stack = tonumber(slot:GetStackCount()) or 0
                if stack > 0 then
                    if target_slot and target_slot ~= slot then
                        local t_stack = tonumber(target_slot:GetStackCount()) or 0
                        target_slot.StackCount = t_stack + stack
                        notify_slot_replicated(model, container, target_slot, false)
                        slot.ItemId.StaticId = FName("None")
                        slot.StackCount = 0
                        notify_slot_replicated(model, container, slot, true)
                    else
                        slot.ItemId.StaticId = FName(site.ProductItemId)
                        notify_slot_replicated(model, container, slot, true)
                        target_slot = slot
                    end
                    converted = converted + stack
                end
            end
        end
    end)
    if not ok then
        log(string.format("ERROR: failed to convert stale %s slot(s) for %s: %s",
            tostring(src_id), site.BuildingId, tostring(failure)))
    elseif converted > 0 and should_log then
        log(string.format("self-healed %d stale %s item(s) into %s (%s)",
            converted, tostring(src_id), site.ProductItemId, site.BuildingId))
    end
    return converted
end

local function on_finish_work_pre(context)
    local model = unwrap(context)
    local site = get_site_for_model(model)
    if not site then return end

    patch_product_model(model)
    local key = object_key(model)
    if not key then return end
    local ok, target, source, failure = get_product_counts(model, site)
    if not ok then
        log(string.format("ERROR: unable to read product container before completion (%s): %s",
            site.BuildingId, tostring(failure)))
        return
    end
    finish_counts_by_model[key] = {target = target, source = source}
end

local function on_finish_work_post(context)
    local model = unwrap(context)
    local site = get_site_for_model(model)
    if not site then return end

    local key = object_key(model)
    if not key then return end
    local before = finish_counts_by_model[key]
    finish_counts_by_model[key] = nil
    local ok, target, source, failure = get_product_counts(model, site)
    if not ok then
        log(string.format("ERROR: unable to read product container after completion (%s): %s",
            site.BuildingId, tostring(failure)))
        return
    end
    local target_before = before and before.target or target
    local source_before = before and before.source or source
    local target_delta = target - target_before
    local source_delta = source - source_before

    local count = (production_logs_by_building[site.BuildingId] or 0) + 1
    production_logs_by_building[site.BuildingId] = count
    local should_log = (count <= 3) or config.VerboseLogging == true
    if should_log then
        log(string.format(
            "production completed; building=%s %s=%d (delta=%+d) %s=%d (delta=%+d)",
            site.BuildingId, site.ProductItemId, target, target_delta,
            tostring(site.SourceNativeItemId), source, source_delta))
    end

    if config.UseReflectedOutputFallback == true and before and
            target_delta == 0 and source_delta == 0 then
        add_one_product_reflected(model, site, target_before, should_log)
    elseif source_delta > 0 then
        log(string.format(
            "ERROR: native completion produced %s for %s; reflected fallback was not used",
            tostring(site.SourceNativeItemId), site.BuildingId))
        convert_stale_native_slots(model, site, true)
    end
end

local function refresh_native_workable_state(model, site)
    local ok, failure = pcall(function()
        local container = unwrap(model:GetItemContainer())
        assert(valid(container), "item container unavailable")
        model:OnUpdateContainerContent(container)
    end)
    if not ok then
        log(string.format("ERROR: failed to refresh native workable state (%s): %s",
            site.BuildingId, tostring(failure)))
    end
    return ok
end

local function refresh_registry()
    local count = 0
    local objects = FindAllOf(PRODUCT_CLASS) or {}
    for _, model in pairs(objects) do
        local ok, site = patch_product_model(model)
        if site then
            count = count + 1
            if ok then
                convert_stale_native_slots(model, site, true)
                local key = object_key(model)
                if key and not initialized_models[key] and refresh_native_workable_state(model, site) then
                    initialized_models[key] = true
                    verbose(string.format("native workable state refreshed (%s)", site.BuildingId))
                end
            end
        end
    end
    if last_registry_count ~= count then
        last_registry_count = count
        log(string.format("registry contains %d target product model(s)", count))
    end
    if config.EnableVisualSwap == true and not is_dedicated_server(nil) then
        for class_name, _ in pairs(active_source_classes) do
            local actors = FindAllOf(class_name) or {}
            for _, actor in pairs(actors) do
                local site = get_site_for_actor(actor, nil)
                if site then
                    apply_site_visuals(actor, site)
                end
            end
        end
    end
    verbose(string.format("registry refreshed: %d Bitsbb01PaldiumMiningSite model(s)", count))
end

local function clear_world_state()
    if paldium_visual then pcall(paldium_visual.reset) end
    initialized_models = {}
    product_binding_logged = {}
    product_row_binding_logged = {}
    finish_counts_by_model = {}
    production_logs_by_building = {}
    patch_warnings_by_building = {}
    visual_patched_actors = {}
    visual_warnings_by_building = {}
    last_registry_count = nil
    dedicated_server_cached = nil
    world_generation = world_generation + 1
end

local function validate_runtime_schema()
    assert(valid(StaticFindObject(REFRESH_WORKABLE_PATH)),
        "native workable refresh UFunction is unavailable")
    assert(valid(StaticFindObject(FINISH_WORK_PATH)),
        "native production completion UFunction is unavailable")
    assert(valid(StaticFindObject(SET_CONCRETE_MODEL_PATH)),
        "map-object concrete-model binding UFunction is unavailable")
    assert(valid(StaticFindObject(PRODUCT_COMPONENT_CLASS_PATH)),
        "product parameter component class is unavailable")
end

if not enabled or enabled_site_count == 0 then
    log("disabled by config")
    return
end

local function run_delayed_on_game_thread(delay_ms, fn)
    local ms = math.max(0, tonumber(delay_ms) or 0)
    if type(ExecuteInGameThreadWithDelay) == "function" then
        ExecuteInGameThreadWithDelay(ms, fn)
        return
    end
    if type(ExecuteWithDelay) == "function" then
        ExecuteWithDelay(ms, fn)
        return
    end
    LoopAsync(ms, function()
        ExecuteInGameThread(fn)
        return true
    end)
end

local function scan_registry(reason)
    local registry_ok, registry_failure = pcall(refresh_registry)
    if not registry_ok then
        log("WARNING: registry scan failed (" .. tostring(reason) .. "): " ..
            tostring(registry_failure))
    end
end

schedule_registry_scan = function(delay_ms, reason)
    local generation = world_generation
    run_delayed_on_game_thread(delay_ms, function()
        if generation == world_generation then
            scan_registry(reason)
        end
    end)
end

local one_shot_ms = tonumber(config.RegistryOneShotScanMs) or 2500
local refresh_ms = tonumber(config.RegistryRefreshIntervalMs) or 0

local ok, failure = pcall(function()
    validate_runtime_schema()
    local row_pre, row_post = RegisterHook(SET_CONCRETE_MODEL_PATH,
        patch_product_component_before_model_binding, function() end)
    assert(row_pre ~= nil or row_post ~= nil,
        "native product-row binding hook returned no callback ids")
    local finish_pre, finish_post = RegisterHook(FINISH_WORK_PATH,
        on_finish_work_pre, on_finish_work_post)
    assert(finish_pre ~= nil or finish_post ~= nil,
        "production completion hook returned no callback ids")
    local post_map_registered = false
    if type(RegisterLoadMapPostHook) == "function" then
        post_map_registered = pcall(function()
            RegisterLoadMapPostHook(function()
                schedule_registry_scan(one_shot_ms, "after-map-load")
                schedule_registry_scan(10000, "after-map-load-10s")
            end)
        end)
    end
    if type(RegisterLoadMapPreHook) == "function" then
        pcall(function()
            RegisterLoadMapPreHook(function()
                clear_world_state()
                if not post_map_registered then
                    schedule_registry_scan(math.max(one_shot_ms, 5000), "after-map-load")
                end
            end)
        end)
    end
end)

if not ok then
    log("ERROR: hook setup incomplete: " .. tostring(failure))
end

schedule_registry_scan(one_shot_ms, "initial")
schedule_registry_scan(10000, "initial-server-10s")
schedule_registry_scan(25000, "initial-server-25s")

if refresh_ms > 0 then
    LoopAsync(refresh_ms, function()
        ExecuteInGameThread(function()
            scan_registry("periodic")
        end)
        return false
    end)
end

log(string.format(
    "loaded; active_sites=%d registry=event-driven one_shot=%dms periodic=%s output_fallback=%s",
    enabled_site_count, one_shot_ms,
    refresh_ms > 0 and (tostring(refresh_ms) .. "ms") or "off",
    tostring(config.UseReflectedOutputFallback == true)))
