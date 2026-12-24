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
local minlight = 0
local maxlight = 15

-- OBSIDIAN WART
x_farming.register_plant('x_farming:obsidian_wart', {
    description = S('Obsidian Wart Seed') .. '\n' .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 30%') .. '\n'
        .. core.colorize(x_farming.colors.gray, S('Plant on tilled obsidian soil hydrated by water.')),
    short_description = S('Obsidian Wart Seed'),
    paramtype2 = 'meshoptions',
    inventory_image = 'x_farming_obsidian_wart_seed.png',
    steps = 6,
    minlight = minlight,
    maxlight = maxlight,
    fertility = { 'underground' },
    groups = { flammable = 4 },
    place_param2 = 3
})

-- needed
core.override_item('x_farming:obsidian_wart', {
    description = S('Obsidian Wart') .. '\n' .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 65%') .. '\n'
        .. core.colorize(x_farming.colors.gray, S('Harvested from obsidian wart crops grown on tilled obsidian.')),
    short_description = S('Obsidian Wart'),
    groups = {
        -- X Farming
        compost = 65,
        -- MCL
        compostability = 65
    },
})

local obsidian_soil_def
local obsidian_extra_def

---Configures a base obsidian node for hoe tilling while preserving existing groups.
---@param soil_def { base: string, dry: string, wet: string }
---@param extra_def table<string, any>|nil
local function configure_obsidian_base(soil_def, extra_def)
    local nodename = soil_def.base
    local def = core.registered_nodes[nodename]
    if not def then
        return
    end

    local groups = table.copy(def.groups or {})
    groups.soil = nil
    groups.obsidian_soil_base = 1
    groups.underground = 1

    local override = {
        groups = groups,
        soil = table.copy(soil_def),
    }

    if extra_def then
        for k, v in pairs(extra_def) do
            override[k] = v
        end
    end

    core.override_item(nodename, override)
end

local mcl_obsidian_extra = {
    _on_hoe_place = function(itemstack, placer, pointed_thing)
        if not pointed_thing or pointed_thing.type ~= 'node' or not pointed_thing.under then
            return nil
        end
        local pos = pointed_thing.under
        local above_pos = { x = pos.x, y = pos.y + 1, z = pos.z }
        local player_name = placer and placer:is_player() and placer:get_player_name() or ''
        if core.is_protected(pos, player_name) then
            core.record_protection_violation(pos, player_name)
            return itemstack, true
        end
        if core.is_protected(above_pos, player_name) then
            core.record_protection_violation(above_pos, player_name)
            return itemstack, true
        end
        if core.get_node(above_pos).name == 'air' then
            core.set_node(pos, { name = 'x_farming:mcl_obsidian_soil' })
            core.sound_play('x_farming_dirt_hit', { pos = pos, gain = 0.3, max_hear_distance = 16 }, true)
            return itemstack, false
        end
        return nil
    end,
}

if core.get_modpath('default') then
    obsidian_soil_def = {
        base = 'default:obsidian',
        dry = 'x_farming:obsidian_soil',
        wet = 'x_farming:obsidian_soil_wet',
    }

    -- default obsidian
    configure_obsidian_base(obsidian_soil_def)

    -- obsidian - soil
    core.register_node('x_farming:obsidian_soil', {
        description = S('Obsidian Soil'),
        short_description = S('Obsidian Soil'),
        drop = 'default:obsidian',
        tiles = { 'x_farming_obsidian_soil.png', 'default_obsidian.png' },
        groups = { cracky = 1, level = 2, soil = 2, underground = 1, field = 1, not_in_creative_inventory = 1 },
        sounds = x_farming.node_sound_stone_defaults(),
        soil = table.copy(obsidian_soil_def),
    })

    -- obsidian - soil - wet
    core.register_node('x_farming:obsidian_soil_wet', {
        description = S('Wet Obsidian Soil'),
        short_description = S('Wet Obsidian Soil'),
        drop = 'default:obsidian',
        tiles = { 'x_farming_obsidian_soil_wet.png', 'default_obsidian.png^x_farming_soil_wet_side.png' },
        groups = { cracky = 1, level = 2, soil = 3, wet = 1, underground = 1, field = 1, not_in_creative_inventory = 1 },
        sounds = x_farming.node_sound_stone_defaults(),
        soil = table.copy(obsidian_soil_def),
    })
