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

--
-- Craft items
--

local S = core.get_translator(core.get_current_modname())

-- Flour

core.register_craftitem('x_farming:flour', {
    description = S('Barley Flour') .. '\n' ..
        core.colorize(x_farming.colors.gray, S('Ground grain used for baking bread, pies, and pastries.')),
    short_description = S('Barley Flour'),
    inventory_image = 'x_farming_flour.png',
    groups = { food_flour = 1, flammable = 1 },
})

-- Bread

local bread_def = {
    description = S('Barley Bread') .. '\n' .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 85%') .. '\n'
        .. core.colorize(x_farming.colors.brown, S('Hunger') .. ': 5'),
    short_description = S('Barley Bread'),
    inventory_image = 'x_farming_bread.png',
    groups = {
        -- MTG
        food_bread = 1,
        flammable = 2,
        -- MCL
        food = 2,
        eatable = 5,
        compostability = 85
    },
    _mcl_saturation = 6.0,
}

bread_def.on_use = core.item_eat(5)

if core.get_modpath('mcl_farming') then
    bread_def.on_secondary_use = core.item_eat(5)
end

core.register_craftitem('x_farming:bread', bread_def)

-- String
core.register_craftitem('x_farming:string', {
    description = S('Cotton String') .. '\n' ..
        core.colorize(x_farming.colors.gray, S('Spun from cotton fibers; used to craft fishing line, bows, and ropes.')),
    short_description = S('Cotton String'),
    inventory_image = 'x_farming_string.png',
    groups = { flammable = 2 },
})

-- Soup Bowl
core.register_craftitem('x_farming:bowl', {
    description = S('Empty Soup Bowl') .. '\n' ..
        core.colorize(x_farming.colors.gray, S('Used to serve soups, stews, and fruit bowls.')),
    short_description = S('Empty Soup Bowl'),
    inventory_image = 'x_farming_bowl.png',
})

-- Bottle Water
core.register_craftitem('x_farming:bottle_water', {
    description = S('Water Bottle') .. '\n' ..
        core.colorize(x_farming.colors.gray, S('Fresh water used in cooking and baking recipes.')),
    short_description = S('Water Bottle'),
    inventory_image = 'x_farming_bottle_water.png',
    wield_image = 'x_farming_bottle_water.png',
    groups = { vessel = 1 },
})

core.register_alias('x_farming:water_bottle', 'x_farming:bottle_water')

-- Bottle Honey
local bottle_honey_def = {
    description = S('Honey Bottle') .. '\n' .. core.colorize(x_farming.colors.brown, S('Hunger') .. ': 6')
        .. '\n' .. core.colorize(x_farming.colors.gray, S('Restores hunger and cures poison.')),
    short_description = S('Honey Bottle'),
    inventory_image = 'x_farming_bottle_honey.png',
    wield_image = 'x_farming_bottle_honey.png',
    groups = {
        -- MCL
        craftitem = 1,
        food = 3,
        eatable = 6,
        can_eat_when_full = 1
    },
    _mcl_saturation = 1.2,
}

local empty_bottle = x_farming.vessels and 'vessels:glass_bottle'
    or (core.get_modpath('mcl_bottles') and 'mcl_bottles:glass_bottle' or 'x_farming:glass_bottle')
local eat_honey = core.item_eat(6, empty_bottle)

bottle_honey_def.on_use = function(itemstack, user, pointed_thing)
    if user and user:is_player() then
        if core.get_modpath('mcl_potions') and mcl_potions and mcl_potions.unpoison_func then
            mcl_potions.unpoison_func(user)
        end
        if core.get_modpath('hbhunger') and hbhunger and hbhunger.poison_list then
            hbhunger.poison_list[user:get_player_name()] = nil
        end
    end
    return eat_honey(itemstack, user, pointed_thing)
end

if core.get_modpath('mcl_farming') then
    bottle_honey_def.on_secondary_use = bottle_honey_def.on_use
end

core.register_craftitem('x_farming:bottle_honey', bottle_honey_def)
core.register_alias('x_farming:honey_bottle', 'x_farming:bottle_honey')

-- Honeycomb
core.register_craftitem('x_farming:honeycomb', {
    description = S('Honeycomb') .. '\n' ..
        core.colorize(x_farming.colors.gray, S('Harvested from bee hives; used to craft candles and wax blocks.')),
    short_description = S('Honeycomb'),
    inventory_image = 'x_farming_honeycomb.png',
})

-- Jar empty
core.register_craftitem('x_farming:jar_empty', {
    description = S('Empty Jar') .. '\n' ..
        core.colorize(x_farming.colors.gray, S('Right-click a flying bee to catch it inside.')),
    short_description = S('Empty Jar'),
    inventory_image = 'x_farming_jar_empty.png',
    groups = { vessel = 1 }
})

