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

local mode = core.settings:get('x_farming_deduplication_mode') or 'both'
local dedup_crops = core.settings:get_bool('x_farming_dedup_crops', true)
local dedup_cotton = core.settings:get_bool('x_farming_dedup_cotton', true)
local dedup_pillows = core.settings:get_bool('x_farming_dedup_pillows', false)
local dedup_cactus = core.settings:get_bool('x_farming_dedup_cactus', false)
local dedup_food = core.settings:get_bool('x_farming_dedup_food', true)

x_farming.dedup = {
    mode = mode,
    dedup_crops = dedup_crops,
    dedup_cotton = dedup_cotton,
    dedup_pillows = dedup_pillows,
    dedup_cactus = dedup_cactus,
    dedup_food = dedup_food,
    is_mcl = core.get_modpath('mcl_core') ~= nil,
    is_mtg = core.get_modpath('default') ~= nil,
    migrated_nodes = {},
}

local function resolve_candidate(item_or_list)
    if not item_or_list then
        return nil
    end
    if type(item_or_list) == 'table' then
        for _, item in ipairs(item_or_list) do
            if core.registered_items[item] then
                return item
            end
        end
        return nil
    elseif core.registered_items[item_or_list] then
        return item_or_list
    end
    return nil
end

--- Checks if a category should be deduplicated based on settings
function x_farming.should_deduplicate(category)
    if mode == 'both' then
        return false
    end

    if category == 'crops' then
        return dedup_crops
    elseif category == 'cotton' then
        return dedup_cotton
    elseif category == 'pillows' then
        return dedup_pillows
    elseif category == 'cactus' then
        return dedup_cactus
    elseif category == 'food' then
        return dedup_food
    end

    return true
end

--- Resolves the canonical item name based on current deduplication settings
function x_farming.get_canonical(category, x_item, mtg_item, mcl_item)
    if not x_farming.should_deduplicate(category) then
        return x_item
    end

    if mode == 'game' then
        if x_farming.dedup.is_mcl and mcl_item then
            local resolved = resolve_candidate(mcl_item)
            if resolved then
                return resolved
            end
        end
        if mtg_item then
            local resolved = resolve_candidate(mtg_item)
            if resolved then
                return resolved
            end
        end
    end

    return x_item
end

--- Helper to register deduplication for standalone items / blocks
function x_farming.register_item_deduplication(category, def)
    if not x_farming.should_deduplicate(category) then
        return false
    end

    local x_name = def.x_name
    local mtg_name = def.mtg_name
    local mcl_name = def.mcl_name

    if mode == 'game' then
        local target_name = nil
        if x_farming.dedup.is_mcl and mcl_name then
            target_name = resolve_candidate(mcl_name)
        end
        if not target_name and mtg_name then
            target_name = resolve_candidate(mtg_name)
        end

        if not target_name then
            return false
        end

        core.register_alias_force(x_name, target_name)
        x_farming.allowed_crate_items[target_name] = true
        x_farming.allowed_crate_items[x_name] = true
        x_farming.allowed_bag_items[target_name] = true
        x_farming.allowed_bag_items[x_name] = true
        return true
    elseif mode == 'x_farming' then
        core.register_on_mods_loaded(function()
            local target_name = nil
            if x_farming.dedup.is_mcl and mcl_name then
                target_name = resolve_candidate(mcl_name)
            elseif mtg_name then
                target_name = resolve_candidate(mtg_name)
            end
            if target_name then
                core.register_alias_force(target_name, x_name)
            end
        end)
        return false
    end

    return false
end

--- Helper to register deduplication aliases and world migration for crops
function x_farming.register_crop_deduplication(def)
    local category = def.category or 'crops'
    if not x_farming.should_deduplicate(category) then
        return false
    end

    local x_name = def.x_name
    local x_seed = def.x_seed
    local mtg_name = def.mtg_name
    local mtg_seed = def.mtg_seed
    local mtg_stage_prefix = def.mtg_stage_prefix
    local mcl_name = def.mcl_name
    local mcl_seed = def.mcl_seed or def.mcl_name
    local mcl_node = def.mcl_node
    local mcl_stages = def.mcl_stages
    local steps = def.steps or 8

    if mode == 'game' then
        local target_name = nil
        local target_seed = nil

        if x_farming.dedup.is_mcl and mcl_name then
            target_name = resolve_candidate(mcl_name)
            target_seed = resolve_candidate(mcl_seed)
        end
        if not target_name and mtg_name then
            target_name = resolve_candidate(mtg_name)
            target_seed = resolve_candidate(mtg_seed)
        end

        if not target_name then
            return false
        end

        -- Alias main item and seed
        core.register_alias_force(x_name, target_name)
        if x_seed and target_seed then
            core.register_alias_force(x_seed, target_seed)
        end

        -- Ensure both item names are permitted in crates and storage
        x_farming.allowed_crate_items[target_name] = true
        x_farming.allowed_crate_items[x_name] = true
        x_farming.allowed_bag_items[target_name] = true
        x_farming.allowed_bag_items[x_name] = true

        -- Alias and record crop growing stages for world preservation
        local stage_nodes = {}
        for i = 1, steps do
            local stage_name = x_name .. '_' .. i
            table.insert(stage_nodes, stage_name)
            table.insert(x_farming.dedup.migrated_nodes, stage_name)

            if x_farming.dedup.is_mcl and mcl_stages and #mcl_stages > 0 then
                local target_idx = math.min(#mcl_stages, math.floor((i - 1) * #mcl_stages / steps) + 1)
                local target_stage = mcl_stages[target_idx]
                if core.registered_nodes[target_stage] or core.registered_items[target_stage] then
                    core.register_alias_force(stage_name, target_stage)
                end
            elseif x_farming.dedup.is_mcl and mcl_node then
                core.register_alias_force(stage_name, mcl_node)
            elseif mtg_stage_prefix then
                local mtg_stage_node = mtg_stage_prefix .. i
                if core.registered_nodes[mtg_stage_node] or core.registered_items[mtg_stage_node] then
                    core.register_alias_force(stage_name, mtg_stage_node)
                end
            end
        end

        -- In MCL environments with single node (e.g. mcl_node with param2 stages)
        if x_farming.dedup.is_mcl and mcl_node and core.registered_nodes[mcl_node] and #stage_nodes > 0 then
            core.register_lbm({
                name = 'x_farming:migrate_' .. x_name:gsub(':', '_'),
                nodenames = stage_nodes,
                run_at_every_load = false,
                action = function(pos, node)
                    local stage_num = tonumber(node.name:match('_(%d+)$')) or steps
                    local mcl_stage = math.floor((stage_num - 1) * 7 / (steps - 1))
                    core.set_node(pos, { name = mcl_node, param2 = mcl_stage })
                end,
            })
        end

        return true
    elseif mode == 'x_farming' then
        core.register_on_mods_loaded(function()
            local target_name = nil
            local target_seed = nil
            if x_farming.dedup.is_mcl and mcl_name then
                target_name = resolve_candidate(mcl_name)
                target_seed = resolve_candidate(mcl_seed)
            elseif mtg_name then
                target_name = resolve_candidate(mtg_name)
                target_seed = resolve_candidate(mtg_seed)
            end
            if target_name then
                core.register_alias_force(target_name, x_name)
                if target_seed and x_seed then
                    core.register_alias_force(target_seed, x_seed)
                end
            end
        end)
        return false
    end

    return false
end
