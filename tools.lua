--[[
    X Farming. Extends Luanti farming mod with new plants, crops and ice fishing.
    Copyright (C) 2026 SaKeL

    This library is free software; you can redistribute it and/or
    modify it under the terms of the GNU Lesser General Public
    License as published by the Free Software Foundation; either
    version 2.1 of the License, or (at your option) any later version.

    This library is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
    Lesser General Public License for more details.

    You should have received a copy of the GNU Lesser General Public
    License along with this library; if not, see <https://www.gnu.org/licenses/>.
--]]

local S = core.get_translator(core.get_current_modname())

core.register_tool('x_farming:honeycomb_saw', {
    description = S('Honeycomb Saw') .. '\n' ..
        core.colorize(x_farming.colors.gray, S('Harvests honeycombs from saturated Bee Hives without angering bees.')),
    short_description = S('Honeycomb Saw'),
    inventory_image = 'x_farming_honeycomb_saw.png',
    wield_image = 'x_farming_honeycomb_saw.png',
    wield_scale = { x = 2, y = 2, z = 1 },
    groups = { shears = 1, tool = 1 },
    tool_capabilities = {
        full_punch_interval = 0.9,
        max_drop_level = 0,
        groupcaps = {
            crumbly = { times = { [2] = 3.00,[3] = 0.70 }, uses = 0, maxlevel = 1 },
            snappy = { times = { [3] = 0.40 }, uses = 0, maxlevel = 1 },
            oddly_breakable_by_hand = { times = { [1] = 3.50,[2] = 2.00,[3] = 0.70 }, uses = 0 }
        },
        damage_groups = { fleshy = 1 },
    },
    sound = { breaks = 'x_farming_tool_breaks' },
    -- MCL
    _mcl_toollike_wield = true,
})

--
-- Watering Can
--

local function is_water_node(nodename)
    if not nodename or nodename == 'air' then
        return false
    end
    if core.get_item_group(nodename, 'water') > 0
        or nodename == 'x_farming:irrigation_trough'
        or nodename == 'default:water_source'
        or nodename == 'default:water_flowing'
        or nodename == 'mcl_core:water_source'
        or nodename == 'mcl_core:water_flowing'
    then
        return true
    end
    return false
end

local function watering_can_fill(itemstack, user, pointed_thing)
    if not pointed_thing or pointed_thing.type ~= 'node' then
        return itemstack
    end

    local under = pointed_thing.under
    local node_under = core.get_node(under)
    local above = pointed_thing.above
    local node_above = above and core.get_node(above) or { name = 'air' }

    if is_water_node(node_under.name) or is_water_node(node_above.name) then
        local p_pos = under or (user and user:get_pos())
        core.sound_play('x_farming_watering', { pos = p_pos, gain = 0.5, max_hear_distance = 12 })
        return ItemStack('x_farming:watering_can_full')
    end

    return itemstack
end

local function watering_can_fill_on_place(itemstack, placer, pointed_thing)
    if pointed_thing and pointed_thing.type == 'node' then
        local node = core.get_node(pointed_thing.under)
        local def = core.registered_nodes[node.name]
        if def and def.on_rightclick and not (placer and placer:get_player_control().sneak) then
            return def.on_rightclick(pointed_thing.under, node, placer, itemstack, pointed_thing) or itemstack
        end
    end
    return watering_can_fill(itemstack, placer, pointed_thing)
end

core.register_tool('x_farming:watering_can', {
    description = S('Watering Can (Empty)') .. '\n' ..
        core.colorize(x_farming.colors.gray, S('Fill with water from a water source or an irrigation trough.')),
    short_description = S('Watering Can (Empty)'),
    inventory_image = 'x_farming_watering_can.png',
    wield_image = 'x_farming_watering_can.png',
    stack_max = 1,
    on_place = watering_can_fill_on_place,
    on_use = watering_can_fill,
    sound = { breaks = 'x_farming_tool_breaks' },
    -- MCL
    _mcl_toollike_wield = true,
})