-- Jar with bee
core.register_craftitem('x_farming:jar_with_bee', {
    description = S('Jar with Bee') .. '\n' ..
        core.colorize(x_farming.colors.gray, S('Right-click a Bee Hive to introduce the bee to the hive.')),
    short_description = S('Jar with Bee'),
    inventory_image = 'x_farming_jar_with_bee.png',
    groups = { bee = 1, not_in_creative_inventory = 1 }
})

-- Rice
core.register_craftitem('x_farming:rice_grains', {
    description = S('Rice Grains') .. '\n' ..
        core.colorize(x_farming.colors.gray, S('Cooked into rice dishes or rolled into sushi.')),
    short_description = S('Rice Grains'),
    inventory_image = 'x_farming_rice_grains.png',
})

-- Sushi
local sushi_maki_def = {
    description = S('Sushi Maki') .. '\n' .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 85%') .. '\n'
        .. core.colorize(x_farming.colors.brown, S('Hunger') .. ': 5'),
    short_description = S('Sushi Maki'),
    inventory_image = 'x_farming_sushi_maki.png',
    groups = {
        -- MTG
        flammable = 2,
        -- MCL
        food = 2,
        eatable = 5,
        compostability = 85
    },
    _mcl_saturation = 6.0,
}

sushi_maki_def.on_use = core.item_eat(5)

if core.get_modpath('mcl_farming') then
    sushi_maki_def.on_secondary_use = core.item_eat(5)
end

core.register_craftitem('x_farming:sushi_maki', sushi_maki_def)

local sushi_nigiri_def = {
    description = S('Sushi Nigiri') .. '\n' .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 85%') .. '\n'
        .. core.colorize(x_farming.colors.brown, S('Hunger') .. ': 3'),
    short_description = S('Sushi Nigiri'),
    inventory_image = 'x_farming_sushi_nigiri.png',
    groups = {
        -- MTG
        flammable = 2,
        -- MCL
        food = 2,
        eatable = 3,
        compostability = 85
    },
    _mcl_saturation = 4.0,
}

sushi_nigiri_def.on_use = core.item_eat(3)

if core.get_modpath('mcl_farming') then
    sushi_nigiri_def.on_secondary_use = core.item_eat(3)
end

core.register_craftitem('x_farming:sushi_nigiri', sushi_nigiri_def)

-- Brick
core.register_craftitem('x_farming:silt_loam_brick', {
    description = S('Silt Loam Brick') .. '\n' ..
        core.colorize(x_farming.colors.gray, S('Durable building brick baked from silt loam.')),
    short_description = S('Silt Loam Brick'),
    inventory_image = 'x_farming_silt_loam_brick.png',
})

-- Dried Foods
local dried_fish_def = {
    description = S('Dried Fish') .. '\n' .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 65%') .. '\n'
        .. core.colorize(x_farming.colors.brown, S('Hunger') .. ': 4') .. '\n'
        .. core.colorize(x_farming.colors.gray, S('Sun-dried fish with high protein and long shelf life.')),
    short_description = S('Dried Fish'),
    inventory_image = 'x_farming_dried_fish.png',
    groups = {
        -- MTG
        flammable = 2,
        -- MCL
        food = 2,
        eatable = 4,
        compostability = 65,
    },
    _mcl_saturation = 4.0,
    on_use = core.item_eat(4),
}

if core.get_modpath('mcl_farming') then
    dried_fish_def.on_secondary_use = core.item_eat(4)
end

core.register_craftitem('x_farming:dried_fish', dried_fish_def)

local dried_nori_def = {
    description = S('Dried Nori') .. '\n' .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 50%') .. '\n'
        .. core.colorize(x_farming.colors.brown, S('Hunger') .. ': 1') .. '\n'
        .. core.colorize(x_farming.colors.gray, S('Crisp sheet of sun-dried seaweed used for wrapping sushi.')),
    short_description = S('Dried Nori'),
    inventory_image = 'x_farming_dried_nori.png',
    groups = {
        -- MTG
        flammable = 2,
        -- MCL
        food = 2,
        eatable = 1,
        compostability = 50,
    },
    _mcl_saturation = 0.6,
    on_use = core.item_eat(1),
}

if core.get_modpath('mcl_farming') then
    dried_nori_def.on_secondary_use = core.item_eat(1)
end

core.register_craftitem('x_farming:dried_nori', dried_nori_def)

local dried_fruit_def = {
    description = S('Dried Fruit') .. '\n' .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 65%') .. '\n'
        .. core.colorize(x_farming.colors.brown, S('Hunger') .. ': 3') .. '\n'
        .. core.colorize(x_farming.colors.gray, S('Sun-dried medley of sweet fruit and raisins.')),
    short_description = S('Dried Fruit'),
    inventory_image = 'x_farming_dried_fruit.png',
    groups = {
        -- MTG
        flammable = 2,
        -- MCL
        food = 2,
        eatable = 3,
        compostability = 65,
    },
    _mcl_saturation = 2.4,
    on_use = core.item_eat(3),
}

if core.get_modpath('mcl_farming') then
    dried_fruit_def.on_secondary_use = core.item_eat(3)
end

core.register_craftitem('x_farming:dried_fruit', dried_fruit_def)

