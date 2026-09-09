--[[
    X Farming Mod Support: Animals & Mobs Integration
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

local function add_follow_to_def(def, items)
    if def and def.follow and type(def.follow) == 'table' then
        for _, item in ipairs(items) do
            if table.indexof(def.follow, item) == -1 then
                table.insert(def.follow, item)
            end
        end
    end
end

local function add_follow_items(entity_names, items)
    for _, entity_name in ipairs(entity_names) do
        if core.registered_entities[entity_name] then
            add_follow_to_def(core.registered_entities[entity_name], items)
        end
        if core.global_exists('mcl_mobs') and mcl_mobs.registered_mobs and mcl_mobs.registered_mobs[entity_name] then
            add_follow_to_def(mcl_mobs.registered_mobs[entity_name], items)
        end
    end
end

core.register_on_mods_loaded(function()
    -- Collect all x_farming seeds dynamically for chickens
    local chicken_seeds = {}
    for item_name, _ in pairs(core.registered_items) do
        if string.find(item_name, '^x_farming:seed_') then
            table.insert(chicken_seeds, item_name)
        end
    end

    local rabbit_foods = {
        'x_farming:carrot',
        'x_farming:seed_carrot',
        'x_farming:carrot_golden'
    }

    local pig_foods = {
        'x_farming:carrot',
        'x_farming:seed_carrot',
        'x_farming:potato',
        'x_farming:seed_potato',
        'x_farming:bakedpotato',
        'x_farming:beetroot',
        'x_farming:seed_beetroot'
    }

    local cow_sheep_foods = {
        'x_farming:barley',
        'x_farming:corn',
        'x_farming:wheat'
    }

    -- 1. Explicit registrations
    add_follow_items({ 'mobs_mc:rabbit', 'mobs_mc:killer_bunny', 'mobs_animal:bunny' }, rabbit_foods)
    add_follow_items({ 'mobs_mc:pig', 'mobs_animal:pumba' }, pig_foods)
    if #chicken_seeds > 0 then
        add_follow_items({ 'mobs_mc:chicken', 'mobs_animal:chicken' }, chicken_seeds)
    end
    add_follow_items({ 'mobs_mc:cow', 'mobs_mc:mooshroom', 'mobs_animal:cow' }, cow_sheep_foods)
    add_follow_items({ 'mobs_mc:sheep', 'mobs_animal:sheep' }, cow_sheep_foods)

    -- 2. Dynamic scan for any entities matching mob archetypes (e.g. colored sheep, modded variants)
    local all_mobs = {}
    for name, def in pairs(core.registered_entities) do
        all_mobs[name] = def
    end
    if core.global_exists('mcl_mobs') and mcl_mobs.registered_mobs then
        for name, def in pairs(mcl_mobs.registered_mobs) do
            all_mobs[name] = def
        end
    end

    for name, def in pairs(all_mobs) do
        if string.find(name, 'sheep') then
            add_follow_to_def(def, cow_sheep_foods)
        elseif string.find(name, 'cow') or string.find(name, 'mooshroom') then
            add_follow_to_def(def, cow_sheep_foods)
        elseif string.find(name, 'chicken') then
            add_follow_to_def(def, chicken_seeds)
        elseif (string.find(name, 'pig') or string.find(name, 'pumba')) and not string.find(name, 'pigman') and not string.find(name, 'piglin') then
            add_follow_to_def(def, pig_foods)
        elseif string.find(name, 'rabbit') or string.find(name, 'bunny') then
            add_follow_to_def(def, rabbit_foods)
        end
    end
end)
