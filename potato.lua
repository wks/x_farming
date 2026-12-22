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
local maxlight = 14

-- POTATO
x_farming.register_plant('x_farming:potato', {
    description = S('Planting Potato') .. '\n' .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 30%'),
    short_description = S('Planting Potato'),
    paramtype2 = 'meshoptions',
    inventory_image = 'x_farming_potato_seed.png',
    steps = 8,
    minlight = minlight,
    maxlight = maxlight,
    fertility = { 'grassland' },
    groups = { flammable = 4 },
    place_param2 = 3
})

-- needed
local potato_def = {
    description = S('Potato') .. '\n' .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 65%') .. '\n'
        .. core.colorize(x_farming.colors.brown, S('Hunger') .. ': 2') .. '\n'
        .. core.colorize(x_farming.colors.gray, S('Can be eaten or planted directly on farmland.')),
    short_description = S('Potato'),
    groups = {
        -- X Farming
        compost = 65,
        -- MCL
        food = 2,
        eatable = 1,
        compostability = 65,
        smoker_cookable = 1
    },
    _mcl_saturation = 0.6
}

potato_def.on_use = core.item_eat(2)

potato_def.on_place = function(itemstack, placer, pointed_thing)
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
        local new = mcl_farming:place_seed(itemstack, placer, pointed_thing, 'mcl_farming:potato_1')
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

    return x_farming.place_seed(itemstack, placer, pointed_thing, 'x_farming:seed_potato')
end

core.override_item('x_farming:potato', potato_def)

-- add poisonous potato to drops
core.override_item('x_farming:potato_8', {
    drop = {
        items = {
            { items = { 'x_farming:potato' }, rarity = 1 },
            { items = { 'x_farming:potato' }, rarity = 2 },
            { items = { 'x_farming:poisonouspotato' }, rarity = 5 },
            { items = { 'x_farming:seed_potato' }, rarity = 1 },
            { items = { 'x_farming:seed_potato' }, rarity = 2 },
        }
    }
})

-- Baked Potato
local baked_potato_def = {
    description = S('Baked Potato') .. '\n' .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 85%') .. '\n'
        .. core.colorize(x_farming.colors.brown, S('Hunger') .. ': 6'),
    short_description = S('Baked Potato'),
    groups = {
        -- X Farming
        compost = 85,
        -- MCL
        food = 2,
        eatable = 5,
        compostability = 85
    },
    inventory_image = 'x_farming_potato_baked.png',
    _mcl_saturation = 6.0,
    on_use = core.item_eat(6),
}

core.register_craftitem('x_farming:bakedpotato', baked_potato_def)
core.register_alias('x_farming:baked_potato', 'x_farming:bakedpotato')
core.register_alias('x_farming:potato_baked', 'x_farming:bakedpotato')

-- Poisonouos Potato
local poisonouspotato_def = {
    description = S('Poisonous Potato') .. '\n'
        .. core.colorize(x_farming.colors.brown, S('Hunger') .. ': -6') .. '\n'
        .. core.colorize(x_farming.colors.red, S('Dangerous! Eating induces nausea and poison.')),
    short_description = S('Poisonous Potato'),
    inventory_image = 'x_farming_potato_poisonous.png',
    groups = { food = 2, eatable = 2 },
    _mcl_saturation = 1.2,
    _mcl_eat_effect = function(_, player)
        if math.random(1, 10) >= 6 and core.get_modpath('mcl_potions') and mcl_potions and mcl_potions.poison_func then
            mcl_potions.poison_func(player, 1, 5)
        end
    end,
}

if x_farming.hbhunger or x_farming.hunger_ng then
    poisonouspotato_def.description = poisonouspotato_def.description .. '\n'
        .. core.colorize(x_farming.colors.green, S('Poison') .. ': 5')
end

poisonouspotato_def.on_use = core.item_eat(-6)

if core.get_modpath('mcl_farming') then
    core.register_on_item_eat(function(hp_change, replace_with_item, itemstack, user, pointed_thing)
        -- 60% chance of poisoning with poisonous potato
        if itemstack:get_name() == 'x_farming:poisonouspotato' then
            if math.random(1, 10) >= 6 and core.get_modpath('mcl_potions') and mcl_potions and mcl_potions.poison_func then
                mcl_potions.poison_func(user, 1, 5)
            end
        end
    end)
end

core.register_craftitem('x_farming:poisonouspotato', poisonouspotato_def)
core.register_alias('x_farming:poisonous_potato', 'x_farming:poisonouspotato')
core.register_alias('x_farming:potato_poisonous', 'x_farming:poisonouspotato')

---crate
x_farming.register_crate('crate_potato_3', {
    description = S('Potato Crate'),
    short_description = S('Potato Crate'),
    tiles = { 'x_farming_crate_potato_3.png' },
    _custom = {
        crate_item = 'x_farming:potato'
    }
})

x_farming.register_crop_deduplication({
    x_name = 'x_farming:potato',
    x_seed = 'x_farming:seed_potato',
    mtg_name = 'farming:potato',
    mtg_seed = { 'farming:seed_potato', 'farming:potato' },
    mtg_stage_prefix = 'farming:potato_',
    mcl_name = { 'mcl_farming:potato_item', 'mcl_farming:potato' },
    mcl_seed = { 'mcl_farming:potato_item', 'mcl_farming:potato' },
    mcl_stages = { 'mcl_farming:potato_1', 'mcl_farming:potato_2', 'mcl_farming:potato_3', 'mcl_farming:potato_4', 'mcl_farming:potato_5', 'mcl_farming:potato_6', 'mcl_farming:potato_7', 'mcl_farming:potato' },
    mcl_node = 'mcl_farming:potatoes',
    steps = 8,
})

x_farming.register_item_deduplication('food', {
    x_name = 'x_farming:bakedpotato',
    mtg_name = 'farming:baked_potato',
    mcl_name = 'mcl_farming:potato_item_baked',
})

x_farming.register_item_deduplication('food', {
    x_name = 'x_farming:poisonouspotato',
    mcl_name = 'mcl_farming:potato_item_poison',
})

x_farming.asuna.disabled_decoration(function()
    local deco_place_on = {}
    local deco_biomes = {}

    -- MTG
    if core.get_modpath('default') then
        table.insert(deco_place_on, 'default:silver_sand')
        table.insert(deco_biomes, 'cold_desert')
    end

    -- Everness
    if core.get_modpath('everness') then
        table.insert(deco_place_on, 'everness:forsaken_desert_sand')
        table.insert(deco_biomes, 'everness:forsaken_desert')
    end

    -- MCL
    if core.get_modpath('mcl_core') then
        table.insert(deco_place_on, 'mcl_core:sand')
        table.insert(deco_biomes, 'Desert')
    end

    if next(deco_place_on) and next(deco_biomes) then
        core.register_decoration({
            name = 'x_farming:potato',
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
                'x_farming:potato_5',
                'x_farming:potato_6',
                'x_farming:potato_7',
                'x_farming:potato_8',
            },
            param2 = 3,
        })
    end
end)
