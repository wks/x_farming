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

-- STRAWBERRY
x_farming.register_plant('x_farming:strawberry', {
    description = S('Strawberry Seed') .. '\n' .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 30%'),
    short_description = S('Strawberry Seed'),
    paramtype2 = 'meshoptions',
    inventory_image = 'x_farming_strawberry_seed.png',
    steps = 4,
    minlight = 13,
    maxlight = 15,
    fertility = { 'grassland' },
    groups = { flammable = 4 },
    place_param2 = 0
})

-- needed
local strawberry_def = {
    description = S('Strawberry') .. '\n' .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 30%') .. '\n'
        .. core.colorize(x_farming.colors.brown, S('Hunger') .. ': 2') .. '\n'
        .. core.colorize(x_farming.colors.gray, S('Sweet red berry. Can be eaten raw or used in jams, pies, and bowls.')),
    groups = {
        food = 2,
        eatable = 2,
        fruit = 1,
        food_fruit = 1,
        food_berry = 1,
        flammable = 2,
        -- X Farming
        compost = 30,
        -- MCL
        compostability = 30
    },
    _mcl_saturation = 1.2,
    short_description = S('Strawberry'),
    on_use = core.item_eat(2),
    on_secondary_use = core.item_eat(2),
}

core.override_item('x_farming:strawberry', strawberry_def)

---crate
x_farming.register_crate('crate_strawberry_3', {
    description = S('Strawberry Crate'),
    short_description = S('Strawberry Crate'),
    tiles = { 'x_farming_crate_strawberry_3.png' },
    _custom = {
        crate_item = 'x_farming:strawberry'
    }
})

local empty_bottle = x_farming.vessels and 'vessels:glass_bottle' or 'x_farming:glass_bottle'

-- Strawberry Jam
local jam_strawberry_def = {
    description = S('Strawberry Jam') .. '\n'
        .. core.colorize(x_farming.colors.brown, S('Hunger') .. ': 4') .. '\n'
        .. core.colorize(x_farming.colors.gray, S('Sweet homemade preserve. Returns an empty glass bottle when consumed.')),
    short_description = S('Strawberry Jam'),
    inventory_image = 'x_farming_jam_strawberry.png',
    wield_image = 'x_farming_jam_strawberry.png',
    groups = {
        vessel = 1,
        food = 3,
        eatable = 4,
        can_eat_when_full = 1,
    },
    _mcl_saturation = 3.0,
    on_use = core.item_eat(4, empty_bottle),
    on_secondary_use = core.item_eat(4, empty_bottle),
}

core.register_craftitem('x_farming:jam_strawberry', jam_strawberry_def)
core.register_alias('x_farming:strawberry_jam', 'x_farming:jam_strawberry')

-- Chocolate-Covered Strawberry
local chocolate_strawberry_def = {
    description = S('Chocolate-Covered Strawberry') .. '\n' .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 65%') .. '\n'
        .. core.colorize(x_farming.colors.brown, S('Hunger') .. ': 4') .. '\n'
        .. core.colorize(x_farming.colors.gray, S('Fresh strawberry dipped in rich chocolate.')),
    short_description = S('Chocolate-Covered Strawberry'),
    inventory_image = 'x_farming_chocolate_strawberry.png',
    groups = {
        food = 2,
        eatable = 4,
        compostability = 65,
        compost = 65,
        flammable = 2,
    },
    _mcl_saturation = 5.0,
    on_use = core.item_eat(4),
    on_secondary_use = core.item_eat(4),
}

core.register_craftitem('x_farming:chocolate_strawberry', chocolate_strawberry_def)
core.register_alias('x_farming:strawberry_chocolate', 'x_farming:chocolate_strawberry')

-- Fruit Bowl
local fruit_bowl_def = {
    description = S('Fruit Bowl') .. '\n' .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 85%') .. '\n'
        .. core.colorize(x_farming.colors.brown, S('Hunger') .. ': 7') .. '\n'
        .. core.colorize(x_farming.colors.gray, S('Refreshing mix of fresh fruits. Returns an empty bowl when consumed.')),
    short_description = S('Fruit Bowl'),
    inventory_image = 'x_farming_fruit_bowl.png',
    wield_image = 'x_farming_fruit_bowl.png',
    groups = {
        food = 2,
        eatable = 7,
        compostability = 85,
        compost = 85,
        flammable = 2,
    },
    _mcl_saturation = 7.0,
    on_use = core.item_eat(7, 'x_farming:bowl'),
    on_secondary_use = core.item_eat(7, 'x_farming:bowl'),
}

core.register_craftitem('x_farming:fruit_bowl', fruit_bowl_def)

x_farming.asuna.disabled_decoration(function()
    local deco_place_on = {}
    local deco_biomes = {}

    -- MTG
    if core.get_modpath('default') then
        table.insert(deco_place_on, 'default:dirt_with_coniferous_litter')
        table.insert(deco_place_on, 'default:dirt_with_grass')
        table.insert(deco_biomes, 'coniferous_forest')
        table.insert(deco_biomes, 'deciduous_forest')
        table.insert(deco_biomes, 'taiga')
    end

    -- Everness
    if core.get_modpath('everness') then
        table.insert(deco_place_on, 'everness:dirt_with_crystal_grass')
        table.insert(deco_biomes, 'everness:crystal_forest')
    end

    -- MCL
    if core.get_modpath('mcl_core') then
        table.insert(deco_place_on, 'mcl_core:podzol')
        table.insert(deco_place_on, 'mcl_core:dirt_with_grass')
        table.insert(deco_biomes, 'MegaSpruceTaiga')
        table.insert(deco_biomes, 'MegaTaiga')
        table.insert(deco_biomes, 'Taiga')
        table.insert(deco_biomes, 'TaigaHills')
        table.insert(deco_biomes, 'Forest')
        table.insert(deco_biomes, 'ForestHills')
        table.insert(deco_biomes, 'BirchForest')
        table.insert(deco_biomes, 'BirchForestHills')
        table.insert(deco_biomes, 'RoofedForest')
    end

    if next(deco_place_on) and next(deco_biomes) then
        core.register_decoration({
            name = 'x_farming:strawberry',
            deco_type = 'simple',
            place_on = deco_place_on,
            sidelen = 16,
            noise_params = {
                offset = 0,
                scale = 0.01,
                spread = { x = 100, y = 100, z = 100 },
                seed = 2,
                octaves = 3,
                persist = 0.7
            },
            biomes = deco_biomes,
            y_max = 31000,
            y_min = 1,
            decoration = {
                'x_farming:strawberry_1',
                'x_farming:strawberry_2',
                'x_farming:strawberry_3',
                'x_farming:strawberry_4',
            },
        })
    end
end)
