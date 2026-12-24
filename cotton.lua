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

-- COTTON
x_farming.register_plant('x_farming:cotton', {
    description = S('Cotton Seed') .. '\n' .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 30%'),
    short_description = S('Cotton Seed'),
    paramtype2 = 'meshoptions',
    inventory_image = 'x_farming_cotton_seed.png',
    steps = 8,
    minlight = 13,
    maxlight = 15,
    fertility = { 'grassland' },
    groups = { flammable = 4 },
    place_param2 = 34,
})

-- needed
local cotton_def = {
    description = S('Cotton') .. '\n' .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 50%'),
    short_description = S('Cotton'),
    groups = {
        -- X Farming
        compost = 50,
        -- MCL
        compostability = 50,
    }
}

core.override_item('x_farming:cotton', cotton_def)

-- Crate
x_farming.register_crate('crate_cotton2_3', {
    description = S('Cotton Crate'),
    short_description = S('Cotton Crate'),
    tiles = { 'x_farming_crate_cotton2_3.png' },
    _custom = {
        crate_item = 'x_farming:cotton'
    }
})

-- Medical Bandage
local function use_bandage(itemstack, user)
    if not user or not user:is_player() then
        return itemstack
    end
    local hp = user:get_hp()
    local hp_max = user:get_properties().hp_max or 20
    local needs_hp = hp < hp_max
    local restored_stamina = false

    if core.global_exists('stamina') and stamina.change_saturation then
        stamina.change_saturation(user, 4)
        restored_stamina = true
    end
    if core.global_exists('mcl_sprint') and mcl_sprint.set_stamina then
        local s = mcl_sprint.get_stamina and mcl_sprint.get_stamina(user) or 0
        if s < 20 then
            mcl_sprint.set_stamina(user, math.min(20, s + 4))
            restored_stamina = true
        end
    end

    if needs_hp or restored_stamina then
        if needs_hp then
            user:set_hp(math.min(hp + 3, hp_max))
        end
        local pos = user:get_pos()
        if pos then
            core.sound_play('x_farming_pillow_footstep', { pos = pos, gain = 0.5 }, true)
            core.add_particlespawner({
                amount = 6,
                time = 0.5,
                -- Modern attributes (Luanti v5.6+)
                pos = {
                    min = vector.new(pos.x - 0.3, pos.y + 0.5, pos.z - 0.3),
                    max = vector.new(pos.x + 0.3, pos.y + 1.2, pos.z + 0.3),
                },
                vel = {
                    min = vector.new(-0.1, 0.2, -0.1),
                    max = vector.new(0.1, 0.5, 0.1),
                },
                acc = {
                    min = vector.new(0, 0.1, 0),
                    max = vector.new(0, 0.2, 0),
                },
                exptime = { min = 0.8, max = 1.5 },
                size = { min = 1, max = 2 },
                -- Legacy client fallback (< v5.6)
                minpos = { x = pos.x - 0.3, y = pos.y + 0.5, z = pos.z - 0.3 },
                maxpos = { x = pos.x + 0.3, y = pos.y + 1.2, z = pos.z + 0.3 },
                minvel = { x = -0.1, y = 0.2, z = -0.1 },
                maxvel = { x = 0.1, y = 0.5, z = 0.1 },
                minacc = { x = 0, y = 0.1, z = 0 },
                maxacc = { x = 0, y = 0.2, z = 0 },
                minexptime = 0.8,
                maxexptime = 1.5,
                minsize = 1,
                maxsize = 2,
                texture = 'x_farming_x_bonemeal_particles.png',
            })
        end
        if not core.is_creative_enabled(user:get_player_name()) then
            itemstack:take_item()
        end
    end
    return itemstack
end

local bandage_def = {
    description = S('Medical Bandage') .. '\n'
        .. core.colorize(x_farming.colors.red, S('Heals 3 HP and restores stamina upon use.')),
    short_description = S('Medical Bandage'),
    inventory_image = 'x_farming_bandage.png',
    wield_image = 'x_farming_bandage.png',
    stack_max = 64,
    groups = {
        craftitem = 1,
        flammable = 2,
    },
    on_use = function(itemstack, user, pointed_thing)
        return use_bandage(itemstack, user)
    end,
    on_secondary_use = function(itemstack, user, pointed_thing)
        return use_bandage(itemstack, user)
    end,
}

core.register_craftitem('x_farming:bandage', bandage_def)

-- Canvas / Tarp Block
core.register_node('x_farming:canvas', {
    description = S('Canvas Block') .. '\n'
        .. core.colorize(x_farming.colors.gray, S('Sturdy woven fabric block crafted from cotton.')),
    short_description = S('Canvas Block'),
    tiles = { 'x_farming_canvas.png' },
    groups = {
        snappy = 2,
        choppy = 2,
        oddly_breakable_by_hand = 3,
        flammable = 3,
        wool = 1,
        cloth = 1,
        -- MCL
        handy = 1,
        shearsy_wool = 1,
        fire_encouragement = 30,
        fire_flammability = 60,
        building_block = 1,
    },
    _mcl_hardness = 0.8,
    _mcl_blast_resistance = 0.8,
    sounds = x_farming.node_sound_pillow_defaults(),
})

x_farming.register_crop_deduplication({
    category = 'cotton',
    x_name = 'x_farming:cotton',
    x_seed = 'x_farming:seed_cotton',
    mtg_name = 'farming:cotton',
    mtg_seed = 'farming:seed_cotton',
    mtg_stage_prefix = 'farming:cotton_',
    steps = 8,
})

x_farming.register_item_deduplication('cotton', {
    x_name = 'x_farming:string',
    mtg_name = 'farming:string',
    mcl_name = 'mcl_mobitems:string',
})

if x_farming.should_deduplicate('cotton') and core.registered_nodes['x_farming:crate_cotton_3'] then
    core.register_alias_force('x_farming:crate_cotton2_3', 'x_farming:crate_cotton_3')
end

x_farming.asuna.disabled_decoration(function()
    local deco_place_on = {}
    local deco_biomes = {}

    -- MTG
    if core.get_modpath('default') then
        table.insert(deco_place_on, 'default:dry_dirt_with_dry_grass')
        table.insert(deco_biomes, 'savanna')
    end

    -- Everness
    if core.get_modpath('everness') then
        table.insert(deco_place_on, 'everness:dry_dirt_with_dry_grass')
        table.insert(deco_biomes, 'everness:baobab_savanna')
    end

    -- MCL
    if core.get_modpath('mcl_core') then
        table.insert(deco_place_on, 'mcl_core:dirt_with_grass')
        table.insert(deco_biomes, 'Savanna')
    end

    if next(deco_place_on) and next(deco_biomes) then
        core.register_decoration({
            name = 'x_farming:cotton',
            deco_type = 'simple',
            place_on = deco_place_on,
            sidelen = 16,
            noise_params = {
                offset = -0.1,
                scale = 0.1,
                spread = { x = 50, y = 50, z = 50 },
                seed = 4242,
                octaves = 3,
                persist = 0.7
            },
            biomes = deco_biomes,
            y_max = 31000,
            y_min = 1,
            decoration = {
                'x_farming:cotton_5',
                'x_farming:cotton_6',
                'x_farming:cotton_7',
                'x_farming:cotton_8'
            },
            param2 = 42,
        })
    end
end)
