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

--
-- Built-in Drying Recipes
--

-- Built-in drying recipes
-- 1. Fish & Seafood
x_farming.register_drying('default:sand_with_kelp', 'x_farming:dried_nori', 20)
x_farming.register_drying('mcl_ocean:kelp', 'x_farming:dried_nori', 20)
x_farming.register_drying('mcl_fishing:fish_raw', 'x_farming:dried_fish', 25)
x_farming.register_drying('mcl_fishing:salmon_raw', 'x_farming:dried_fish', 25)
x_farming.register_drying('mcl_fishing:clownfish_raw', 'x_farming:dried_fish', 25)
x_farming.register_drying('mcl_fishing:pufferfish_raw', 'x_farming:dried_fish', 25)

-- 2. Fruits & Berries (X Farming, MTG, MCL)
x_farming.register_drying('default:apple', 'x_farming:dried_fruit', 20)
x_farming.register_drying('default:blueberries', 'x_farming:dried_fruit', 20)
x_farming.register_drying('x_farming:strawberry', 'x_farming:dried_fruit', 20)
x_farming.register_drying('x_farming:melon', 'x_farming:dried_fruit', 20)
x_farming.register_drying('x_farming:golden_melon', 'x_farming:dried_fruit', 20)
x_farming.register_drying('x_farming:kiwi_fruit', 'x_farming:dried_fruit', 20)
x_farming.register_drying('x_farming:kiwi', 'x_farming:dried_fruit', 20)
x_farming.register_drying('x_farming:pine_nut', 'x_farming:dried_fruit', 20)
x_farming.register_drying('x_farming:cactus_fruit_item', 'x_farming:dried_fruit', 20)
x_farming.register_drying('x_farming:cactus_fruit', 'x_farming:dried_fruit', 20)
x_farming.register_drying('x_farming:pumpkin', 'x_farming:dried_fruit', 20)
x_farming.register_drying('x_farming:pumpkin_mash', 'x_farming:dried_fruit', 20)
x_farming.register_drying('farming:melon_slice', 'x_farming:dried_fruit', 20)
x_farming.register_drying('mcl_core:apple', 'x_farming:dried_fruit', 20)
x_farming.register_drying('mcl_farming:sweet_berries', 'x_farming:dried_fruit', 20)
x_farming.register_drying('mcl_farming:glow_berries', 'x_farming:dried_fruit', 20)
x_farming.register_drying('mcl_farming:melon_item', 'x_farming:dried_fruit', 20)
x_farming.register_drying('mcl_farming:chorus_fruit', 'x_farming:dried_fruit', 20)

--
-- Grid Matrix Helpers (2x3 matrix, matching Rustic Stove layout)
--

local function get_drying_grid_items(grid)
    local items = {}
    if not grid then
        return items
    end

    for row, row_items in ipairs(grid) do
        for item_pos, item in pairs(row_items) do
            if item.itemstring and item.itemstring ~= '' then
                local it = table.copy(item)
                it.ent_pos = item_pos
                it.row = row
                table.insert(items, it)
            end
        end
    end

    return items
end

local function add_item_to_drying_grid(grid_matrix, item)
    local result = {}
    if not grid_matrix then
        return result
    end

    for row, items in ipairs(grid_matrix) do
        local found = false
        for item_pos, slot in pairs(items) do
            if slot.itemstring == '' then
                grid_matrix[row][item_pos] = item
                result.added_to_row = row
                result.added_to_pos = item_pos
                found = true
                break
            end
        end
        if found then
            break
        end
    end

    return result
end

local function remove_item_from_drying_grid(grid_matrix, match_pos)
    local result = {}
    if not grid_matrix then
        return result
    end

    local best_item = nil
    local best_row = nil
    local best_pos_key = nil
    local best_dist = math.huge

    for row, items in ipairs(grid_matrix) do
        for item_pos, slot in pairs(items) do
            if slot.itemstring ~= '' then
                if match_pos then
                    local slot_pos = vector.from_string(item_pos)
                    if slot_pos then
                        local dist = vector.distance(slot_pos, match_pos)
                        if dist < best_dist then
                            best_dist = dist
                            best_item = slot.itemstring
                            best_row = row
                            best_pos_key = item_pos
                        end
                    end
                else
                    result.removed_item = slot.itemstring
                    result.removed_pos = item_pos
                    grid_matrix[row][item_pos] = {
                        itemstring = '',
                        output = {},
                        dried_time = 0
                    }
                    return result
                end
            end
        end
    end

    if best_item and (not match_pos or best_dist < 0.6) then
        result.removed_item = best_item
        result.removed_pos = best_pos_key
        grid_matrix[best_row][best_pos_key] = {
            itemstring = '',
            output = {},
            dried_time = 0
        }
        return result
    end

    return result