local function spawn_water_particles(pos)
    local particlespawner_def = {
        amount = 25,
        time = 0.4,
        collisiondetection = true,
        -- Modern attributes (Luanti v5.6+)
        pos = {
            min = vector.new(pos.x - 0.25, pos.y + 0.1, pos.z - 0.25),
            max = vector.new(pos.x + 0.25, pos.y + 0.6, pos.z + 0.25),
        },
        vel = {
            min = vector.new(-0.2, -1.0, -0.2),
            max = vector.new(0.2, -0.4, 0.2),
        },
        acc = {
            min = vector.new(0, -9.81, 0),
            max = vector.new(0, -9.81, 0),
        },
        size = { min = 1, max = 2.5 },
        exptime = { min = 0.3, max = 0.6 },
        -- Legacy client fallback (< v5.6)
        minpos = vector.new(pos.x - 0.25, pos.y + 0.1, pos.z - 0.25),
        maxpos = vector.new(pos.x + 0.25, pos.y + 0.6, pos.z + 0.25),
        minvel = vector.new(-0.2, -1.0, -0.2),
        maxvel = vector.new(0.2, -0.4, 0.2),
        minacc = vector.new(0, -9.81, 0),
        maxacc = vector.new(0, -9.81, 0),
        minexptime = 0.3,
        maxexptime = 0.6,
        minsize = 1,
        maxsize = 2.5,
        texture = 'x_farming_default_particle.png^[colorize:#2980b9:220',
    }

    if core.has_feature({ dynamic_add_media_table = true, particlespawner_tweenable = true }) then
        particlespawner_def.texture = {
            name = 'x_farming_default_particle.png^[colorize:#2980b9:220',
            alpha_tween = { 0.9, 0.1, style = 'fwd', reps = 1 },
            scale_tween = { { x = 1.2, y = 1.2 }, { x = 0.4, y = 0.4 } },
        }
    end

    core.add_particlespawner(particlespawner_def)
end

local function spawn_growth_particles(pos)
    local particlespawner_def = {
        amount = 18,
        time = 0.5,
        collisiondetection = false,
        -- Modern attributes (Luanti v5.6+)
        pos = {
            min = vector.new(pos.x - 0.3, pos.y + 0.1, pos.z - 0.3),
            max = vector.new(pos.x + 0.3, pos.y + 0.7, pos.z + 0.3),
        },
        vel = {
            min = vector.new(-0.2, 0.2, -0.2),
            max = vector.new(0.2, 0.8, 0.2),
        },
        acc = {
            min = vector.new(0, 0.1, 0),
            max = vector.new(0, 0.3, 0),
        },
        size = { min = 1, max = 2.2 },
        exptime = { min = 0.5, max = 1.0 },
        -- Legacy client fallback (< v5.6)
        minpos = vector.new(pos.x - 0.3, pos.y + 0.1, pos.z - 0.3),
        maxpos = vector.new(pos.x + 0.3, pos.y + 0.7, pos.z + 0.3),
        minvel = vector.new(-0.2, 0.2, -0.2),
        maxvel = vector.new(0.2, 0.8, 0.2),
        minacc = vector.new(0, 0.1, 0),
        maxacc = vector.new(0, 0.3, 0),
        minexptime = 0.5,
        maxexptime = 1.0,
        minsize = 1,
        maxsize = 2.2,
        texture = 'x_farming_default_particle.png^[colorize:#2ecc71:220',
    }

    if core.has_feature({ dynamic_add_media_table = true, particlespawner_tweenable = true }) then
        particlespawner_def.texture = {
            name = 'x_farming_default_particle.png^[colorize:#2ecc71:220',
            alpha_tween = { 0.9, 0.1, style = 'fwd', reps = 1 },
            scale_tween = { { x = 1.0, y = 1.0 }, { x = 0.2, y = 0.2 } },
        }
    end

    core.add_particlespawner(particlespawner_def)
