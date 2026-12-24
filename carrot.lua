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
local minlight = 13
local maxlight = 15

-- carrot
x_farming.register_plant('x_farming:carrot', {
    description = S('Planting Carrot') .. '\n' .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 30%'),
    short_description = S('Planting Carrot'),
    paramtype2 = 'meshoptions',
    inventory_image = 'x_farming_carrot_seed.png',
    steps = 8,
    minlight = minlight,
    maxlight = maxlight,
    fertility = { 'grassland' },
    groups = { flammable = 4, compost = 65 },
    place_param2 = 3,
})

-- needed
local carrot_def = {
    description = S('Carrot') .. '\n' .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 65%') .. '\n'
        .. core.colorize(x_farming.colors.brown, S('Hunger') .. ': 3') .. '\n'
        .. core.colorize(x_farming.colors.gray, S('Can be eaten or planted directly on farmland.')),
    short_description = S('Carrot'),
    groups = {
        -- X Farming
        compost = 65,
        -- MCL
        food = 2,
        eatable = 1,
        compostability = 65
    },
    _mcl_saturation = 3.6,
    _mcl_blast_resistance = 0,
}

carrot_def.on_use = core.item_eat(3)

carrot_def.on_place = function(itemstack, placer, pointed_thing)
    if not pointed_thing or pointed_thing.type ~= 'node' then
        return nil
    end
    local under = pointed_thing.under
    local node = core.get_node(under)
    local udef = core.registered_nodes[node.name]
    if udef and udef.on_rightclick and
        not (placer and placer:is_player() and
        placer:get_player_control().sneak)
    then
        return udef.on_rightclick(under, node, placer, itemstack, pointed_thing) or itemstack
    end

    if core.get_modpath('mcl_farming') and mcl_farming and mcl_farming.place_seed then
        local new = mcl_farming:place_seed(itemstack, placer, pointed_thing, 'mcl_farming:carrot_1')
        if new then
            if core.get_modpath('mcl_hunger') and mcl_hunger and mcl_hunger.prevent_eating then
                mcl_hunger.prevent_eating(placer)
            end
            return new
        end
        return nil
    end

    local pt = pointed_thing
    if pt.above.y ~= pt.under.y + 1 then
        return nil
    end
    local above = core.get_node(pt.above)
    if not core.registered_nodes[above.name] or not core.registered_nodes[above.name].buildable_to then
        return nil
    end
    if core.get_item_group(under.name, 'soil') < 2
        and not string.find(under.name, 'mcl_farming:soil')
        and under.name ~= 'x_farming:silt_loam_soil'
    then
        return nil
    end

    return x_farming.place_seed(itemstack, placer, pointed_thing, 'x_farming:seed_carrot')
end

core.override_item('x_farming:carrot', carrot_def)

-- Golden carrot
local golden_carrot_def = {
    description = S('Golden Carrot') .. '\n' .. core.colorize(x_farming.colors.brown, S('Hunger') .. ': 10')
        .. '\n' .. core.colorize(x_farming.colors.gray, S('Golden vegetable with exceptional nourishment and healing.')),
    short_description = S('Golden Carrot'),
    inventory_image = 'x_farming_carrot_golden.png',
    wield_image = 'x_farming_carrot_golden.png',
    groups = {
        -- MCL
        food = 2,
        eatable = 1,
    },
    _mcl_saturation = 14.4,
    on_use = core.item_eat(10),
}

if x_farming.hbhunger or x_farming.hunger_ng then
    golden_carrot_def.description = golden_carrot_def.description .. '\n' .. core.colorize(x_farming.colors.red, S('Heal') .. ': 10')
end

core.register_craftitem('x_farming:carrot_golden', golden_carrot_def)
core.register_alias('x_farming:golden_carrot', 'x_farming:carrot_golden')

---crate
x_farming.register_crate('crate_carrot_3', {
    description = S('Carrot Crate'),
    short_description = S('Carrot Crate'),
    tiles = { 'x_farming_crate_carrot_3.png' },
    _custom = {
        crate_item = 'x_farming:carrot'
    }
})

x_farming.register_crop_deduplication({
    x_name = 'x_farming:carrot',
    x_seed = 'x_farming:seed_carrot',
    mtg_name = 'farming:carrot',
    mtg_seed = { 'farming:seed_carrot', 'farming:carrot' },
    mtg_stage_prefix = 'farming:carrot_',
    mcl_name = { 'mcl_farming:carrot_item', 'mcl_farming:carrot' },
    mcl_seed = { 'mcl_farming:carrot_item', 'mcl_farming:carrot' },
    mcl_stages = { 'mcl_farming:carrot_1', 'mcl_farming:carrot_2', 'mcl_farming:carrot_3', 'mcl_farming:carrot_4', 'mcl_farming:carrot_5', 'mcl_farming:carrot_6', 'mcl_farming:carrot_7', 'mcl_farming:carrot' },
    mcl_node = 'mcl_farming:carrots',
    steps = 8,
})

x_farming.register_item_deduplication('food', {
    x_name = 'x_farming:carrot_golden',
    mcl_name = 'mcl_farming:carrot_item_gold',
})

x_farming.asuna.disabled_decoration(function()
    local deco_place_on = {}
    local deco_biomes = {}

    -- MTG
    if core.get_modpath('default') then
        table.insert(deco_place_on, 'default:dirt_with_grass')
        table.insert(deco_biomes, 'grassland')
    end

    -- Everness
    if core.get_modpath('everness') then
        table.insert(deco_place_on, 'everness:dirt_with_coral_grass')
        table.insert(deco_biomes, 'everness:coral_forest')
    end

    -- MCL
    if core.get_modpath('mcl_core') then
        table.insert(deco_place_on, 'mcl_core:dirt_with_grass')
        table.insert(deco_biomes, 'Plains')
    end

    if next(deco_place_on) and next(deco_biomes) then
        core.register_decoration({
            name = 'x_farming:carrot',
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
                'x_farming:carrot_5',
                'x_farming:carrot_6',
                'x_farming:carrot_7',
                'x_farming:carrot_8',
            },
            param2 = 3,
        })
    end
end)