end

local function init_drying_grid_matrix(pos, node)
    -- Surface of table is at y + 0.5, items rest flat on top
    local y_elev = 0.5
    local m_pos = vector.new(pos.x - 0.6, pos.y + y_elev, pos.z)

    -- param2 = 0 or 2
    local initial_grid_matrix = {
        [1] = {
            [vector.to_string(vector.new(m_pos.x + (1 * 0.3), m_pos.y, m_pos.z + 0.2))] = {
                itemstring = '',
                output = {},
                dried_time = 0
            },
            [vector.to_string(vector.new(m_pos.x + (2 * 0.3), m_pos.y, m_pos.z + 0.2))] = {
                itemstring = '',
                output = {},
                dried_time = 0
            },
            [vector.to_string(vector.new(m_pos.x + (3 * 0.3), m_pos.y, m_pos.z + 0.2))] = {
                itemstring = '',
                output = {},
                dried_time = 0
            }
        },
        [2] = {
            [vector.to_string(vector.new(m_pos.x + (1 * 0.3), m_pos.y, m_pos.z - 0.2))] = {
                itemstring = '',
                output = {},
                dried_time = 0
            },
            [vector.to_string(vector.new(m_pos.x + (2 * 0.3), m_pos.y, m_pos.z - 0.2))] = {
                itemstring = '',
                output = {},
                dried_time = 0
            },
            [vector.to_string(vector.new(m_pos.x + (3 * 0.3), m_pos.y, m_pos.z - 0.2))] = {
                itemstring = '',
                output = {},
                dried_time = 0
            }
        }
    }

    if node.param2 == 1 or node.param2 == 3 then
        m_pos = vector.new(pos.x, pos.y + y_elev, pos.z - 0.6)
        initial_grid_matrix = {
            [1] = {
                [vector.to_string(vector.new(m_pos.x + 0.2, m_pos.y, m_pos.z + (1 * 0.3)))] = {
                    itemstring = '',
                    output = {},
                    dried_time = 0
                },
                [vector.to_string(vector.new(m_pos.x + 0.2, m_pos.y, m_pos.z + (2 * 0.3)))] = {
                    itemstring = '',
                    output = {},
                    dried_time = 0
                },
                [vector.to_string(vector.new(m_pos.x + 0.2, m_pos.y, m_pos.z + (3 * 0.3)))] = {
                    itemstring = '',
                    output = {},
                    dried_time = 0
                }
            },
            [2] = {
                [vector.to_string(vector.new(m_pos.x - 0.2, m_pos.y, m_pos.z + (1 * 0.3)))] = {
                    itemstring = '',
                    output = {},
                    dried_time = 0
                },
                [vector.to_string(vector.new(m_pos.x - 0.2, m_pos.y, m_pos.z + (2 * 0.3)))] = {
                    itemstring = '',
                    output = {},
                    dried_time = 0
                },
                [vector.to_string(vector.new(m_pos.x - 0.2, m_pos.y, m_pos.z + (3 * 0.3)))] = {
                    itemstring = '',
                    output = {},
                    dried_time = 0
                }
            }
        }
    end

    return initial_grid_matrix
end