end

local last_watering_feedback = {}

local function watering_can_water(itemstack, user, pointed_thing)
    if not pointed_thing or pointed_thing.type ~= 'node' then
        return itemstack
    end

    local under = pointed_thing.under
    local node_under = core.get_node(under)
    local above = pointed_thing.above
    local node_above = above and core.get_node(above) or { name = 'air' }

    -- Can also refill from water when full (resets wear)
    if is_water_node(node_under.name) or is_water_node(node_above.name) then
        local p_pos = under or (user and user:get_pos())
        core.sound_play('x_farming_watering', { pos = p_pos, gain = 0.5, max_hear_distance = 12 })
        return ItemStack('x_farming:watering_can_full')
    end

    local crop_pos = nil
    local crop_node = nil
    local soil_pos = nil
    local soil_node = nil

    local function is_crop_node(n)
        if not n or n.name == 'air' then
            return false
        end
        return (core.get_item_group(n.name, 'plant') > 0)
            or (core.get_item_group(n.name, 'seed') > 0)
            or (core.get_item_group(n.name, 'crop') > 0)
            or (n.name:find('^x_farming:') and (n.name:find('_%d+$') or n.name:find(':seed_')))
    end

    if is_crop_node(node_under) then
        crop_pos = under
        crop_node = node_under
        soil_pos = vector.new(under.x, under.y - 1, under.z)
        soil_node = core.get_node(soil_pos)
    elseif is_crop_node(node_above) then
        crop_pos = above
        crop_node = node_above
        soil_pos = under
        soil_node = node_under
    elseif node_under.name == 'farming:soil' or node_under.name == 'mcl_farming:soil'
        or node_under.name == 'farming:soil_wet' or node_under.name == 'mcl_farming:soil_wet'
        or (core.get_item_group(node_under.name, 'field') > 0 and core.get_item_group(node_under.name, 'soil') >= 2)
    then
        soil_pos = under
        soil_node = node_under
    end

    if not crop_pos and not soil_pos then
        return itemstack
    end

    local p_name = user and user:get_player_name() or ''
    local check_pos = crop_pos or soil_pos
    if core.is_protected(check_pos, p_name) then
        core.record_protection_violation(check_pos, p_name)
        return itemstack
    end

    local did_hydrate_soil = false
    local did_boost_crop = false
    local crop_fully_grown = false
    local crop_watered_today = false

    -- 1. Hydrate dry soil
    if soil_node and soil_pos and not core.is_protected(soil_pos, p_name) then
        if soil_node.name == 'farming:soil' then
            core.swap_node(soil_pos, { name = 'farming:soil_wet' })
            did_hydrate_soil = true
        elseif soil_node.name == 'mcl_farming:soil' then
            core.swap_node(soil_pos, { name = 'mcl_farming:soil_wet' })
            did_hydrate_soil = true
        elseif core.get_item_group(soil_node.name, 'field') > 0
            and core.get_item_group(soil_node.name, 'wet') == 0
        then
            local sdef = core.registered_nodes[soil_node.name]
            if sdef and sdef.soil and sdef.soil.wet and sdef.soil.wet ~= soil_node.name then
                core.swap_node(soil_pos, { name = sdef.soil.wet })
                did_hydrate_soil = true
            end
        end
    end

    -- 2. Boost crop growth (once per day)
    if crop_pos and crop_node then
        local cdef = core.registered_nodes[crop_node.name]
        if not cdef or not cdef.next_plant or not core.registered_nodes[cdef.next_plant] then
            crop_fully_grown = true
        else
            local meta = core.get_meta(crop_pos)
            local current_day = math.floor(core.get_day_count())
            local last_watered = meta:get_int('x_farming_watered_day')

            if last_watered == current_day then
                crop_watered_today = true
            else
                meta:set_int('x_farming_watered_day', current_day)
                local next_def = core.registered_nodes[cdef.next_plant]
                local param2 = (next_def and next_def.place_param2) or crop_node.param2 or 0
                core.swap_node(crop_pos, { name = cdef.next_plant, param2 = param2 })
                if x_farming and x_farming.tick then
                    x_farming.tick(crop_pos)
                end
                did_boost_crop = true
            end
        end
    end

    -- 3. Evaluate results & feedback
    if did_boost_crop or did_hydrate_soil then
        -- Action had effect! Play water sounds and effects
        core.sound_play('x_farming_watering', { pos = check_pos, gain = 0.5, max_hear_distance = 12 })
        spawn_water_particles(check_pos)

        if did_boost_crop then
            spawn_growth_particles(crop_pos)
            core.sound_play('x_farming_x_bonemeal_grow', { pos = crop_pos, gain = 0.4, max_hear_distance = 10 })
        end

        -- Consume wear (35 uses total)
        if not core.is_creative_enabled(p_name) then
            itemstack:add_wear_by_uses(35)
            if itemstack:get_count() == 0 then
                itemstack = ItemStack('x_farming:watering_can')
            end
        end
    else
        -- No effect! Do NOT consume wear or water on spam click.
        -- Provide clear feedback to player (throttled to avoid spamming chat)
        if p_name ~= '' then
            local now = core.get_gametime()
            if not last_watering_feedback[p_name] or (now - last_watering_feedback[p_name] >= 1.5) then
                last_watering_feedback[p_name] = now
                if crop_fully_grown then
                    core.chat_send_player(p_name, S('This crop is already fully grown.'))
                elseif crop_watered_today then
                    core.chat_send_player(p_name, S('This crop has already been watered today.'))
                else
                    core.chat_send_player(p_name, S('The soil is already hydrated.'))
                end
            end
        end
    end

    return itemstack
