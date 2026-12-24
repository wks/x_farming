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

-- COFFEE
x_farming.register_plant('x_farming:coffee', {
    description = S('Coffee Seed') .. '\n' .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 30%'),
    short_description = S('Coffee Seed'),
    paramtype2 = 'meshoptions',
    inventory_image = 'x_farming_coffee_seed.png',
    steps = 5,
    minlight = 13,
    maxlight = 15,
    fertility = { 'grassland' },
    groups = { flammable = 4 },
    place_param2 = 0,
})

-- needed
core.override_item('x_farming:coffee', {
    description = S('Coffee bean') .. '\n' .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 50%') .. '\n'
        .. core.colorize(x_farming.colors.gray, S('Aromatic bean. Roast and brew with water to prepare Coffee Bottles.')),
    short_description = S('Coffee bean'),
    groups = {
        -- MTG
        compost = 50,
        -- MCL
        compostability = 50,
    }
})

core.register_craftitem('x_farming:bottle_coffee', {
    description = S('Coffee Bottle') .. '\n'
        .. core.colorize(x_farming.colors.gray, S('Brewed hot coffee. Used to craft Iced Coffee and specialty drinks.')),
    short_description = S('Coffee Bottle'),
    inventory_image = 'x_farming_bottle_coffee.png',
    wield_image = 'x_farming_bottle_coffee.png',
    groups = { vessel = 1 },
})

core.register_alias('x_farming:coffee_bottle', 'x_farming:bottle_coffee')
core.register_alias('x_farming:cold_coffee', 'x_farming:bottle_coffee')

local empty_bottle = x_farming.vessels and 'vessels:glass_bottle' or 'x_farming:glass_bottle'

local function apply_iced_coffee_boost(player)
    if not player or not player:is_player() then
        return
    end
    local name = player:get_player_name()
    local duration = 20

    -- Speed boost
    if core.global_exists('mcl_potions') and mcl_potions.give_effect_by_name then
        mcl_potions.give_effect_by_name(player, 'speed', duration, 0)
    elseif core.global_exists('playerphysics') and playerphysics.add_physics_factor then
        playerphysics.add_physics_factor(player, 'speed', 'x_farming:iced_coffee', 1.25)
        core.after(duration, function()
            local p = core.get_player_by_name(name)
            if p then
                playerphysics.remove_physics_factor(p, 'speed', 'x_farming:iced_coffee')
            end
        end)
    elseif player.set_physics_override and player.get_physics_override then
        local cur = player:get_physics_override()
        player:set_physics_override({ speed = (cur.speed or 1) * 1.25 })
        core.after(duration, function()
            local p = core.get_player_by_name(name)
            if p then
                local c = p:get_physics_override()
                p:set_physics_override({ speed = math.max(1, (c.speed or 1.25) / 1.25) })
            end
        end)
    end

    -- Stamina restore
    if core.global_exists('stamina') and stamina.change_saturation then
        stamina.change_saturation(player, 6)
    end
    if core.global_exists('mcl_sprint') and mcl_sprint.set_stamina then
        local s = mcl_sprint.get_stamina and mcl_sprint.get_stamina(player) or 0
        mcl_sprint.set_stamina(player, math.min(20, s + 6))
    end
end

-- Iced Coffee
local eat_iced_coffee = core.item_eat(2, empty_bottle)
local iced_coffee_def = {
    description = S('Iced Coffee') .. '\n'
        .. core.colorize(x_farming.colors.brown, S('Hunger') .. ': 2') .. '\n'
        .. core.colorize(x_farming.colors.blue, S('Speed & Stamina Boost') .. ' (20s)'),
    short_description = S('Iced Coffee'),
    inventory_image = 'x_farming_iced_coffee.png',
    wield_image = 'x_farming_iced_coffee.png',
    groups = {
        vessel = 1,
        food = 3,
        eatable = 2,
        can_eat_when_full = 1,
    },
    _mcl_saturation = 1.0,
    on_use = function(itemstack, user, pointed_thing)
        apply_iced_coffee_boost(user)
        return eat_iced_coffee(itemstack, user, pointed_thing)
    end,
    on_secondary_use = function(itemstack, user, pointed_thing)
        apply_iced_coffee_boost(user)
        return eat_iced_coffee(itemstack, user, pointed_thing)
    end,
}

core.register_craftitem('x_farming:iced_coffee', iced_coffee_def)