local function add_drying_dust_particles(pos)
    local particlespawner_def = {
        amount = 6,
        time = 0.5,
        pos = {
            min = vector.new(pos.x - 0.1, pos.y, pos.z - 0.1),
            max = vector.new(pos.x + 0.1, pos.y + 0.1, pos.z + 0.1)
        },
        size = { min = 0.8, max = 1.4 },
        vel = {
            min = vector.new(-0.1, 0.1, -0.1),
            max = vector.new(0.1, 0.3, 0.1)
        },
        acc = {
            min = vector.new(0, 0.05, 0),
            max = vector.new(0, 0.1, 0)
        },
        exptime = { min = 0.5, max = 1.5 },
        texture = {
            name = 'x_farming_default_particle.png^[colorize:#f9e79f:180',
            alpha_tween = { 0.8, 0.1, style = 'fwd', reps = 1 },
            scale_tween = { { x = 1, y = 1 }, { x = 0.3, y = 0.3 } }
        },
        collisiondetection = false
    }

    if not core.has_feature({ dynamic_add_media_table = true, particlespawner_tweenable = true }) then
        particlespawner_def = {
            amount = 6,
            time = 0.5,
            minpos = vector.new(pos.x - 0.1, pos.y, pos.z - 0.1),
            maxpos = vector.new(pos.x + 0.1, pos.y + 0.1, pos.z + 0.1),
            minvel = vector.new(-0.1, 0.1, -0.1),
            maxvel = vector.new(0.1, 0.3, 0.1),
            minacc = vector.new(0, 0.05, 0),
            maxacc = vector.new(0, 0.1, 0),
            minexptime = 0.5,
            maxexptime = 1.5,
            minsize = 0.8,
            maxsize = 1.4,
            texture = 'x_farming_default_particle.png^[colorize:#f9e79f:180',
            collisiondetection = false
        }
    end

    core.add_particlespawner(particlespawner_def)
end

--
-- Entity: 3D Wielditem displayed on drying rack
--

core.register_entity('x_farming:drying_rack_item', {
    initial_properties = {
        visual = 'wielditem',
        visual_size = { x = 0.2, y = 0.2, z = 0.2 },
        physical = false,
        collide_with_objects = false,
        collisionbox = { 0, 0, 0, 0, 0, 0 },
        selectionbox = { 0, 0, 0, 0, 0, 0 },
        pointable = false,
        makes_footstep_sound = false,
        static_save = true,
        shaded = true,
        glow = 0
    },
    on_activate = function(self, staticdata, dtime_s)
        if not self or not staticdata or staticdata == '' then
            self.object:remove()
            return
        end

        local _staticdata = core.deserialize(staticdata)
        if type(_staticdata) ~= 'table' then
            self.object:remove()
            return
        end

        for key, value in pairs(_staticdata) do
            self[key] = value
        end

        self._nodechecktimer = 2
        self.object:set_armor_groups({ immortal = 1, drying_rack_item = 1, fleshy = 100 })
        self.object:set_properties({
            wield_item = _staticdata.itemname,
            infotext = _staticdata.itemname,
        })
    end,
    on_step = function(self, dtime, moveresult)
        self._nodechecktimer = (self._nodechecktimer or 2) - dtime
        if self._nodechecktimer <= 0 then
            self._nodechecktimer = 2
            local pos = self.object:get_pos()
            if not pos then
                return
            end

            local node_under = core.get_node(vector.new(pos.x, math.floor(pos.y - 0.1), pos.z))
            if node_under.name ~= 'x_farming:drying_rack' then
                -- Drop item if drying rack was removed or displaced
                local meta = core.get_meta(vector.new(pos.x, math.floor(pos.y - 0.1), pos.z))
                local grid_matrix = core.deserialize(meta:get_string('grid_matrix'))
                if grid_matrix then
                    remove_item_from_drying_grid(grid_matrix, pos)
                    meta:set_string('grid_matrix', core.serialize(grid_matrix))
                end

                core.add_item(pos, ItemStack(self.itemname))
                self.object:remove()
            end
        end
    end,
    get_staticdata = function(self)
        local staticdata = {
            itemname = self.itemname,
            ent_pos = self.ent_pos,
        }
        return core.serialize(staticdata)
    end,
})

--
-- Node Definition: Solar Drying Rack
--

local function drying_rack_after_dig(pos, oldnode, oldmetadata, digger)
    if not oldmetadata or not oldmetadata.fields or not oldmetadata.fields.grid_matrix then
        return
    end

    local objs = core.get_objects_inside_radius(pos, 0.8)
    local grid_matrix = core.deserialize(oldmetadata.fields.grid_matrix)
    local grid_items = get_drying_grid_items(grid_matrix)

    -- remove entities
    for _, obj in ipairs(objs) do
        local armor_groups = obj:get_armor_groups() or {}
        if armor_groups.drying_rack_item and armor_groups.drying_rack_item > 0 then
            obj:remove()
        end
    end

    -- drop items
    for _, item in ipairs(grid_items) do
        core.add_item(vector.new(pos.x, pos.y + 0.5, pos.z), ItemStack(item.itemstring))
    end