end

local function watering_can_water_on_place(itemstack, placer, pointed_thing)
    if pointed_thing and pointed_thing.type == 'node' then
        local node = core.get_node(pointed_thing.under)
        local def = core.registered_nodes[node.name]
        if def and def.on_rightclick and not (placer and placer:get_player_control().sneak) then
            return def.on_rightclick(pointed_thing.under, node, placer, itemstack, pointed_thing) or itemstack
        end
    end
    return watering_can_water(itemstack, placer, pointed_thing)
end

core.register_tool('x_farming:watering_can_full', {
    description = S('Watering Can (Full)') .. '\n' ..
        core.colorize(x_farming.colors.gray, S('Sprinkles water onto crops to boost growth once per day, or hydrates dry soil.')),
    short_description = S('Watering Can (Full)'),
    inventory_image = 'x_farming_watering_can_full.png',
    wield_image = 'x_farming_watering_can_full.png',
    stack_max = 1,
    on_place = watering_can_water_on_place,
    on_use = watering_can_water,
    sound = { breaks = 'x_farming_tool_breaks' },
    -- MCL
    _mcl_toollike_wield = true,
})

--
-- Replanting Sickles
--

local function get_crop_harvest_info(pos)
    local node = core.get_node(pos)
    local def = core.registered_nodes[node.name]
    if not def then
        return nil
    end

    local is_plant = (core.get_item_group(node.name, 'plant') > 0)
        or (core.get_item_group(node.name, 'crop') > 0)
        or (core.get_item_group(node.name, 'seed') > 0)
        or (node.name:find('^x_farming:') and (node.name:find('_%d+$') or node.name:find(':seed_')))

    if not is_plant then
        return nil
    end

    local base, stage_str = node.name:match('^(.*)_(%d+)$')
    if not base or not stage_str then
        return nil
    end

    local stage = tonumber(stage_str)
    local next_step_name = base .. '_' .. (stage + 1)
    if def.next_plant ~= nil or core.registered_nodes[next_step_name] ~= nil then
        return nil
    end

    -- Target for replanting (stage 1)
    local stage_1 = base .. '_1'
    local modname, cropname = base:match('^([^:]+):(.*)$')
    local seed_name = modname and (modname .. ':seed_' .. cropname) or nil
    if not core.registered_nodes[stage_1] then
        if seed_name and core.registered_nodes[seed_name] then
            stage_1 = seed_name
        else
            return nil
        end
    end

    return {
        node = node,
        def = def,
        stage_1 = stage_1,
        seed_name = seed_name,
        base = base,
        cropname = cropname,
    }