elseif core.get_modpath('mcl_core') then
    obsidian_soil_def = {
        base = 'mcl_core:obsidian',
        dry = 'x_farming:mcl_obsidian_soil',
        wet = 'x_farming:mcl_obsidian_soil_wet',
    }
    obsidian_extra_def = mcl_obsidian_extra

    -- mcl_core obsidian
    configure_obsidian_base(obsidian_soil_def, obsidian_extra_def)

    -- mcl_core obsidian - soil
    core.register_node('x_farming:mcl_obsidian_soil', {
        description = S('Obsidian Soil'),
        short_description = S('Obsidian Soil'),
        drop = 'mcl_core:obsidian',
        tiles = { 'x_farming_obsidian_soil.png', 'default_obsidian.png' },
        groups = {
            pickaxey = 5,
            building_block = 1,
            material_stone = 1,
            soil = 2,
            field = 1,
            not_in_creative_inventory = 1,
            underground = 1
        },
        sounds = x_farming.node_sound_stone_defaults(),
        soil = table.copy(obsidian_soil_def),
        _mcl_blast_resistance = 1200,
        _mcl_hardness = 50,
    })

    -- mcl_core obsidian - soil - wet
    core.register_node('x_farming:mcl_obsidian_soil_wet', {
        description = S('Wet Obsidian Soil'),
        short_description = S('Wet Obsidian Soil'),
        drop = 'mcl_core:obsidian',
        tiles = { 'x_farming_obsidian_soil_wet.png', 'default_obsidian.png^x_farming_soil_wet_side.png' },
        groups = {
            pickaxey = 5,
            building_block = 1,
            material_stone = 1,
            soil = 3,
            wet = 1,
            field = 1,
            not_in_creative_inventory = 1,
            underground = 1
        },
        sounds = x_farming.node_sound_stone_defaults(),
        soil = table.copy(obsidian_soil_def),
        _mcl_blast_resistance = 1200,
        _mcl_hardness = 50,
    })
end

--
-- Nodes
--
core.register_node('x_farming:wart_block', {
    description = S('Wart Block') .. '\n' .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 85%'),
    short_description = S('Wart Block'),
    tiles = { 'x_farming_wart_block.png' },
    groups = {
        -- MTG
        cracky = 3,
        compost = 85,
        -- MCL
        pickaxey = 1,
        sandstone = 1,
        normal_sandstone = 1,
        building_block = 1,
        material_stone = 1,
    },
    sounds = x_farming.node_sound_stone_defaults(),
    _mcl_blast_resistance = 0.8,
    _mcl_hardness = 0.8,
})

core.register_node('x_farming:wartrack', {
    description = S('Wartrack'),
    short_description = S('Wartrack'),
    tiles = { 'x_farming_wartrack.png' },
    groups = {
        -- MTG
        cracky = 3,
        -- MCL
        -- MCL
        pickaxey = 1,
        sandstone = 1,
        normal_sandstone = 1,
        building_block = 1,
        material_stone = 1,
        -- ALL
        stone = 1
    },
    sounds = x_farming.node_sound_stone_defaults(),
    _mcl_blast_resistance = 0.8,
    _mcl_hardness = 0.8,
})

core.register_node('x_farming:wart_brick_block', {
    description = S('Wart Brick Block'),
    short_description = S('Wart Brick Block'),
    tiles = { 'x_farming_wart_brick_block.png' },
    groups = {
        -- MTG
        cracky = 2,
        -- MCL
        -- MCL
        pickaxey = 1,
        sandstone = 1,
        normal_sandstone = 1,
        building_block = 1,
        material_stone = 1,
        -- ALL
        stone = 1
    },
    sounds = x_farming.node_sound_stone_defaults(),
    _mcl_blast_resistance = 0.8,
    _mcl_hardness = 0.8,
})