-- Mocha
local mocha_def = {
    description = S('Mocha') .. '\n'
        .. core.colorize(x_farming.colors.brown, S('Hunger') .. ': 5') .. '\n'
        .. core.colorize(x_farming.colors.gray, S('Rich espresso with chocolate and milk. High saturation. Returns an empty bottle.')),
    short_description = S('Mocha'),
    inventory_image = 'x_farming_mocha.png',
    wield_image = 'x_farming_mocha.png',
    groups = {
        vessel = 1,
        food = 3,
        eatable = 5,
        can_eat_when_full = 1,
    },
    _mcl_saturation = 8.0,
    on_use = core.item_eat(5, empty_bottle),
    on_secondary_use = core.item_eat(5, empty_bottle),
}

core.register_craftitem('x_farming:mocha', mocha_def)

-- Coffee Cake
local coffee_cake_def = {
    description = S('Coffee Cake') .. '\n' .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 85%') .. '\n'
        .. core.colorize(x_farming.colors.brown, S('Hunger') .. ': 6') .. '\n'
        .. core.colorize(x_farming.colors.gray, S('Sweet crumb cake flavored with espresso.')),
    short_description = S('Coffee Cake'),
    inventory_image = 'x_farming_coffee_cake.png',
    groups = {
        food_bread = 1,
        food = 2,
        eatable = 6,
        compostability = 85,
        compost = 85,
        flammable = 2,
    },
    _mcl_saturation = 6.0,
    on_use = core.item_eat(6),
    on_secondary_use = core.item_eat(6),
}

core.register_craftitem('x_farming:coffee_cake', coffee_cake_def)

-- Hot cup of coffee
local coffee_cup_hot_def = {
    description = S('Hot Cup of Coffee') .. '\n'
        .. core.colorize(x_farming.colors.brown, S('Hunger') .. ': 6') .. '\n'
        .. core.colorize(x_farming.colors.gray, S('Freshly brewed hot coffee mug. Can be drunk or placed on surfaces.')),
    short_description = S('Hot Cup of Coffee'),
    drawtype = 'mesh',
    mesh = 'x_farming_coffee_cup_hot.obj',
    tiles = { 'x_farming_coffee_cup_hot_mesh.png' },
    use_texture_alpha = 'clip',
    inventory_image = 'x_farming_coffee_cup_hot.png',
    wield_image = 'x_farming_coffee_cup_hot.png',
    paramtype = 'light',
    paramtype2 = 'facedir',
    is_ground_content = false,
    walkable = true,
    selection_box = {
        type = 'fixed',
        fixed = { -0.25, -0.5, -0.4, 0.25, 0.5, 0.25 }
    },
    collision_box = {
        type = 'fixed',
        fixed = { -0.25, -0.5, -0.4, 0.25, 0, 0.25 }
    },
    groups = {
        -- MTG
        vessel = 1,
        dig_immediate = 3,
        attached_node = 1,
        -- MCL
        food = 3,
        eatable = 6,
        handy = 1,
        deco_block = 1,
        dig_by_water = 1,
        destroy_by_lava_flow = 1,
    },
    on_use = core.item_eat(6),
    on_secondary_use = core.item_eat(6),
    sounds = x_farming.node_sound_thin_glass_defaults(),
    sunlight_propagates = true,
    -- MCL
    _mcl_saturation = 0.6,
    _mcl_blast_resistance = 0,
    _mcl_hardness = 0,
}

if x_farming.hbhunger or x_farming.hunger_ng then
    coffee_cup_hot_def.description = coffee_cup_hot_def.description .. '\n' .. core.colorize(x_farming.colors.red, S('Heal') .. ': 4')
end

core.register_node('x_farming:coffee_cup_hot', coffee_cup_hot_def)
core.register_alias('x_farming:coffee_cup', 'x_farming:coffee_cup_hot')
core.register_alias('x_farming:hot_coffee', 'x_farming:coffee_cup_hot')

-- Crate
x_farming.register_crate('crate_coffee_3', {
    description = S('Coffee Crate'),
    short_description = S('Coffee Crate'),
    tiles = { 'x_farming_crate_coffee_3.png' },
    _custom = {
        crate_item = 'x_farming:coffee'
    }
})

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
            name = 'x_farming:coffee',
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
                'x_farming:coffee_3',
                'x_farming:coffee_4',
                'x_farming:coffee_5',
            },
            param2 = 3,
        })
    end
end)