end

local function drying_rack_on_blast(pos, intensity)
    local drops = { 'x_farming:drying_rack' }
    local meta = core.get_meta(pos)
    local grid_matrix = core.deserialize(meta:get_string('grid_matrix'))
    if grid_matrix then
        local grid_items = get_drying_grid_items(grid_matrix)
        for _, item in ipairs(grid_items) do
            if item.itemstring and item.itemstring ~= '' then
                table.insert(drops, item.itemstring)
            end
        end
    end

    local objs = core.get_objects_inside_radius(pos, 0.8)
    for _, obj in ipairs(objs) do
        local armor_groups = obj:get_armor_groups() or {}
        if armor_groups.drying_rack_item and armor_groups.drying_rack_item > 0 then
            obj:remove()
        end
    end

    core.remove_node(pos)
    return drops
end

core.register_node('x_farming:drying_rack', {
    description = S('Solar Drying Rack') .. '\n' .. S('Dries raw fish, seaweed, and fruit in direct sunlight without fuel. Holds up to 6 items.'),
    short_description = S('Solar Drying Rack'),
    drawtype = 'nodebox',
    tiles = {
        'x_farming_drying_rack_top.png',
        'x_farming_drying_rack_top.png',
        'x_farming_drying_rack_side.png',
        'x_farming_drying_rack_side.png',
        'x_farming_drying_rack_side.png',
        'x_farming_drying_rack_side.png',
    },
    use_texture_alpha = 'clip',
    paramtype = 'light',
    paramtype2 = 'facedir',
    is_ground_content = false,
    walkable = true,
    groups = {
        -- MTG
        choppy = 2,
        oddly_breakable_by_hand = 2,
        flammable = 2,
        container = 4,
        -- MCL
        axey = 1,
        deco_block = 1,
    },
    node_box = {
        type = 'fixed',
        fixed = {
            -- 4 Corner legs (2x2 pixels, 13 pixels high)
            { -8/16, -8/16, -8/16, -6/16,  5/16, -6/16 },
            {  6/16, -8/16, -8/16,  8/16,  5/16, -6/16 },
            { -8/16, -8/16,  6/16, -6/16,  5/16,  8/16 },
            {  6/16, -8/16,  6/16,  8/16,  5/16,  8/16 },
            -- Side stretchers (2 px wide, 3 px high, connecting front & back legs)
            { -8/16,  1/16, -6/16, -6/16,  4/16,  6/16 },
            {  6/16,  1/16, -6/16,  8/16,  4/16,  6/16 },
            -- Slatted top frame (16x16 pixels, 3 px thick)
            { -8/16,  5/16, -8/16,  8/16,  8/16,  8/16 },
        }
    },
    selection_box = {
        type = 'fixed',
        fixed = { -0.5, -0.5, -0.5, 0.5, 0.5, 0.5 }
    },
    collision_box = {
        type = 'fixed',
        fixed = { -0.5, -0.5, -0.5, 0.5, 0.5, 0.5 }
    },
    sounds = x_farming.node_sound_wood_defaults(),
    on_construct = function(pos)
        local meta = core.get_meta(pos)
        local node = core.get_node(pos)
        meta:set_string('grid_matrix', core.serialize(init_drying_grid_matrix(pos, node)))
        meta:set_string('infotext', S('Solar Drying Rack (Empty)\nPlace raw fish, kelp, or fruit on top to dry in direct sunlight.'))
    end,
    on_timer = function(pos, elapsed)
        local meta = core.get_meta(pos)
        local grid_matrix = core.deserialize(meta:get_string('grid_matrix'))
        if not grid_matrix then
            return false
        end

        local grid_items = get_drying_grid_items(grid_matrix)
        if #grid_items == 0 then
            meta:set_string('infotext', S('Solar Drying Rack (Empty)\nPlace raw fish, kelp, or fruit on top to dry in direct sunlight.'))
            return false
        end

        -- Check sunlight conditions
        local above_pos = vector.new(pos.x, pos.y + 1, pos.z)
        local above_node = core.get_node(above_pos)
        local light = core.get_node_light(above_pos, 0.5) or 0
        local tod = core.get_timeofday()
        local is_day = (tod >= 0.2 and tod <= 0.8)
        local is_clear = (above_node.name == 'air')
        local is_active = (is_day and is_clear and light >= 13)

        if is_active then
            meta:set_string('infotext', S('Solar Drying Rack (Drying in sunlight - @1 items)', tostring(#grid_items)))

            for row, items in ipairs(grid_matrix) do
                for item_pos, item in pairs(items) do
                    if item.itemstring and item.itemstring ~= '' then
                        grid_matrix[row][item_pos].dried_time = (grid_matrix[row][item_pos].dried_time or 0) + elapsed

                        local target_pos = vector.from_string(item_pos)

                        if grid_matrix[row][item_pos].dried_time >= item.output.time then
                            -- Drying complete: drop output item
                            if target_pos then
                                core.add_item(target_pos, ItemStack(item.output.output))
                                core.sound_play('x_farming_leaves_place', {
                                    pos = target_pos,
                                    gain = 0.4,
                                    max_hear_distance = 12
                                })
                                add_drying_dust_particles(target_pos)
                            end

                            -- Remove entity
                            for _, o in ipairs(core.get_objects_inside_radius(pos, 0.8)) do
                                local armor_groups = o:get_armor_groups() or {}
                                if armor_groups.drying_rack_item and armor_groups.drying_rack_item > 0 then
                                    local luaentity = o:get_luaentity()
                                    local o_pos = o:get_pos()
                                    if (luaentity and luaentity.ent_pos == item_pos)
                                        or (o_pos and target_pos and vector.distance(o_pos, target_pos) < 0.25)
                                    then
                                        o:remove()
                                        break
                                    end
                                end
                            end

                            -- Clear slot
                            grid_matrix[row][item_pos] = {
                                itemstring = '',
                                output = {},
                                dried_time = 0
                            }
                        end
                    end
                end
            end
        else
            meta:set_string('infotext', S('Solar Drying Rack (Waiting for sunlight - @1 items)', tostring(#grid_items)))
        end

        -- Restore missing entities if clearobjects occurred
        local remaining_items = get_drying_grid_items(grid_matrix)
        if #remaining_items > 0 then
            local existing_objs = core.get_objects_inside_radius(pos, 0.8)
            for _, item in ipairs(remaining_items) do
                local target_pos = vector.from_string(item.ent_pos)
                if target_pos then
                    local found = false
                    for _, obj in ipairs(existing_objs) do
                        local armor_groups = obj:get_armor_groups() or {}
                        if armor_groups.drying_rack_item and armor_groups.drying_rack_item > 0 then
                            local luaentity = obj:get_luaentity()
                            local o_pos = obj:get_pos()
                            if (luaentity and luaentity.ent_pos == item.ent_pos)
                                or (o_pos and vector.distance(o_pos, target_pos) < 0.25)
                            then
                                found = true
                                break
                            end
                        end
                    end

                    if not found then
                        local staticdata = { itemname = item.itemstring, ent_pos = item.ent_pos }
                        local obj = core.add_entity(target_pos, 'x_farming:drying_rack_item', core.serialize(staticdata))
                        if obj and item.ent_rot then
                            obj:set_rotation(vector.from_string(item.ent_rot))
                        end
                    end
                end
            end
        else
            meta:set_string('infotext', S('Solar Drying Rack (Empty)\nPlace raw fish, kelp, or fruit on top to dry in direct sunlight.'))
            meta:set_string('grid_matrix', core.serialize(grid_matrix))
            return false
        end

        meta:set_string('grid_matrix', core.serialize(grid_matrix))
        return true
    end,
    on_rightclick = function(pos, node, player, itemstack, pointed_thing)
        if not player or not player:is_player() then
            return itemstack
        end

        local p_name = player:get_player_name()
        if core.is_protected(pos, p_name) then
            core.record_protection_violation(pos, p_name)
            return itemstack
        end

        local meta = core.get_meta(pos)
        local grid_matrix = core.deserialize(meta:get_string('grid_matrix'))
        if not grid_matrix then
            grid_matrix = init_drying_grid_matrix(pos, node)
        end

        local wield_name = itemstack:get_name()
        local is_sneaking = player:get_player_control().sneak

        -- Sneak + right click or empty hand: take an item back
        if is_sneaking or wield_name == '' then
            local click_pos = (pointed_thing and pointed_thing.intersection_point) or nil
            local remove_res = remove_item_from_drying_grid(grid_matrix, click_pos)
            if remove_res.removed_item and remove_res.removed_pos then
                local ent_p = vector.from_string(remove_res.removed_pos)
                if ent_p then
                    for _, o in ipairs(core.get_objects_inside_radius(pos, 0.8)) do
                        local armor_groups = o:get_armor_groups() or {}
                        if armor_groups.drying_rack_item and armor_groups.drying_rack_item > 0 then
                            local luaentity = o:get_luaentity()
                            local o_pos = o:get_pos()
                            if (luaentity and luaentity.ent_pos == remove_res.removed_pos)
                                or (o_pos and vector.distance(o_pos, ent_p) < 0.25)
                            then
                                o:remove()
                                break
                            end
                        end
                    end
                end

                local return_stack = ItemStack(remove_res.removed_item)
                local inv = player:get_inventory()
                if inv and inv:room_for_item('main', return_stack) then
                    inv:add_item('main', return_stack)
                else
                    core.add_item(pos, return_stack)
                end

                core.sound_play('x_farming_wood_hit.1', { pos = pos, gain = 0.4 })
                meta:set_string('grid_matrix', core.serialize(grid_matrix))

                local remaining = get_drying_grid_items(grid_matrix)
                if #remaining == 0 then
                    local timer = core.get_node_timer(pos)
                    timer:stop()
                    meta:set_string('infotext', S('Solar Drying Rack (Empty)\nPlace raw fish, kelp, or fruit on top to dry in direct sunlight.'))
                else
                    meta:set_string('infotext', S('Solar Drying Rack (Drying - @1 items)', tostring(#remaining)))
                end

                return itemstack
            end

            if wield_name == '' then
                return itemstack
            end
        end

        -- Check drying recipe
        local recipe = x_farming.get_drying_output(wield_name)
        if not recipe then
            return itemstack
        end

        -- Check if obstructed above
        if core.get_node(vector.new(pos.x, pos.y + 1, pos.z)).name ~= 'air' then
            return itemstack
        end

        local grid_items = get_drying_grid_items(grid_matrix)
        if #grid_items >= 6 then
            -- Rack is full (6 items max)
            return itemstack
        end

        -- Pitch and roll (flat on rack)
        local pitch = -90 * (math.pi / 180)
        local roll = math.pi * 2 + node.param2 * math.pi / 2
        local ent_rot = vector.new(pitch, 0, roll)

        local added = add_item_to_drying_grid(grid_matrix, {
            itemstring = wield_name,
            output = recipe,
            ent_rot = vector.to_string(ent_rot),
            dried_time = 0
        })

        if not (added.added_to_row and added.added_to_pos) then
            return itemstack
        end

        local ent_pos = vector.from_string(added.added_to_pos)
        if not ent_pos then
            return itemstack
        end

        -- Spawn Entity
        local staticdata = { itemname = wield_name, ent_pos = added.added_to_pos }
        local obj = core.add_entity(ent_pos, 'x_farming:drying_rack_item', core.serialize(staticdata))
        if obj then
            obj:set_rotation(ent_rot)
        end

        core.sound_play('x_farming_wood_place.1', { pos = ent_pos, gain = 0.4 })

        meta:set_string('grid_matrix', core.serialize(grid_matrix))
        meta:set_string('infotext', S('Solar Drying Rack (Drying - @1 items)', tostring(#grid_items + 1)))

        if not core.is_creative_enabled(p_name) then
            itemstack:take_item()
        end

        local timer = core.get_node_timer(pos)
        if not timer:is_started() then
            timer:start(1)
        end

        return itemstack
    end,
    after_dig_node = drying_rack_after_dig,
    on_blast = drying_rack_on_blast,
    on_rotate = function()
        return false
    end
})