core.register_node('x_farming:wart_red_brick_block', {
    description = S('Wart Red Brick Block'),
    short_description = S('Wart Red Brick Block'),
    tiles = { 'x_farming_wart_red_brick_block.png' },
    groups = {
        -- MTG
        cracky = 2,
        -- MCL
        -- MCL
        pickaxey = 1,
        sandstone = 1,
        normal_sandstone = 1,
        building_block = 1,
        material_stone = 1,
        -- ALL
        stone = 1
    },
    sounds = x_farming.node_sound_stone_defaults(),
    _mcl_blast_resistance = 0.8,
    _mcl_hardness = 0.8,
})

--
-- Register Wart stairs and slabs
--
if core.get_modpath('stairs') then
    stairs.register_stair_and_slab(
        'wart_block',
        'x_farming:wart_block',
        { cracky = 3 },
        { 'x_farming_wart_block.png' },
        S('Wart Block Stair'),
        S('Wart Block Slab'),
        x_farming.node_sound_stone_defaults()
    )

    stairs.register_stair_and_slab(
        'wart_brick_block',
        'x_farming:wart_brick_block',
        { cracky = 2 },
        { 'x_farming_wart_brick_block.png' },
        S('Wart Brick Stair'),
        S('Wart Brick Slab'),
        x_farming.node_sound_stone_defaults()
    )

    stairs.register_stair_and_slab(
        'wart_red_brick_block',
        'x_farming:wart_red_brick_block',
        { cracky = 2 },
        { 'x_farming_wart_red_brick_block.png' },
        S('Wart Red Brick Stair'),
        S('Wart Red Brick Slab'),
        x_farming.node_sound_stone_defaults()
    )

    stairs.register_stair_and_slab(
        'wartrack',
        'x_farming:wartrack',
        { cracky = 3 },
        { 'x_farming_wartrack.png' },
        S('Wartrack Stair'),
        S('Wartrack Slab'),
        x_farming.node_sound_stone_defaults()
    )
end

if core.get_modpath('mcl_stairs') then
    mcl_stairs.register_stair_and_slab(
        'x_farming_wart_block',
        'x_farming:wart_block',
        {
            -- MCL
            pickaxey = 1,
            sandstone = 1,
            normal_sandstone = 1,
            building_block = 1,
            material_stone = 1,
        },
        { 'x_farming_wart_block.png' },
        S('Wart Block Stair'),
        S('Wart Block Slab'),
        x_farming.node_sound_stone_defaults(),
        6,
        2,
        S('Double Wart Block Slab'),
        nil
    )

    mcl_stairs.register_stair_and_slab(
        'x_farming_wart_brick_block',
        'x_farming:wart_brick_block',
        {
            -- MCL
            pickaxey = 1,
            sandstone = 1,
            normal_sandstone = 1,
            building_block = 1,
            material_stone = 1,
        },
        { 'x_farming_wart_brick_block.png' },
        S('Wart Brick Stair'),
        S('Wart Brick Slab'),
        x_farming.node_sound_stone_defaults(),
        6,
        2,
        S('Double Wart Brick Slab'),
        nil
    )

    mcl_stairs.register_stair_and_slab(
        'x_farming_wart_red_brick_block',
        'x_farming:wart_red_brick_block',
        {
            -- MCL
            pickaxey = 1,
            sandstone = 1,
            normal_sandstone = 1,
            building_block = 1,
            material_stone = 1,
        },
        { 'x_farming_wart_red_brick_block.png' },
        S('Wart Red Brick Stair'),
        S('Wart Red Brick Slab'),
        x_farming.node_sound_stone_defaults(),
        6,
        2,
        S('Double Wart Red Brick Slab'),
        nil
    )

    mcl_stairs.register_stair_and_slab(
        'x_farming_wartrack',
        'x_farming:wartrack',
        {
            -- MCL
            pickaxey = 1,
            sandstone = 1,
            normal_sandstone = 1,
            building_block = 1,
            material_stone = 1,
        },
        { 'x_farming_wartrack.png' },
        S('Wartrack Stair'),
        S('Wartrack Slab'),
        x_farming.node_sound_stone_defaults(),
        6,
        2,
        S('Double Wartrack Slab'),
        nil
    )