end

local function is_seed_for_crop(item_name, info)
    if not item_name or item_name == '' then
        return false
    end
    if info.seed_name and item_name == info.seed_name then
        return true
    end
    if item_name == info.stage_1 then
        return true
    end
    if info.cropname then
        if item_name:find('seed_' .. info.cropname) or item_name:find(info.cropname .. '_seed') then
            return true
        end
    end
    -- Also if the crop item itself is planted as a seed (e.g. potato, carrot)
    if item_name == info.base and core.get_item_group(item_name, 'seed') > 0 then
        return true
    end
    return false
end

local last_sickle_feedback = {}

local function harvest_and_replant_crop(pos, player, toolstack, max_uses)
    local info = get_crop_harvest_info(pos)
    if not info then
        return false
    end

    local p_name = player and player:get_player_name() or ''
    if core.is_protected(pos, p_name) then
        core.record_protection_violation(pos, p_name)
        return false
    end

    local toolname = toolstack and toolstack:get_name() or ''
    local drops = core.get_node_drops(info.node.name, toolname)
    local inv = player and player:get_inventory() or nil
    local is_creative = core.is_creative_enabled(p_name)

    local can_replant = false
    local kept_drops = {}

    if is_creative then
        can_replant = true
        for _, drop_item in ipairs(drops) do
            table.insert(kept_drops, ItemStack(drop_item))
        end
    else
        -- 1. Try to consume 1 seed from the freshly harvested drops
        local seed_consumed = false
        for _, drop_item in ipairs(drops) do
            local stack = ItemStack(drop_item)
            if not seed_consumed and is_seed_for_crop(stack:get_name(), info) then
                stack:take_item()
                seed_consumed = true
                can_replant = true
            end
            if not stack:is_empty() then
                table.insert(kept_drops, stack)
            end
        end

        -- 2. If harvest drops contained no seeds, check player inventory for a matching seed
        if not can_replant and inv then
            for i = 1, inv:get_size('main') do
                local stack = inv:get_stack('main', i)
                if not stack:is_empty() and is_seed_for_crop(stack:get_name(), info) then
                    stack:take_item()
                    inv:set_stack('main', i, stack)
                    can_replant = true
                    break
                end
            end
        end
    end

    -- Replant or clear
    if can_replant then
        local place_param2 = info.def.place_param2 or info.node.param2 or 0
        core.swap_node(pos, { name = info.stage_1, param2 = place_param2 })
        if x_farming and x_farming.tick then
            x_farming.tick(pos)
        end
    else
        core.remove_node(pos)
        if p_name ~= '' then
            local now = core.get_gametime()
            if not last_sickle_feedback[p_name] or (now - last_sickle_feedback[p_name] >= 2.0) then
                last_sickle_feedback[p_name] = now
                core.chat_send_player(p_name, S('No seeds available to replant.'))
            end
        end
    end

    -- Distribute drops
    for _, stack in ipairs(kept_drops) do
        if inv and inv:room_for_item('main', stack) then
            inv:add_item('main', stack)
        else
            core.add_item(pos, stack)
        end
    end

    -- Sound
    core.sound_play('x_farming_sickle_cut', { pos = pos, gain = 0.5, max_hear_distance = 12 })

    -- Particle effect
    local particlespawner_def = {
        amount = 12,
        time = 0.3,
        collisiondetection = false,
        -- Modern attributes (Luanti v5.6+)
        pos = {
            min = vector.new(pos.x - 0.2, pos.y, pos.z - 0.2),
            max = vector.new(pos.x + 0.2, pos.y + 0.4, pos.z + 0.2),
        },
        vel = {
            min = vector.new(-0.4, 0.8, -0.4),
            max = vector.new(0.4, 1.8, 0.4),
        },
        acc = {
            min = vector.new(0, -6, 0),
            max = vector.new(0, -6, 0),
        },
        size = { min = 1, max = 2 },
        exptime = { min = 0.3, max = 0.6 },
        -- Legacy client fallback (< v5.6)
        minpos = vector.new(pos.x - 0.2, pos.y, pos.z - 0.2),
        maxpos = vector.new(pos.x + 0.2, pos.y + 0.4, pos.z + 0.2),
        minvel = vector.new(-0.4, 0.8, -0.4),
        maxvel = vector.new(0.4, 1.8, 0.4),
        minacc = vector.new(0, -6, 0),
        maxacc = vector.new(0, -6, 0),
        minexptime = 0.3,
        maxexptime = 0.6,
        minsize = 1,
        maxsize = 2,
        texture = 'x_farming_default_particle.png^[colorize:#27ae60:220',
    }

    if core.has_feature({ dynamic_add_media_table = true, particlespawner_tweenable = true }) then
        particlespawner_def.texture = {
            name = 'x_farming_default_particle.png^[colorize:#27ae60:220',
            alpha_tween = { 0.9, 0.1, style = 'fwd', reps = 1 },
            scale_tween = { { x = 1, y = 1 }, { x = 0.4, y = 0.4 } },
        }
    end

    core.add_particlespawner(particlespawner_def)

    -- Wear
    if player and not core.is_creative_enabled(p_name) and toolstack and max_uses then
        toolstack:add_wear_by_uses(max_uses)
    end

    return true