end

core.register_craftitem('x_farming:wart_brick', {
    description = S('Wart Brick'),
    short_description = S('Wart Brick'),
    inventory_image = 'x_farming_wart_brick.png',
    groups = { craftitem = 1 },
})

core.register_node('x_farming:obsidian_wart_decor', {
    description = S('Obsidian Wart'),
    short_description = S('Obsidian Wart'),
    drawtype = 'plantlike_rooted',
    waving = 1,
    paramtype = 'light',
    tiles = { 'default_obsidian.png' },
    special_tiles = { { name = 'x_farming_obsidian_wart_6.png', tileable_vertical = true } },
    inventory_image = 'x_farming_obsidian_wart_6.png',
    groups = {
        -- MTG
        snappy = 3,
        not_in_creative_inventory = 1,
        -- MCL
        handy = 1,
        shearsy = 1,
        deco_block = 1,
        dig_by_water = 1,
        destroy_by_lava_flow = 1,
        dig_by_piston = 1
    },
    light_source = 4,
    selection_box = {
        type = 'fixed',
        fixed = {
            { -0.5, -0.5, -0.5, 0.5, 0.5, 0.5 },
            { -4 / 16, 0.5, -4 / 16, 4 / 16, 1.5, 4 / 16 },
        },
    },
    node_dig_prediction = 'default:obsidian',
    node_placement_prediction = '',
    -- MCL
    _mcl_blast_resistance = 0,
    _mcl_hardness = 0,
    sounds = x_farming.node_sound_stone_defaults({
        dig = { name = 'default_dig_snappy', gain = 0.2 },
        dug = { name = 'default_grass_footstep', gain = 0.25 },
    }),
    drop = {
        items = {
            { items = { 'x_farming:obsidian_wart' }, rarity = 1 },
            { items = { 'x_farming:obsidian_wart' }, rarity = 2 },
            { items = { 'x_farming:seed_obsidian_wart' }, rarity = 1 },
            { items = { 'x_farming:seed_obsidian_wart' }, rarity = 2 }
        }
    },

    after_destruct = function(pos, oldnode)
        core.set_node(pos, { name = 'default:obsidian' })
    end,
})

---crate
x_farming.register_crate('crate_obsidian_wart_3', {
    description = S('Obsidian Wart Crate'),
    short_description = S('Obsidian Wart Crate'),
    tiles = { 'x_farming_crate_obsidian_wart_3.png' },
    _custom = {
        crate_item = 'x_farming:obsidian_wart'
    }
})