end

local function make_sickle_handler(max_uses, is_diamond)
    return function(itemstack, user, pointed_thing)
        if not pointed_thing or pointed_thing.type ~= 'node' then
            return itemstack
        end

        if user and user:get_player_control().sneak then
            return nil
        end

        local pos = pointed_thing.under
        if not get_crop_harvest_info(pos) and pointed_thing.above then
            if get_crop_harvest_info(pointed_thing.above) then
                pos = pointed_thing.above
            end
        end

        if not get_crop_harvest_info(pos) then
            return nil
        end

        if is_diamond then
            for dx = -1, 1 do
                for dz = -1, 1 do
                    for dy = -1, 1 do
                        local check_pos = vector.new(pos.x + dx, pos.y + dy, pos.z + dz)
                        if get_crop_harvest_info(check_pos) then
                            local success = harvest_and_replant_crop(check_pos, user, itemstack, max_uses)
                            if success and itemstack:get_count() == 0 then
                                return itemstack
                            end
                            break
                        end
                    end
                end
            end
            return itemstack
        else
            harvest_and_replant_crop(pos, user, itemstack, max_uses)
            return itemstack
        end
    end
end

local function make_sickle_place_handler(use_handler)
    return function(itemstack, placer, pointed_thing)
        if pointed_thing and pointed_thing.type == 'node' then
            local node = core.get_node(pointed_thing.under)
            local def = core.registered_nodes[node.name]
            if def and def.on_rightclick and not (placer and placer:get_player_control().sneak) then
                return def.on_rightclick(pointed_thing.under, node, placer, itemstack, pointed_thing) or itemstack
            end
        end
        return use_handler(itemstack, placer, pointed_thing)
    end
end