x_farming.asuna.disabled_decoration(function()
    if obsidian_soil_def then
        local base_name = obsidian_soil_def.base
        local def = core.registered_nodes[base_name]
        if def and (
            core.get_item_group(base_name, 'obsidian_soil_base') ~= 1
            or core.get_item_group(base_name, 'soil') ~= 0
            or not def.soil
            or (obsidian_extra_def and obsidian_extra_def._on_hoe_place and not def._on_hoe_place)
        ) then
            configure_obsidian_base(obsidian_soil_def, obsidian_extra_def)
        end
    end

    if core.get_modpath('farming') and core.global_exists('farming') and farming.hoe_on_use then
        local old_farming_hoe_on_use = farming.hoe_on_use
        farming.hoe_on_use = function(itemstack, user, pointed_thing, uses)
            if pointed_thing and pointed_thing.type == 'node' and pointed_thing.under then
                local under = core.get_node(pointed_thing.under)
                if core.get_item_group(under.name, 'obsidian_soil_base') == 1 then
                    return x_farming.hoe_on_use(itemstack, user, pointed_thing, uses)
                end
            end
            return old_farming_hoe_on_use(itemstack, user, pointed_thing, uses)
        end
    end

    if core.get_modpath('x_obsidianmese') and core.global_exists('x_obsidianmese') and x_obsidianmese.hoe_on_use then
        local old_obsidianmese_hoe_on_use = x_obsidianmese.hoe_on_use
        x_obsidianmese.hoe_on_use = function(itemstack, user, pointed_thing)
            if pointed_thing and pointed_thing.type == 'node' and pointed_thing.under then
                local under_pos = pointed_thing.under
                local under = core.get_node(under_pos)
                if core.get_item_group(under.name, 'obsidian_soil_base') == 1 then
                    local above_pos = { x = under_pos.x, y = under_pos.y + 1, z = under_pos.z }
                    local above = core.get_node(above_pos)
                    local under_def = core.registered_nodes[under.name]
                    local player_name = user and user:is_player() and user:get_player_name() or ''
                    if core.is_protected(under_pos, player_name) then
                        core.record_protection_violation(under_pos, player_name)
                        return
                    end
                    if core.is_protected(above_pos, player_name) then
                        core.record_protection_violation(above_pos, player_name)
                        return
                    end
                    if above.name == 'air' and under_def and under_def.soil and under_def.soil.dry and under_def.soil.wet then
                        core.set_node(under_pos, { name = under_def.soil.dry })
                        core.sound_play('x_farming_dirt_hit', {
                            pos = under_pos,
                            gain = 0.5,
                            max_hear_distance = 16,
                        }, true)
                        core.add_particlespawner({
                            amount = 10,
                            time = 0.5,
                            pos = {
                                min = vector.new(above_pos.x - 0.4, above_pos.y - 0.5, above_pos.z - 0.4),
                                max = vector.new(above_pos.x + 0.4, above_pos.y - 0.4, above_pos.z + 0.4),
                            },
                            vel = {
                                min = vector.new(0, 1, 0),
                                max = vector.new(0, 2, 0),
                            },
                            acc = {
                                min = vector.new(0, -8, 0),
                                max = vector.new(0, -4, 0),
                            },
                            exptime = { min = 1, max = 1.5 },
                            size = { min = 1, max = 2 },
                            minpos = { x = above_pos.x - 0.4, y = above_pos.y - 0.5, z = above_pos.z - 0.4 },
                            maxpos = { x = above_pos.x + 0.4, y = above_pos.y - 0.4, z = above_pos.z + 0.4 },
                            minvel = { x = 0, y = 1, z = 0 },
                            maxvel = { x = 0, y = 2, z = 0 },
                            minacc = { x = 0, y = -8, z = 0 },
                            maxacc = { x = 0, y = -4, z = 0 },
                            minexptime = 1,
                            maxexptime = 1.5,
                            minsize = 1,
                            maxsize = 2,
                            node = { name = under_def.soil.dry },
                            collisiondetection = true,
                            object_collision = true,
                        })
                    end
                    return
                end
            end
            return old_obsidianmese_hoe_on_use(itemstack, user, pointed_thing)
        end
    end

    if core.get_modpath('magma_conduits') then
        for i = 1, #core.registered_abms do
            local abm = core.registered_abms[i]
            if abm.label == 'soil burning' and abm.action then
                local old_action = abm.action
                abm.action = function(pos, node, ...)
                    local current = node or core.get_node(pos)
                    if core.get_item_group(current.name, 'underground') > 0 then
                        return
                    end
                    return old_action(pos, node, ...)
                end
            end
        end
    end

    core.register_decoration({
        name = 'x_farming:obsidian_wart_decor',
        deco_type = 'simple',
        place_offset_y = -1,
        place_on = { 'default:stone' },
        sidelen = 16,
        noise_params = {
            offset = -0.1,
            scale = 0.1,
            spread = { x = 50, y = 50, z = 50 },
            seed = 4242,
            octaves = 3,
            persist = 0.7
        },
        y_max = -1000,
        y_min = -31000,
        flags = 'force_placement, all_floors',
        decoration = { 'x_farming:obsidian_wart_decor' },
    })
end)