-- 1. Wood Sickle
local sickle_wood_handler = make_sickle_handler(30, false)
core.register_tool('x_farming:sickle_wood', {
    description = S('Wooden Sickle') .. '\n' ..
        core.colorize(x_farming.colors.gray, S('Harvests mature crops and automatically replants them.')),
    short_description = S('Wooden Sickle'),
    inventory_image = 'x_farming_sickle_wood.png',
    wield_image = 'x_farming_sickle_wood.png',
    groups = { sickle = 1 },
    tool_capabilities = {
        full_punch_interval = 0.5,
        max_drop_level = 0,
        groupcaps = {
            snappy = { times = { [1] = 1.2, [2] = 0.8, [3] = 0.4 }, uses = 30, maxlevel = 1 },
        },
        damage_groups = { fleshy = 1 },
    },
    on_use = sickle_wood_handler,
    on_place = make_sickle_place_handler(sickle_wood_handler),
    sound = { breaks = 'x_farming_tool_breaks' },
    -- MCL
    _mcl_toollike_wield = true,
})

-- 2. Stone Sickle
local sickle_stone_handler = make_sickle_handler(70, false)
core.register_tool('x_farming:sickle_stone', {
    description = S('Stone Sickle') .. '\n' ..
        core.colorize(x_farming.colors.gray, S('Harvests mature crops and automatically replants them.')),
    short_description = S('Stone Sickle'),
    inventory_image = 'x_farming_sickle_stone.png',
    wield_image = 'x_farming_sickle_stone.png',
    groups = { sickle = 1 },
    tool_capabilities = {
        full_punch_interval = 0.5,
        max_drop_level = 0,
        groupcaps = {
            snappy = { times = { [1] = 1.0, [2] = 0.6, [3] = 0.3 }, uses = 70, maxlevel = 1 },
        },
        damage_groups = { fleshy = 2 },
    },
    on_use = sickle_stone_handler,
    on_place = make_sickle_place_handler(sickle_stone_handler),
    sound = { breaks = 'x_farming_tool_breaks' },
    -- MCL
    _mcl_toollike_wield = true,
})

-- 3. Steel Sickle
local sickle_steel_handler = make_sickle_handler(200, false)
core.register_tool('x_farming:sickle_steel', {
    description = S('Steel Sickle') .. '\n' ..
        core.colorize(x_farming.colors.gray, S('Harvests mature crops and automatically replants them.')),
    short_description = S('Steel Sickle'),
    inventory_image = 'x_farming_sickle_steel.png',
    wield_image = 'x_farming_sickle_steel.png',
    groups = { sickle = 1 },
    tool_capabilities = {
        full_punch_interval = 0.5,
        max_drop_level = 0,
        groupcaps = {
            snappy = { times = { [1] = 0.8, [2] = 0.4, [3] = 0.2 }, uses = 200, maxlevel = 2 },
        },
        damage_groups = { fleshy = 3 },
    },
    on_use = sickle_steel_handler,
    on_place = make_sickle_place_handler(sickle_steel_handler),
    sound = { breaks = 'x_farming_tool_breaks' },
    -- MCL
    _mcl_toollike_wield = true,
})

-- 4. Diamond Sickle (3x3 Area Reap)
local sickle_diamond_handler = make_sickle_handler(800, true)
core.register_tool('x_farming:sickle_diamond', {
    description = S('Diamond Sickle') .. '\n' ..
        core.colorize(x_farming.colors.gray, S('Harvests and auto-replants mature crops in a 3x3 area.')),
    short_description = S('Diamond Sickle'),
    inventory_image = 'x_farming_sickle_diamond.png',
    wield_image = 'x_farming_sickle_diamond.png',
    groups = { sickle = 1 },
    tool_capabilities = {
        full_punch_interval = 0.5,
        max_drop_level = 0,
        groupcaps = {
            snappy = { times = { [1] = 0.6, [2] = 0.3, [3] = 0.1 }, uses = 800, maxlevel = 3 },
        },
        damage_groups = { fleshy = 4 },
    },
    on_use = sickle_diamond_handler,
    on_place = make_sickle_place_handler(sickle_diamond_handler),
    sound = { breaks = 'x_farming_tool_breaks' },
    -- MCL
    _mcl_toollike_wield = true,
})


