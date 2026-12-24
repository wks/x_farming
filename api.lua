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

-- main class
x_farming = {
    hunger_ng = core.get_modpath('hunger_ng'),
    hbhunger = core.get_modpath('hbhunger') ~= nil,
    vessels = core.get_modpath('vessels'),
    bucket = core.get_modpath('bucket'),
    colors = {
        brown = '#DEB887',
        red = '#FF8080',
        green = '#98E698',
        blue = '#80C0FF',
        gold = '#FFD700',
        cyan = '#80FFFF',
        purple = '#DDA0DD',
        orange = '#FFA500',
        gray = '#D0D0D0',
    },
    x_bonemeal = {
        tree_defs = {
            ['x_farming:christmas_tree_sapling'] = {
                -- christmas tree
                name = 'x_farming:christmas_tree_sapling',
                chance = 2,
                grow_tree = function(pos)
                    if not x_farming.x_bonemeal.is_on_soil(pos) then
                        return false
                    end

                    x_farming.grow_christmas_tree(pos)

                    return true
                end
            },
            ['x_farming:kiwi_sapling'] = {
                -- Kiwi Tree
                name = 'x_farming:kiwi_sapling',
                chance = 2,
                grow_tree = function(pos)
                    if not x_farming.x_bonemeal.is_on_soil(pos) then
                        return false
                    end

                    x_farming.grow_kiwi_tree(pos)

                    return true
                end
            },
            ['x_farming:large_cactus_with_fruit_seedling'] = {
                -- Cactus Seedling
                name = 'x_farming:large_cactus_with_fruit_seedling',
                chance = 2,
                grow_tree = function(pos)
                    if not x_farming.x_bonemeal.is_on_sand(pos) then
                        return false
                    end

                    x_farming.grow_large_cactus(pos)

                    return true
                end
            },
            ['x_farming:jungle_with_cocoa_sapling'] = {
                -- Jungle Tree with Cocoa
                name = 'x_farming:jungle_with_cocoa_sapling',
                chance = 2,
                grow_tree = function(pos)
                    if not x_farming.x_bonemeal.is_on_soil(pos) then
                        return false
                    end

                    x_farming.grow_jungle_tree(pos)

                    return true
                end
            },
            ['x_farming:pine_nut_sapling'] = {
                -- Pine Nut Tree
                name = 'x_farming:pine_nut_sapling',
                chance = 2,
                grow_tree = function(pos)
                    if not x_farming.x_bonemeal.is_on_soil(pos) then
                        return false
                    end

                    x_farming.grow_pine_nut_tree(pos)

                    return true
                end
            },
        }
    },
    allowed_crate_items = {},
    allowed_bag_items = {},
    registered_crates = {},
    lbm_nodenames_crates = {},
    registered_plants = {},
    farming_steps = {
        ['farming:wheat'] = 8,
        ['farming:cotton'] = 8,
        ['mcl_farming:wheat'] = 8,
        ['mcl_farming:beetroot'] = 4,
        ['mcl_farming:carrot'] = 8,
        ['mcl_farming:potato'] = 8,
        ['x_farming:coffee'] = 5,
        ['x_farming:corn'] = 10,
        ['x_farming:obsidian_wart'] = 6,
        ['x_farming:melon'] = 8,
        ['x_farming:pumpkin'] = 8,
        ['x_farming:carrot'] = 8,
        ['x_farming:potato'] = 8,
        ['x_farming:beetroot'] = 8,
        ['x_farming:strawberry'] = 4,
        ['x_farming:stevia'] = 8,
        ['x_farming:soybean'] = 7,
        ['x_farming:salt'] = 7,
        ['x_farming:barley'] = 8,
        ['x_farming:cotton'] = 8,
        ['x_farming:rice'] = 8,
    },
    mcl = {},
    candle_colors = {
        black = {
            name = S('Black'),
            hex = '#2B2B2B',
            mcl_groups = { basecolor_black = 1, excolor_black = 1, unicolor_black = 1 }
        },
        dark_grey = {
            name = S('Dark Grey'),
            hex = '#4E4E4E',
            mcl_groups = { basecolor_grey = 1, excolor_darkgrey = 1, unicolor_darkgrey = 1 }
        },
        grey = {
            name = S('Grey'),
            hex = '#A5A5A5',
            mcl_groups = { basecolor_grey = 1, excolor_grey = 1, unicolor_grey = 1 }
        },
        red = {
            name = S('Red'),
            hex = '#AB5C4A',
            mcl_groups = { basecolor_red = 1, excolor_red = 1, unicolor_red = 1 }
        },
        violet = {
            name = S('Violet'),
            hex = '#595287',
            mcl_groups = { basecolor_magenta = 1, excolor_violet = 1, unicolor_violet = 1 }
        },
        magenta = {
            name = S('Magenta'),
            hex = '#A25B5D',
            mcl_groups = { basecolor_magenta = 1, excolor_red_violet = 1, unicolor_red_violet = 1 }
        },
        pink = {
            name = S('Pink'),
            hex = '#FFA6A6',
            mcl_groups = { basecolor_red = 1, excolor_red = 1, unicolor_light_red = 1 }
        },
        dark_green = {
            name = S('Dark Green'),
            hex = '#556E48',
            mcl_groups = { basecolor_green = 1, excolor_green = 1, unicolor_dark_green = 1 }
        },
        green = {
            name = S('Green'),
            hex = '#779154',
            mcl_groups = { basecolor_green = 1, excolor_green = 1, unicolor_green = 1 }
        },
        cyan = {
            name = S('Cyan'),
            hex = '#4E7683',
            mcl_groups = { basecolor_cyan = 1, excolor_cyan = 1, unicolor_cyan = 1 }
        },
        blue = {
            name = S('Blue'),
            hex = '#4B6696',
            mcl_groups = { basecolor_blue = 1, excolor_blue = 1, unicolor_blue = 1 }
        },
        light_blue = {
            name = S('Light Blue'),
            hex = '#648CB4',
            craft_dye = 'group:dye,color_light_blue',
            mcl_groups = { basecolor_blue = 1, excolor_blue = 1, unicolor_light_blue = 1 }
        },
        orange = {
            name = S('Orange'),
            hex = '#A86A4D',
            mcl_groups = { basecolor_orange = 1, excolor_orange = 1, unicolor_orange = 1 }
        },
        yellow = {
            name = S('Yellow'),
            hex = '#BD8D39',
            mcl_groups = { basecolor_yellow = 1, excolor_yellow = 1, unicolor_yellow = 1 }
        },
        brown = {
            name = S('Brown'),
            hex = '#684E45',
            mcl_groups = { basecolor_brown = 1, excolor_orange = 1, unicolor_dark_orange = 1 }
        }
    },
    registered_drying_recipes = {},
}

-- Inject Asuna-specific early definitions.
dofile(core.get_modpath('x_farming') .. '/asuna/asuna_early.lua')

--
-- Drying Recipes API
--

function x_farming.register_drying(input, output, time)
    x_farming.registered_drying_recipes[input] = {
        output = output,
        time = time or 20,
    }
end

function x_farming.get_drying_output(itemname)
    if not itemname or itemname == '' then
        return nil
    end

    -- Explicit recipe lookup
    if x_farming.registered_drying_recipes[itemname] then
        return x_farming.registered_drying_recipes[itemname]
    end

    -- Group or name based fallbacks
    local item_def = core.registered_items[itemname]
    if item_def and item_def.groups then
        local g = item_def.groups
        -- Fish & raw seafood
        if (g.fish and g.fish > 0)
            or (g.fish_raw and g.fish_raw > 0)
            or (g.food_fish_raw and g.food_fish_raw > 0)
        then
            return { output = 'x_farming:dried_fish', time = 25 }
        end

        -- Kelp & Seaweed
        if (g.kelp and g.kelp > 0)
            or (g.seaweed and g.seaweed > 0)
        then
            return { output = 'x_farming:dried_nori', time = 20 }
        end

        -- Fruits & Berries
        if (g.fruit and g.fruit > 0)
            or (g.food_fruit and g.food_fruit > 0)
            or (g.food_berry and g.food_berry > 0)
            or (g.berry and g.berry > 0)
            or (g.food_apple and g.food_apple > 0)
            or (g.food_melon and g.food_melon > 0)
            or (g.food_grapes and g.food_grapes > 0)
            or (g.food_banana and g.food_banana > 0)
            or (g.food_orange and g.food_orange > 0)
        then
            return { output = 'x_farming:dried_fruit', time = 20 }
        end
    end

    return nil
end

function x_farming.node_sound_grass_defaults(tbl)
    tbl = tbl or {}
    tbl.footstep = tbl.footstep or { name = 'x_farming_grass_footstep', gain = 0.4 }
    tbl.dig = tbl.dig or { name = 'x_farming_grass_hit', gain = 1.2 }
    tbl.dug = tbl.dug or { name = 'x_farming_dirt_hit', gain = 1.0 }
    tbl.place = tbl.place or { name = 'x_farming_dirt_hit', gain = 1.0 }
    return tbl
end

function x_farming.node_sound_leaves_defaults(tbl)
    tbl = tbl or {}
    tbl.footstep = tbl.footstep or { name = 'x_farming_leaves_footstep', gain = 0.1 }
    tbl.dig = tbl.dig or { name = 'x_farming_leaves_hit', gain = 0.25 }
    tbl.dug = tbl.dug or { name = 'x_farming_leaves_dug', gain = 0.5 }
    tbl.place = tbl.place or { name = 'x_farming_leaves_place', gain = 0.4 }
    return tbl
end

function x_farming.node_sound_wood_defaults(tbl)
    tbl = tbl or {}
    tbl.footstep = tbl.footstep or { name = 'x_farming_wood_footstep', gain = 0.15 }
    tbl.dig = tbl.dig or { name = 'x_farming_wood_hit', gain = 0.5 }
    tbl.dug = tbl.dug or { name = 'x_farming_wood_place', gain = 0.1 }
    tbl.place = tbl.place or { name = 'x_farming_wood_place', gain = 0.15 }
    return tbl
end

function x_farming.node_sound_sand_defaults(tbl)
    tbl = tbl or {}
    tbl.footstep = tbl.footstep or { name = 'x_farming_sand_footstep', gain = 0.1 }
    tbl.dig = tbl.dig or { name = 'x_farming_sand_hit', gain = 0.5 }
    tbl.dug = tbl.dug or { name = 'x_farming_sand_dug', gain = 0.1 }
    tbl.place = tbl.place or { name = 'x_farming_sand_place', gain = 0.15 }
    return tbl
end

function x_farming.node_sound_thin_glass_defaults(tbl)
    tbl = tbl or {}
    tbl.footstep = tbl.footstep or { name = 'x_farming_thin_glass_footstep', gain = 0.3 }
    tbl.dig = tbl.dig or { name = 'x_farming_thin_glass_footstep', gain = 0.5 }
    tbl.dug = tbl.dug or { name = 'x_farming_break_thin_glass', gain = 1.0 }
    tbl.place = tbl.place or { name = 'x_farming_glass_place', gain = 0.2 }
    return tbl
end

function x_farming.node_sound_dirt_defaults(tbl)
    tbl = tbl or {}
    tbl.footstep = tbl.footstep or { name = 'x_farming_dirt_footstep', gain = 0.15 }
    tbl.dig = tbl.dig or { name = 'x_farming_dirt_hit', gain = 0.4 }
    tbl.dug = tbl.dug or { name = 'x_farming_dirt_hit', gain = 1.0 }
    tbl.place = tbl.place or { name = 'x_farming_dirt_hit', gain = 1.0 }
    return tbl
end

function x_farming.node_sound_ice_defaults(tbl)
    tbl = tbl or {}
    tbl.footstep = tbl.footstep or { name = 'x_farming_ice_footstep', gain = 0.2 }
    tbl.dig = tbl.dig or { name = 'x_farming_ice_hit', gain = 0.4 }
    tbl.dug = tbl.dug or { name = 'x_farming_ice_hit', gain = 1.0 }
    tbl.place = tbl.place or { name = 'x_farming_ice_hit', gain = 1.0 }
    return tbl
end

function x_farming.node_sound_stone_defaults(tbl)
    tbl = tbl or {}
    tbl.footstep = tbl.footstep or { name = 'x_farming_stone_footstep', gain = 0.2 }
    tbl.dig = tbl.dig or { name = 'x_farming_stone_hit', gain = 1.0 }
    tbl.dug = tbl.dug or { name = 'x_farming_stone_dug', gain = 0.6 }
    tbl.place = tbl.place or { name = 'x_farming_stone_place', gain = 1.0 }
    return tbl
end

function x_farming.node_sound_slime_defaults(tbl)
    tbl = tbl or {}
    tbl.footstep = tbl.footstep or { name = 'x_farming_slime_footstep', gain = 0.2 }
    tbl.dig = tbl.dig or { name = 'x_farming_slime_dig', gain = 1.0 }
    tbl.dug = tbl.dug or { name = 'x_farming_slime_dug', gain = 0.3 }
    tbl.place = tbl.place or { name = 'x_farming_slime_footstep', gain = 1.0 }
    return tbl
end

function x_farming.node_sound_rope_defaults(tbl)
    tbl = tbl or {}
    tbl.footstep = tbl.footstep or { name = 'x_farming_rope_footstep', gain = 0.05 }
    tbl.dig = tbl.dig or { name = 'x_farming_rope_hit', gain = 0.7 }
    tbl.dug = tbl.dug or { name = 'x_farming_rope_dug', gain = 0.2 }
    tbl.place = tbl.place or { name = 'x_farming_rope_hit', gain = 0.8 }
    return tbl
end

function x_farming.node_sound_pillow_defaults(tbl)
    tbl = tbl or {}
    tbl.footstep = tbl.footstep or { name = 'x_farming_pillow_footstep', gain = 0.1 }
    tbl.dig = tbl.dig or { name = 'x_farming_pillow_hit', gain = 0.15 }
    tbl.dug = tbl.dug or { name = 'x_farming_pillow_dug', gain = 0.2 }
    tbl.place = tbl.place or { name = 'x_farming_pillow_footstep', gain = 0.25 }
    return tbl
end

---how often node timers for plants will tick, +/- some random value
function x_farming.tick_block(pos)
    core.get_node_timer(pos):start(math.random(498, 1287))
end

---how often a growth failure tick is retried (e.g. too dark)
function x_farming.tick_block_short(pos)
    core.get_node_timer(pos):start(math.random(332, 858))
end

-- how often node timers for plants will tick, +/- some random value
function x_farming.tick(pos)
    core.get_node_timer(pos):start(math.random(166, 286))
end
-- how often a growth failure tick is retried (e.g. too dark)
function x_farming.tick_again(pos)
    core.get_node_timer(pos):start(math.random(40, 80))
end

---just shorthand for Luanti metadata handling
function x_farming.meta_get_str(key, pos)
    local meta = core.get_meta(pos)
    return meta:get_string(key)
end

---just shorthand for Luanti metadata handling
function x_farming.meta_set_str(key, value, pos)
    local meta = core.get_meta(pos)
    meta:set_string(key, value)
end

---merge two indexed tables
function x_farming.mergeTables(t1, t2)
    local result = {}
    for _, v in ipairs(t1) do
        table.insert(result, v)
    end
    for _, v in ipairs(t2) do
        table.insert(result, v)
    end
    return result
end

---Change an entire string to Title Case (i.e. capitalise the first letter of each word)
function x_farming.tchelper(first, rest)
    return first:upper() .. rest:lower()
end

--- Hoes - copy from MTG

x_farming.hoe_on_use = function(itemstack, user, pointed_thing, uses)
    local pt = pointed_thing
    -- check if pointing at a node
    if not pt or pt.type ~= 'node' or not pt.under then
        return itemstack
    end

    local under = core.get_node(pt.under)
    local p = { x = pt.under.x, y = pt.under.y + 1, z = pt.under.z }
    local above = core.get_node(p)

    -- return if any of the nodes is not registered
    local under_def = core.registered_nodes[under.name]
    local above_def = core.registered_nodes[above.name]
    if not under_def or not above_def then
        return itemstack
    end

    -- check if the node above the pointed thing is air
    if above.name ~= 'air' then
        return itemstack
    end

    -- check if pointing at soil or tillable obsidian base
    if core.get_item_group(under.name, 'soil') ~= 1
        and core.get_item_group(under.name, 'obsidian_soil_base') ~= 1
    then
        return itemstack
    end

    -- check if (wet) soil defined
    if not under_def.soil or not under_def.soil.wet or not under_def.soil.dry then
        return itemstack
    end

    local player_name = user and user:is_player() and user:get_player_name() or ''

    if core.is_protected(pt.under, player_name) then
        core.record_protection_violation(pt.under, player_name)
        return itemstack
    end

    if core.is_protected(p, player_name) then
        core.record_protection_violation(p, player_name)
        return itemstack
    end

    if pt.above and (pt.above.x ~= p.x or pt.above.y ~= p.y or pt.above.z ~= p.z)
        and core.is_protected(pt.above, player_name)
    then
        core.record_protection_violation(pt.above, player_name)
        return itemstack
    end

    -- turn the node into soil and play sound
    core.set_node(pt.under, { name = under_def.soil.dry })
    core.sound_play('x_farming_dirt_hit', {
        pos = pt.under,
        gain = 0.3,
        max_hear_distance = 16,
    }, true)

    if not core.is_creative_enabled(player_name) then
        -- wear tool
        local wdef = itemstack:get_definition()
        if uses and uses > 0 then
            itemstack:add_wear_by_uses(uses)
        end
        -- tool break sound
        if itemstack:get_count() == 0 and wdef.sound and wdef.sound.breaks then
            core.sound_play(wdef.sound.breaks, {
                pos = pt.above or p,
                gain = 0.5,
                max_hear_distance = 16,
            }, true)
        end
    end
    return itemstack
end

-- Register new hoes
x_farming.register_hoe = function(name, def)
    local _def = table.copy(def)
    -- Check for : prefix (register new hoes in your mod's namespace)
    if name:sub(1, 1) ~= ':' then
        name = ':' .. name
    end
    -- Check def table
    if _def.description == nil then
        _def.description = S('Hoe')
    end
    if _def.short_description == nil then
        _def.short_description = _def.description:match('^[^\n]+') or _def.description
    end
    if _def.inventory_image == nil then
        _def.inventory_image = 'x_farming_unknown_item.png'
    end
    if _def.max_uses == nil then
        _def.max_uses = 30
    end

    if not _def.on_use then
        _def.on_use = function(itemstack, user, pointed_thing)
            return x_farming.hoe_on_use(itemstack, user, pointed_thing, _def.max_uses)
        end
    end

    if core.get_modpath('mcl_farming') then
        _def.on_place = x_farming.mcl.hoe_on_place_function(_def.max_uses)
    end

    -- MCL
    _def.groups = _def.groups or {}
    _def.sound = { breaks = 'x_farming_tool_breaks' }
    _def.wield_scale = _def.wield_scale or { x = 1, y = 1, z = 1 }

    -- Register the tool
    core.register_tool(name, _def)
    -- Register its recipe
    local craft_output = name:sub(1, 1) == ':' and name:sub(2) or name
    if _def.recipe then
        core.register_craft({
            output = craft_output,
            recipe = _def.recipe
        })
    elseif _def.material then
        core.register_craft({
            output = craft_output,
            recipe = {
                { _def.material, _def.material },
                { '', 'group:stick' },
                { '', 'group:stick' }
            }
        })
    end
end

--
-- Log API / helpers - copy from MTG
--

local log_non_player_actions = core.settings:get_bool('log_non_player_actions', false)

local is_pos = function(v)
    return type(v) == 'table' and
        type(v.x) == 'number' and type(v.y) == 'number' and type(v.z) == 'number'
end

function x_farming.log_player_action(player, ...)
    if not player then
        return
    end

    local is_p = player:is_player()
    local msg = is_p and player:get_player_name() or ''
    if player.is_fake_player or not is_p then
        if not log_non_player_actions then
            return
        end
        msg = msg .. '(' .. (type(player.is_fake_player) == 'string'
            and player.is_fake_player or '*') .. ')'
    end
    for _, v in ipairs({ ... }) do
        -- translate pos
        local part = is_pos(v) and core.pos_to_string(v) or v
        -- no leading spaces before punctuation marks
        msg = msg .. (string.match(part, '^[;,.]') and '' or ' ') .. part
    end
    core.log('action', msg)
end

function x_farming.set_inventory_action_loggers(def, name)
    def.on_metadata_inventory_move = function(pos, from_list, from_index, to_list, to_index, count, player)
        x_farming.log_player_action(player, 'moves stuff in', name, 'at', pos)
    end
    def.on_metadata_inventory_put = function(pos, listname, index, stack, player)
        x_farming.log_player_action(player, 'moves', stack:get_name(), 'to', name, 'at', pos)
    end
    def.on_metadata_inventory_take = function(pos, listname, index, stack, player)
        x_farming.log_player_action(player, 'takes', stack:get_name(), 'from', name, 'at', pos)
    end
end

--
-- Sapling 'on place' function to check protection of node and resulting tree volume
--

function x_farming.sapling_on_place(itemstack, placer, pointed_thing, sapling_name, minp_relative, maxp_relative, interval)
    if not pointed_thing or pointed_thing.type ~= 'node' then
        return itemstack
    end

    -- Position of sapling
    local pos = pointed_thing.under
    local node = core.get_node_or_nil(pos)
    local pdef = node and core.registered_nodes[node.name]

    if not node then
        return itemstack
    end

    if pdef and pdef.on_rightclick and
        not (placer and placer:is_player() and
        placer:get_player_control().sneak)
    then
        return pdef.on_rightclick(pos, node, placer, itemstack, pointed_thing)
    end

    if not pdef or not pdef.buildable_to then
        pos = pointed_thing.above
        node = core.get_node_or_nil(pos)
        pdef = node and core.registered_nodes[node.name]
        if not pdef or not pdef.buildable_to then
            return itemstack
        end
    end

    local player_name = placer and placer:is_player() and placer:get_player_name() or ''

    -- Check sapling position for protection
    if core.is_protected(pos, player_name) then
        core.record_protection_violation(pos, player_name)
        return itemstack
    end

    -- Check tree volume for protection
    if core.is_area_protected(
            vector.add(pos, minp_relative),
            vector.add(pos, maxp_relative),
            player_name,
            interval) then
        core.record_protection_violation(pos, player_name)
        -- Print extra information to explain
        -- core.chat_send_player(player_name,
        -- itemstack:get_definition().description .. ' will intersect protection ' ..
        -- 'on growth')
        core.chat_send_player(
            player_name,
            S('@1 will intersect protection on growth.', itemstack:get_definition().description)
        )
        return itemstack
    end

    x_farming.log_player_action(placer, 'places node', sapling_name, 'at', pos)

    local take_item = not core.is_creative_enabled(player_name)
    local newnode = { name = sapling_name }
    local ndef = core.registered_nodes[sapling_name]
    core.set_node(pos, newnode)

    -- Run callback
    if ndef and ndef.after_place_node then
        -- Deepcopy place_to and pointed_thing because callback can modify it
        if ndef.after_place_node(table.copy(pos), placer, itemstack, table.copy(pointed_thing)) then
            take_item = false
        end
    end

    -- Run script hook
    for _, callback in ipairs(core.registered_on_placenodes) do
        -- Deepcopy pos, node and pointed_thing because callback can modify them
        if callback(table.copy(pos), table.copy(newnode),
                placer, table.copy(node or {}),
                itemstack, table.copy(pointed_thing)) then
            take_item = false
        end
    end

    if take_item then
        itemstack:take_item()
    end

    return itemstack
end

--
-- Leafdecay
--

-- Prevent decay of placed leaves

function x_farming.after_place_leaves(pos, placer, itemstack, pointed_thing)
    if placer and placer:is_player() then
        local node = core.get_node(pos)
        node.param2 = 1
        core.set_node(pos, node)
    end
end

-- Leafdecay
local function leafdecay_after_destruct(pos, oldnode, def)
    for _, v in pairs(core.find_nodes_in_area(vector.subtract(pos, def.radius), vector.add(pos, def.radius), def.leaves)) do
        local node = core.get_node(v)
        local timer = core.get_node_timer(v)
        local is_cocoa = core.get_item_group(node.name, 'cocoa') > 0
        if (node.param2 ~= 1 or is_cocoa) and not timer:is_started() then
            timer:start(math.random(20, 120) / 10)
        end
    end
end

local movement_gravity = tonumber(core.settings:get('movement_gravity')) or 9.81

local function leafdecay_on_timer(pos, def)
    local node = core.get_node(pos)
    local is_cocoa = core.get_item_group(node.name, 'cocoa') > 0

    if is_cocoa then
        local direction = core.facedir_to_dir(node.param2)
        local trunk_pos = vector.add(pos, direction)
        local trunk_node = core.get_node(trunk_pos)
        local has_trunk = false
        for _, t in ipairs(def.trunks) do
            if trunk_node.name == t then
                has_trunk = true
                break
            end
        end
        if has_trunk then
            return false
        end
    elseif core.find_node_near(pos, def.radius, def.trunks) then
        return false
    end

    local drops = core.get_node_drops(node.name)
    for _, item in ipairs(drops) do
        local is_leaf
        for _, v in pairs(def.leaves) do
            if v == item then
                is_leaf = true
            end
        end

        if core.get_item_group(item, 'leafdecay_drop') ~= 0 or not is_leaf then
            core.add_item({
                x = pos.x - 0.5 + math.random(),
                y = pos.y - 0.5 + math.random(),
                z = pos.z - 0.5 + math.random(),
            }, item)
        end
    end

    core.remove_node(pos)
    core.check_for_falling(pos)

    -- spawn a few particles for the removed node
    core.add_particlespawner({
        amount = 8,
        time = 0.001,
        -- Modern attributes (Luanti v5.6+)
        pos = {
            min = vector.new(pos.x - 0.5, pos.y - 0.5, pos.z - 0.5),
            max = vector.new(pos.x + 0.5, pos.y + 0.5, pos.z + 0.5),
        },
        vel = {
            min = vector.new(-0.5, -1, -0.5),
            max = vector.new(0.5, 0, 0.5),
        },
        acc = {
            min = vector.new(0, -movement_gravity, 0),
            max = vector.new(0, -movement_gravity, 0),
        },
        size = { min = 0, max = 0 },
        -- Legacy client fallback (< v5.6)
        minpos = vector.subtract(pos, { x = 0.5, y = 0.5, z = 0.5 }),
        maxpos = vector.add(pos, { x = 0.5, y = 0.5, z = 0.5 }),
        minvel = vector.new(-0.5, -1, -0.5),
        maxvel = vector.new(0.5, 0, 0.5),
        minacc = vector.new(0, -movement_gravity, 0),
        maxacc = vector.new(0, -movement_gravity, 0),
        minsize = 0,
        maxsize = 0,
        node = node,
    })
end

function x_farming.register_leafdecay(def)
    assert(def.leaves)
    assert(def.trunks)
    assert(def.radius)

    -- Expand trunks to include any registered aliases or canonical targets
    local trunk_set = {}
    for _, v in pairs(def.trunks) do
        trunk_set[v] = true
        local target = core.registered_aliases[v]
        if target then
            trunk_set[target] = true
        end
        for alias, tgt in pairs(core.registered_aliases) do
            if tgt == v then
                trunk_set[alias] = true
            end
        end
    end

    local expanded_trunks = {}
    for t in pairs(trunk_set) do
        table.insert(expanded_trunks, t)
    end
    def.trunks = expanded_trunks

    for _, v in ipairs(def.trunks) do
        local old_def = core.registered_nodes[v]
        if old_def then
            local old_after_destruct = old_def.after_destruct
            core.override_item(v, {
                after_destruct = function(pos, oldnode)
                    if old_after_destruct then
                        old_after_destruct(pos, oldnode)
                    end
                    leafdecay_after_destruct(pos, oldnode, def)
                end,
            })
        end
    end

    for _, v in pairs(def.leaves) do
        local old_def = core.registered_nodes[v]
        if old_def then
            local old_on_timer = old_def.on_timer
            core.override_item(v, {
                on_timer = function(pos, elapsed)
                    local res
                    if old_on_timer then
                        res = old_on_timer(pos, elapsed)
                    end
                    local decay_res = leafdecay_on_timer(pos, def)
                    if decay_res ~= nil then
                        return decay_res
                    end
                    return res
                end,
            })
        end
    end
end

-- Seed placement - copy from MTG
function x_farming.place_seed(itemstack, placer, pointed_thing, plantname)
    local pt = pointed_thing
    -- check if pointing at a node
    if not pt then
        return itemstack
    end
    if pt.type ~= 'node' then
        return itemstack
    end

    local under = core.get_node(pt.under)
    local above = core.get_node(pt.above)

    local player_name = placer and placer:is_player() and placer:get_player_name() or ''

    if core.is_protected(pt.under, player_name) then
        core.record_protection_violation(pt.under, player_name)
        return itemstack
    end
    if core.is_protected(pt.above, player_name) then
        core.record_protection_violation(pt.above, player_name)
        return itemstack
    end

    -- return if any of the nodes is not registered
    if not core.registered_nodes[under.name] then
        return itemstack
    end
    if not core.registered_nodes[above.name] then
        return itemstack
    end

    -- check if pointing at the top of the node
    if pt.above.y ~= pt.under.y + 1 then
        return itemstack
    end

    -- check if you can replace the node above the pointed node
    if not core.registered_nodes[above.name].buildable_to then
        return itemstack
    end

    -- check if pointing at soil
    if core.get_item_group(under.name, 'soil') < 2
        and not string.find(under.name, 'mcl_farming:soil')
        and under.name ~= 'x_farming:silt_loam_soil'
    then
        return itemstack
    end

    -- add the node and remove 1 item from the itemstack
    x_farming.log_player_action(placer, 'places node', plantname, 'at', pt.above)
    core.add_node(pt.above, { name = plantname, param2 = 1 })
    x_farming.tick(pt.above)
    if not core.is_creative_enabled(player_name) then
        itemstack:take_item()
    end

    return itemstack
end

x_farming.grow_plant = function(pos, elapsed)
    local node = core.get_node(pos)
    local name = node.name
    local def = core.registered_nodes[name]

    if not def or not def.next_plant then
        -- disable timer for fully grown plant
        return
    end

    -- grow seed
    if core.get_item_group(node.name, 'seed') > 0 and def.fertility then
        local soil_node = core.get_node_or_nil({ x = pos.x, y = pos.y - 1, z = pos.z })
        if not soil_node then
            x_farming.tick_again(pos)
            return
        end
        -- omitted is a check for light, we assume seeds can germinate in the dark.
        for _, v in pairs(def.fertility) do
            if core.get_item_group(soil_node.name, v) ~= 0 or string.find(soil_node.name, 'mcl_farming:soil') then
                local placenode = { name = def.next_plant }
                if def.place_param2 then
                    placenode.param2 = def.place_param2
                end
                core.swap_node(pos, placenode)
                local next_def = core.registered_nodes[def.next_plant]
                if next_def and next_def.next_plant then
                    x_farming.tick(pos)
                end
                return
            end
        end

        x_farming.tick_again(pos)
        return
    end

    -- check if on wet soil
    local below = core.get_node({ x = pos.x, y = pos.y - 1, z = pos.z })
    local soil_group = core.get_item_group(below.name, 'soil')
    if soil_group < 3
        and below.name ~= 'mcl_farming:soil_wet'
        and below.name ~= 'x_farming:silt_loam_soil'
    then
        if soil_group > 0 or string.find(below.name, 'mcl_farming:soil') then
            x_farming.tick_again(pos)
        end
        return
    end

    -- check light
    local light = core.get_node_light(pos)
    if not light or light < def.minlight or light > def.maxlight then
        x_farming.tick_again(pos)
        return
    end

    -- grow
    local placenode = { name = def.next_plant }
    if def.place_param2 then
        placenode.param2 = def.place_param2
    end
    core.swap_node(pos, placenode)

    -- new timer needed?
    local next_def = core.registered_nodes[def.next_plant]
    if next_def and next_def.next_plant then
        x_farming.tick(pos)
    end
    return
end

--- Bone meal callback for farming plants (Mineclonia/MineClone2 compatibility)
--- Called when node is rightclicked with bone meal item (mcl_bone_meal:bone_meal)
---@param itemstack ItemStack | table | nil
---@param user ObjectRef | nil
---@param pointed_thing table | nil
---@param pos table | nil
---@param node table | nil
---@return boolean
function x_farming.on_bone_meal_plant(itemstack, user, pointed_thing, pos, node)
    -- Normalize pos and node across different bonemeal calling conventions
    if not pos or not pos.x then
        if pointed_thing and pointed_thing.under then
            local unode = core.get_node(pointed_thing.under)
            local udef = core.registered_nodes[unode.name]
            if udef and (udef._on_bone_meal or udef._mcl_bonemeal_action) then
                pos = pointed_thing.under
                node = unode
            elseif pointed_thing.above then
                local anode = core.get_node(pointed_thing.above)
                local adef = core.registered_nodes[anode.name]
                if adef and (adef._on_bone_meal or adef._mcl_bonemeal_action) then
                    pos = pointed_thing.above
                    node = anode
                else
                    pos = pointed_thing.under
                    node = unode
                end
            else
                pos = pointed_thing.under
                node = unode
            end
        elseif type(itemstack) == 'table' and itemstack.x then
            pos = itemstack
            node = user
        end
    end

    if not pos then
        return false
    end

    node = node or core.get_node(pos)
    if not node or not node.name then
        return false
    end

    local current_def = core.registered_nodes[node.name]
    if not current_def then
        return false
    end

    -- Protection check
    local player_name = user and user:is_player() and user:get_player_name() or ''
    if player_name ~= '' and core.is_protected(pos, player_name) then
        core.record_protection_violation(pos, player_name)
        return false
    end

    -- Soil / fertility check below
    local below_pos = { x = pos.x, y = pos.y - 1, z = pos.z }
    local below = core.get_node(below_pos)
    local below_def = core.registered_nodes[below.name]
    local is_fertile = false

    if core.get_item_group(below.name, 'soil') > 0
        or string.find(below.name, 'soil') ~= nil
        or below.name == 'mcl_farming:soil'
        or below.name == 'mcl_farming:soil_wet'
        or below.name == 'x_farming:silt_loam_soil'
    then
        is_fertile = true
    elseif current_def.fertility and below_def and below_def.groups then
        for _, v in pairs(current_def.fertility) do
            if below_def.groups[v] and below_def.groups[v] > 0 then
                is_fertile = true
                break
            end
        end
    end

    if not is_fertile then
        return false
    end

    -- Determine crop base name, current step, and max steps
    local nodename = node.name
    local mod_plant = nodename:split(':')
    local modname = mod_plant[1]
    local subname = mod_plant[2] or ''
    local current_step
    local crop_base
    local pname

    if subname:sub(1, 5) == 'seed_' then
        current_step = 0
        pname = subname:sub(6)
        crop_base = modname .. ':' .. pname
    else
        current_step = tonumber(subname:match('_(%d+)$'))
        pname = subname:gsub('_%d+$', '')
        crop_base = modname .. ':' .. pname
    end

    local max_steps = x_farming.farming_steps[crop_base]
        or (x_farming.registered_plants[pname] and x_farming.registered_plants[pname].steps)
        or current_def.steps

    if not max_steps and current_step then
        max_steps = current_step
    end

    if not current_step or not max_steps then
        if current_def.next_plant and core.registered_nodes[current_def.next_plant] then
            local placenode = { name = current_def.next_plant }
            local next_plant_def = core.registered_nodes[current_def.next_plant]
            if next_plant_def.place_param2 then
                placenode.param2 = next_plant_def.place_param2
            elseif node.param2 then
                placenode.param2 = node.param2
            end
            core.swap_node(pos, placenode)
            if next_plant_def.next_plant then
                x_farming.tick(pos)
            else
                core.get_node_timer(pos):stop()
            end
            return true
        end
        return false
    end

    local available_steps = max_steps - current_step
    if available_steps <= 0 then
        -- Mature plant: check if it is a pumpkin or melon stem capable of growing fruit
        local next_plant = current_def.next_plant
        if next_plant and (next_plant == 'x_farming:pumpkin_fruit' or next_plant == 'x_farming:melon_fruit') then
            local fruit_before = core.find_node_near(pos, 1, { next_plant })
            if not fruit_before then
                x_farming.grow_block(pos)
                local fruit_after = core.find_node_near(pos, 1, { next_plant })
                if fruit_after then
                    return true
                end
            end
        end
        -- Normal fully grown plant: cannot grow further, do not waste bone meal
        return false
    end

    -- Advance stage: bonemeal advances crops by 2 to 5 stages
    local advance
    if available_steps <= 1 then
        advance = 1
    else
        advance = math.min(available_steps, math.random(2, 5))
    end

    local new_step = current_step + advance
    local new_plant = crop_base .. '_' .. new_step
    local new_def = core.registered_nodes[new_plant]

    if not new_def then
        if current_def.next_plant and core.registered_nodes[current_def.next_plant] then
            new_plant = current_def.next_plant
            new_def = core.registered_nodes[new_plant]
        else
            return false
        end
    end

    local placenode = { name = new_plant }
    if new_def.place_param2 then
        placenode.param2 = new_def.place_param2
    elseif node.param2 then
        placenode.param2 = node.param2
    end

    core.swap_node(pos, placenode)

    if new_def.next_plant then
        x_farming.tick(pos)
    else
        core.get_node_timer(pos):stop()
    end

    return true
end

--- Bone meal callback for saplings/seedlings (Mineclonia/MineClone2 compatibility)
---@param itemstack ItemStack | table | nil
---@param user ObjectRef | nil
---@param pointed_thing table | nil
---@param pos table | nil
---@param node table | nil
---@return boolean
function x_farming.on_bone_meal_tree(itemstack, user, pointed_thing, pos, node)
    if not pos or not pos.x then
        if pointed_thing and pointed_thing.under then
            pos = pointed_thing.under
        elseif type(itemstack) == 'table' and itemstack.x then
            pos = itemstack
        end
    end
    if not pos then
        return false
    end

    node = node or core.get_node(pos)
    if not node or not node.name then
        return false
    end

    local player_name = user and user:is_player() and user:get_player_name() or ''
    if player_name ~= '' and core.is_protected(pos, player_name) then
        core.record_protection_violation(pos, player_name)
        return false
    end

    local tree_def = x_farming.x_bonemeal.tree_defs[node.name]
    if not tree_def or not tree_def.grow_tree then
        return false
    end

    -- 45% chance to grow per bonemeal attempt, matching Mineclonia tree standard
    if math.random() > 0.45 then
        return true
    end

    local success = tree_def.grow_tree(pos)
    return success ~= false
end

-- Register plants
x_farming.register_plant = function(name, def)
    local mname = name:split(':')[1]
    local pname = name:split(':')[2]

    -- Check def table
    if not def.description then
        def.description = S('Seed')
    end
    if not def.short_description then
        def.short_description = def.description:match('^[^\n]+') or def.description
    end
    if not def.harvest_description then
        def.harvest_description = pname:gsub('^%l', string.upper)
    end
    if not def.harvest_short_description then
        def.harvest_short_description = def.harvest_description:match('^[^\n]+') or def.harvest_description
    end
    if not def.inventory_image then
        def.inventory_image = 'unknown_item.png'
    end
    if not def.steps then
        return nil
    end
    if not def.minlight then
        def.minlight = 1
    end
    if not def.maxlight then
        def.maxlight = 15
    end
    if not def.fertility then
        def.fertility = {}
    end

    x_farming.registered_plants[pname] = def
    x_farming.farming_steps[name] = def.steps

    -- Register seed
    local lbm_nodes = { mname .. ':seed_' .. pname }
    local g = {
        -- MTG
        seed = 1,
        snappy = 3,
        attached_node = 1,
        flammable = 2,
        -- MCL
        handy = 1,
        shearsy = 1,
        deco_block = 1,
        dig_by_water = 1,
        destroy_by_lava_flow = 1,
        dig_by_piston = 1
    }

    for k, v in pairs(def.fertility) do
        g[v] = 1
    end

    if def.groups then
        for group, value in pairs(def.groups) do
            g[group] = value
        end
    end

    local seed_tiles = def.tiles or { def.inventory_image }
    if def.mesh and def.tiles and #def.tiles > 0 then
        local base_tile = type(def.tiles[1]) == 'table' and def.tiles[1] or { name = def.tiles[1] }
        seed_tiles = {
            base_tile,
            { name = def.special_tiles or (mname .. '_' .. pname .. '_seed.png'), backface_culling = false }
        }
    end

    core.register_node(':' .. mname .. ':seed_' .. pname, {
        description = def.description,
        short_description = def.short_description or (def.description and def.description:match('^[^\n]+')) or def.description,
        tiles = seed_tiles,
        inventory_image = def.inventory_image,
        wield_image = def.inventory_image,
        drawtype = def.drawtype or 'signlike',
        mesh = def.mesh,
        use_texture_alpha = def.use_texture_alpha or (def.drawtype == 'mesh' and 'clip' or nil),
        groups = g,
        paramtype = 'light',
        paramtype2 = def.paramtype2 or (def.drawtype == 'mesh' and 'facedir' or 'wallmounted'),
        place_param2 = def.place_param2 or nil, -- this isn't actually used for placement
        walkable = false,
        sunlight_propagates = true,
        selection_box = def.selection_box or {
            type = 'fixed',
            fixed = { -0.5, -0.5, -0.5, 0.5, -5 / 16, 0.5 },
        },
        fertility = def.fertility,
        sounds = x_farming.node_sound_grass_defaults(),
        special_tiles = (def.drawtype ~= 'mesh' and def.special_tiles) and { { name = def.special_tiles, tileable_vertical = true } } or nil,
        visual_scale = def.visual_scale,
        node_dig_prediction = def.node_dig_prediction or '',
        node_placement_prediction = def.node_placement_prediction or nil,

        on_place = def.on_place or function(itemstack, placer, pointed_thing)
            if not pointed_thing or pointed_thing.type ~= 'node' then
                return itemstack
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

            return x_farming.place_seed(itemstack, placer, pointed_thing, mname .. ':seed_' .. pname)
        end,
        after_destruct = def.after_destruct or nil,
        next_plant = mname .. ':' .. pname .. '_1',
        on_timer = def.on_timer or x_farming.grow_plant,
        minlight = def.minlight,
        maxlight = def.maxlight,
        _mcl_blast_resistance = 0,
        _mcl_hardness = 0,
        _on_bone_meal = x_farming.on_bone_meal_plant,
        _mcl_bonemeal_action = x_farming.on_bone_meal_plant,
    })

    core.register_alias(mname .. ':' .. pname .. '_seed', mname .. ':seed_' .. pname)
    core.register_alias(mname .. ':' .. pname .. '_seeds', mname .. ':seed_' .. pname)

    -- Register harvest
    core.register_craftitem(':' .. mname .. ':' .. pname, {
        description = def.harvest_description,
        short_description = def.harvest_short_description or (def.harvest_description and def.harvest_description:match('^[^\n]+')) or def.harvest_description,
        inventory_image = mname .. '_' .. pname .. '.png',
        groups = def.groups or { flammable = 2 },
    })

    -- Register growing steps
    for i = 1, def.steps do
        local base_rarity = 1
        if def.steps ~= 1 then
            base_rarity = 8 - (i - 1) * 7 / (def.steps - 1)
        end
        local drop = {
            items = {
                {items = { mname .. ':' .. pname }, rarity = base_rarity },
                {items = { mname .. ':' .. pname }, rarity = base_rarity * 2 },
                {items = { mname .. ':seed_' .. pname }, rarity = base_rarity },
                {items = { mname .. ':seed_' .. pname }, rarity = base_rarity * 2 },
            }
        }
        local nodegroups = {
            -- MTG
            snappy = 3,
            flammable = 2,
            plant = 1,
            not_in_creative_inventory = 1,
            attached_node = 1,
            -- MCL
            handy = 1,
            shearsy = 1,
            deco_block = 1,
            dig_by_water = 1,
            destroy_by_lava_flow = 1,
            dig_by_piston = 1
        }
        nodegroups[pname] = i

        if def.groups then
            for group, value in pairs(def.groups) do
                nodegroups[group] = value
            end
        end

        local next_plant = nil

        if i < def.steps then
            next_plant = mname .. ':' .. pname .. '_' .. (i + 1)
            lbm_nodes[#lbm_nodes + 1] = mname .. ':' .. pname .. '_' .. i
        end

        local _buildable_to = true

        if def.buildable_to ~= nil then
            _buildable_to = def.buildable_to
        end

        local step_tiles = def.tiles or { mname .. '_' .. pname .. '_' .. i .. '.png' }
        if def.mesh and def.tiles and #def.tiles > 0 then
            local base_tile = type(def.tiles[1]) == 'table' and def.tiles[1] or { name = def.tiles[1] }
            step_tiles = {
                base_tile,
                { name = mname .. '_' .. pname .. '_' .. i .. '.png', backface_culling = false }
            }
        end

        core.register_node(':' .. mname .. ':' .. pname .. '_' .. i, {
            drawtype = def.drawtype or 'plantlike',
            mesh = def.mesh,
            use_texture_alpha = def.use_texture_alpha or (def.drawtype == 'mesh' and 'clip' or nil),
            waving = def.drawtype == 'mesh' and 0 or (def.waving or 1),
            tiles = step_tiles,
            special_tiles = (def.drawtype ~= 'mesh' and def.special_tiles) and { { name = mname .. '_' .. pname .. '_' .. i .. '.png', tileable_vertical = true } } or nil,
            paramtype = 'light',
            sunlight_propagates = true,
            paramtype2 = def.paramtype2 or (def.drawtype == 'mesh' and 'facedir' or nil),
            place_param2 = def.place_param2 or nil,
            visual_scale = def.visual_scale,
            node_dig_prediction = def.node_dig_prediction or '',
            node_placement_prediction = def.node_placement_prediction or nil,
            walkable = false,
            buildable_to = _buildable_to,
            drop = drop,
            selection_box = def['selection_box_' .. i] and def['selection_box_' .. i] or {
                type = 'fixed',
                fixed = { -0.5, -0.5, -0.5, 0.5, -5 / 16, 0.5 },
            },
            groups = nodegroups,
            sounds = x_farming.node_sound_leaves_defaults(),
            next_plant = next_plant,
            on_timer = def.on_timer or x_farming.grow_plant,
            minlight = def.minlight,
            maxlight = def.maxlight,
            _mcl_blast_resistance = 0,
            _mcl_hardness = 0,
            after_destruct = def.after_destruct or nil,
            _on_bone_meal = x_farming.on_bone_meal_plant,
            _mcl_bonemeal_action = x_farming.on_bone_meal_plant,
        })
    end

    -- replacement LBM for pre-nodetimer plants
    core.register_lbm({
        name = ':' .. mname .. ':start_nodetimer_' .. pname,
        nodenames = lbm_nodes,
        action = function(pos, node)
            x_farming.tick_again(pos)
        end,
    })

    -- Return
    local r = {
        seed = mname .. ':seed_' .. pname,
        harvest = mname .. ':' .. pname
    }
    return r
end

---grow blocks next to the plant
function x_farming.grow_block(pos, elapsed)
    local node = core.get_node(pos)
    local random_pos
    local spawn_positions = {}
    local right_pos = { x = pos.x + 1, y = pos.y, z = pos.z }
    local front_pos = { x = pos.x, y = pos.y, z = pos.z + 1 }
    local left_pos = { x = pos.x - 1, y = pos.y, z = pos.z }
    local back_pos = { x = pos.x, y = pos.y, z = pos.z - 1 }
    local right = core.get_node(right_pos)
    local front = core.get_node(front_pos)
    local left = core.get_node(left_pos)
    local back = core.get_node(back_pos)
    local def = core.registered_nodes[node.name]
    if not def or not def.next_plant then
        return
    end

    local children = {}

    ---look for fruits around the stem
    if (right.name == def.next_plant) then
        children.right = right_pos
    end
    if (front.name == def.next_plant) then
        children.front = front_pos
    end
    if (left.name == def.next_plant) then
        children.left = left_pos
    end
    if (back.name == def.next_plant) then
        children.back = back_pos
    end

    ---check if the fruit belongs to this stem
    for side, child_pos in pairs(children) do

        local parent_pos_from_child = x_farming.meta_get_str('parent', child_pos)

        ---disable timer for fully grown plant - fruit for this stem already exists
        if core.pos_to_string(pos) == parent_pos_from_child then
            return
        end
    end

    local function has_floor(p)
        local under = core.get_node({ x = p.x, y = p.y - 1, z = p.z })
        local under_def = core.registered_nodes[under.name]
        return under_def and under_def.walkable and under_def.drawtype ~= 'airlike'
    end

    ---make sure that at least one side of the plant has space to put fruit with a solid floor
    if right.name == 'air' and has_floor(right_pos) then
        table.insert(spawn_positions, right_pos)
    end
    if front.name == 'air' and has_floor(front_pos) then
        table.insert(spawn_positions, front_pos)
    end
    if left.name == 'air' and has_floor(left_pos) then
        table.insert(spawn_positions, left_pos)
    end
    if back.name == 'air' and has_floor(back_pos) then
        table.insert(spawn_positions, back_pos)
    end

    ---plant is closed from all sides
    if #spawn_positions < 1 then
        x_farming.tick_block_short(pos)
        return
    else
        ---pick random from the open sides
        local pick_random = math.random(1, #spawn_positions)
        random_pos = spawn_positions[pick_random]
    end

    ---check light
    local light = core.get_node_light(pos)
    local minlight = def.minlight or 13
    local maxlight = def.maxlight or 15
    if not light or light < minlight or light > maxlight then
        x_farming.tick_block_short(pos)
        return
    end

    ---spawn block
    if random_pos then
        core.set_node(random_pos, { name = def.next_plant })
        x_farming.meta_set_str('parent', core.pos_to_string(pos), random_pos)
    end
    return
end

function x_farming.grow_kiwi_tree(pos)
    local path = core.get_modpath('x_farming') ..
        '/schematics/x_farming_kiwi_tree_from_sapling.mts'
    core.place_schematic({ x = pos.x - 2, y = pos.y, z = pos.z - 2 },
        path, 'random', nil, false)
end

-- 'can grow' function - copy from MTG

function x_farming.can_grow(pos)
    local node_under = core.get_node_or_nil({ x = pos.x, y = pos.y - 1, z = pos.z })
    if not node_under then
        return false
    end

    if core.get_item_group(node_under.name, 'soil') == 0
        and core.get_item_group(node_under.name, 'soil_sapling') == 0
    then
        return false
    end

    local light_level = core.get_node_light(pos)

    if not light_level or light_level < 13 then
        return false
    end

    return true
end

---Grow sapling

function x_farming.grow_sapling(pos)
    if not x_farming.can_grow(pos) then
        ---try again 5 min later
        core.get_node_timer(pos):start(300)
        return
    end

    local node = core.get_node(pos)
    if node.name == 'x_farming:kiwi_sapling' then
        core.log('action', 'A sapling grows into a tree at ' ..
            core.pos_to_string(pos))
        x_farming.grow_kiwi_tree(pos)
    elseif node.name == 'x_farming:christmas_tree_sapling' then
        core.log('action', 'A sapling grows into a tree at ' ..
            core.pos_to_string(pos))
        x_farming.grow_christmas_tree(pos)
    elseif node.name == 'x_farming:pine_nut_sapling' then
        core.log('action', 'A sapling grows into a tree at ' ..
            core.pos_to_string(pos))
        x_farming.grow_pine_nut_tree(pos)
    elseif node.name == 'x_farming:jungle_with_cocoa_sapling' then
        core.log('action', 'A sapling grows into a tree at ' ..
            core.pos_to_string(pos))
        x_farming.grow_jungle_tree(pos)
    end
end

---Grow Large Cactus

function x_farming.grow_large_cactus(pos)
    local path = core.get_modpath('x_farming') ..
        '/schematics/x_farming_large_cactus_from_seedling.mts'
    core.place_schematic({ x = pos.x, y = pos.y, z = pos.z },
        path, 'random', nil, false, 'place_center_x, place_center_z')
end

---Grow Jungle Tree

function x_farming.grow_jungle_tree(pos)
    local path = core.get_modpath('x_farming') ..
        '/schematics/x_farming_jungle_tree_with_cocoa_from_sapling.mts'
    core.place_schematic({ x = pos.x - 2, y = pos.y - 1, z = pos.z - 2 },
        path, nil, nil, false)
end

---Pine Nut Tree

function x_farming.grow_pine_nut_tree(pos)
    local path = core.get_modpath('x_farming') ..
        '/schematics/x_farming_pine_nut_tree_from_sapling.mts'
    core.place_schematic({ x = pos.x - 2, y = pos.y, z = pos.z - 2 },
        path, '0', nil, false)
end

---Christmas Tree

function x_farming.grow_christmas_tree(pos)
    local path
    if math.random() > 0.5 then
        path = core.get_modpath('x_farming') .. '/schematics/x_farming_christmas_tree_large.mts'
        core.place_schematic({ x = pos.x - 2, y = pos.y, z = pos.z - 2 }, path, '0', nil, false)
    else
        path = core.get_modpath('x_farming') .. '/schematics/x_farming_christmas_tree.mts'
        core.place_schematic({ x = pos.x - 1, y = pos.y, z = pos.z - 1 }, path, '0', nil, false)
    end
end

----
--- Crates and Bags
----

function x_farming.tick_crates(pos)
    core.get_node_timer(pos):start(math.random(332, 572))
end

function x_farming.tick_again_crates(pos)
    core.get_node_timer(pos):start(math.random(80, 160))
end

function x_farming.get_crate_or_bag_formspec(pos, label_copy)
    local spos = pos.x .. ',' .. pos.y .. ',' .. pos.z
    local hotbar_bg = ''
    local list_bg = ''

    for i = 0, 7, 1 do
        hotbar_bg = hotbar_bg .. 'image[' .. 0 + i .. ', ' .. 4.85 .. ';1,1;x_farming_crate_ui_bg_hb_slot.png]'
    end

    for row = 0, 2, 1 do
        for i = 0, 7, 1 do
            list_bg = list_bg .. 'image[' .. 0 + i .. ',' .. 6.08 + row .. ';1,1;x_farming_crate_ui_bg_slot.png]'
        end
    end

    local formspec = {
        'size[8,9]',
        'style_type[label;textcolor=#FFFFFF]',
        'background[5,5;1,1;x_farming_crate_ui_bg.png;true]',
        'list[nodemeta:', spos, ';main;0,0.3;8,4;]',
        'list[current_player;main;0,4.85;8,1;]',
        'list[current_player;main;0,6.08;8,3;8]',
        'listring[nodemeta:', spos, ';main]',
        'listring[current_player;main]',
        'label[2,0;' .. core.formspec_escape(label_copy) .. ']',
        list_bg,
        hotbar_bg,
        'image[0,0.3;1,1;x_farming_crate_ui_bg_hb_slot.png]'
    }

    formspec = table.concat(formspec, '')

    return formspec
end

---Crate
function x_farming.register_crate(name, def)
    local _def = table.copy(def) or {}

    _def._custom = _def._custom or {}

    local mod = "x_farming"
    if name:find(":") then
        local n = name:split(":")
        mod = n[1]
        name = n[2]
    end

    _def.name = 'x_farming:' .. name
    _def.description = def.description or name
    _def.short_description = def.short_description or (def.description and def.description:match('^[^\n]+')) or def.description
    _def.drawtype = 'mesh'
    _def.paramtype = 'light'
    _def.paramtype2 = 'facedir'
    _def.mesh = 'x_farming_crate.obj'
    _def.tiles = def.tiles
    _def.use_texture_alpha = 'clip'
    _def.sounds = def.sounds or x_farming.node_sound_wood_defaults()
    _def.is_ground_content = false
    _def.groups = def.groups or {
        -- MTG
        choppy = 2,
        oddly_breakable_by_hand = 2,
        -- MCL
        handy = 1,
        material_wood = 1,
        deco_block = 1,
        fire_encouragement = 3,
        fire_flammability = 4,
        -- ALL
        not_in_creative_inventory = 1,
        flammable = 2
    }
    _def.stack_max = def.stack_max or 1
    _def.mod_origin = mod
    -- MCL
    _def._mcl_hardness = 0.6
    _def._mcl_blast_resistance = 0.6

    if _def._custom.crate_item then
        x_farming.allowed_crate_items[_def._custom.crate_item] = true
    end

    _def.on_construct = function(pos)
        local meta = core.get_meta(pos)
        local inv = meta:get_inventory()
        meta:set_string('infotext', _def.short_description)
        meta:set_string('owner', '')
        inv:set_size('main', 1)
    end

    _def.after_place_node = function(pos, placer, itemstack, pointed_thing)
        local meta = core.get_meta(pos)
        local meta_st = itemstack and itemstack:get_meta()
        local crate_inv = meta_st and core.deserialize(meta_st:get_string('crate_inv'))
        local inv = meta:get_inventory()

        if crate_inv then
            inv:add_item('main', ItemStack(crate_inv))
        end

        local node = core.get_node(pos)
        local p_name = placer and placer:is_player() and placer:get_player_name() or ''

        meta:set_string('owner', p_name)

        if not inv:is_empty('main') then
            local inv_stack = inv:get_stack('main', 1)

            meta:set_string('infotext', _def.short_description
                .. ' (' .. S('owned by') .. ' ' .. meta:get_string('owner') .. ')\n'
                .. inv_stack:get_description() .. '\n' .. S('Quantity') .. ': ' .. inv_stack:get_count())

            if not core.get_node_timer(pos):is_started() then
                x_farming.tick_crates(pos)
            end
        else
            local swap_node = core.registered_nodes['x_farming:crate_empty']
            if swap_node and inv:is_empty('main') and node.name ~= swap_node.name then
                core.swap_node(pos, { name = swap_node.name, param2 = node.param2 })
                meta:set_string('infotext', swap_node.short_description
                    .. ' (' .. S('owned by') .. ' ' .. meta:get_string('owner') .. ')')
            end
        end
    end

    _def.on_rightclick = function(pos, node, clicker, itemstack, pointed_thing)
        if not clicker or not clicker:is_player() then
            return itemstack
        end

        local p_name = clicker:get_player_name()
        if core.is_protected(pos, p_name) then
            core.record_protection_violation(pos, p_name)
            return itemstack
        end

        local meta = core.get_meta(pos)
        local inv = meta:get_inventory()
        local inv_stack = inv:get_stack('main', 1)
        local label_copy = _def.short_description .. ' (' .. S('owned by') .. ' ' .. meta:get_string('owner')
            .. ')\n' .. inv_stack:get_description()
        core.show_formspec(p_name, _def.name, x_farming.get_crate_or_bag_formspec(pos, label_copy))
        core.sound_play('x_farming_wood_hit', { gain = 0.3, pos = pos, max_hear_distance = 10 }, true)
    end

    _def.on_blast = function(pos, intensity)
        if core.is_protected(pos, '') then
            return
        end

        local drops = {}
        local inv = core.get_meta(pos):get_inventory()
        local n = #drops

        for i = 1, inv:get_size('main') do
            local stack = inv:get_stack('main', i)
            if stack:get_count() > 0 then
                drops[n + 1] = stack:to_table()
                n = n + 1
            end
        end

        drops[#drops + 1] = _def.name
        core.remove_node(pos)
        return drops
    end

    _def.can_dig = function(pos, player)
        local p_name = player and player:is_player() and player:get_player_name() or ''
        return not core.is_protected(pos, p_name)
    end

    _def.preserve_metadata = function(pos, oldnode, oldmeta, drops)
        local stack = drops and drops[1]
        if not stack then
            return
        end

        local meta = core.get_meta(pos)
        local inv = meta:get_inventory()
        local meta_drop = stack:get_meta()

        local inv_stack
        if not inv:is_empty('main') then
            inv_stack = inv:get_stack('main', 1)
        elseif oldmeta and oldmeta.inventory and oldmeta.inventory.main and oldmeta.inventory.main[1] then
            inv_stack = ItemStack(oldmeta.inventory.main[1])
        end

        if inv_stack and not inv_stack:is_empty() then
            meta_drop:set_string('crate_inv', core.serialize(inv_stack:to_table()))
            meta_drop:set_string('description', stack:get_description() .. '\n' .. inv_stack:get_description()
                .. '\n' .. S('Quantity') .. ': ' .. inv_stack:get_count())

            return
        end
    end

    _def.allow_metadata_inventory_put = function(pos, listname, index, stack, player)
        local p_name = player and player:is_player() and player:get_player_name() or ''
        local st_name = stack:get_name()

        if core.is_protected(pos, p_name)
            or (
                not x_farming.allowed_crate_items[st_name]
                and core.get_item_group(st_name, 'fish') == 0
            )
        then
            return 0
        end

        return stack:get_count()
    end

    _def.allow_metadata_inventory_take = function(pos, listname, index, stack, player)
        local p_name = player and player:is_player() and player:get_player_name() or ''
        if core.is_protected(pos, p_name) then
            return 0
        end

        return stack:get_count()
    end

    _def.on_metadata_inventory_put = function(pos, listname, index, stack, player)
        local stack_name = stack:get_name()

        if not stack_name or stack_name == '' then
            return
        end

        local meta = core.get_meta(pos)
        local inv = meta:get_inventory()
        local node = core.get_node(pos)
        local inv_stack = inv:get_stack('main', 1)
        local split_name = stack_name:split(':')
        local item_key = split_name[2] and split_name[2]:gsub('_item$', '') or ''

        if core.get_item_group(stack_name, 'fish') ~= 0 then
            item_key = 'fish'
        elseif stack_name == 'x_farming:cotton' then
            item_key = 'cotton2'
        elseif item_key == 'pumpkin' then
            item_key = 'pumpkin_block'
        end

        local swap_node = core.registered_nodes['x_farming:crate_' .. item_key .. '_3']

        if not swap_node then
            return
        end

        if not inv:is_empty(listname) and node.name ~= swap_node.name then
            core.swap_node(pos, { name = swap_node.name, param2 = node.param2 })

            if player and player:is_player() then
                local p_name = player:get_player_name()
                local label_copy = swap_node.short_description .. ' (' .. S('owned by') .. ' ' .. meta:get_string('owner') .. ')\n'
                    .. inv_stack:get_description()

                core.show_formspec(p_name, _def.name, x_farming.get_crate_or_bag_formspec(pos, label_copy))
            end
        end

        meta:set_string('infotext', swap_node.short_description .. ' (' .. S('owned by')
            .. ' ' .. meta:get_string('owner') .. ')\n'
            .. inv_stack:get_description() .. '\n' .. S('Quantity') .. ': ' .. inv_stack:get_count())

        if not core.get_node_timer(pos):is_started() then
            x_farming.tick_crates(pos)
        end
    end

    _def.on_metadata_inventory_take = function(pos, listname, index, stack, player)
        local meta = core.get_meta(pos)
        local inv = meta:get_inventory()
        local inv_stack = inv:get_stack('main', 1)
        local node = core.get_node(pos)

        if inv:is_empty(listname) then
            core.get_node_timer(pos):stop()
            local swap_node = core.registered_nodes['x_farming:crate_empty']

            if swap_node then
                core.swap_node(pos, { name = swap_node.name, param2 = node.param2 })
                meta:set_string('infotext', swap_node.short_description
                    .. ' (' .. S('owned by') .. ' ' .. meta:get_string('owner') .. ')')

                if player and player:is_player() then
                    local p_name = player:get_player_name()
                    local label_copy = swap_node.short_description .. ' (' .. S('owned by') .. ' '
                        .. meta:get_string('owner') .. ')\n' .. inv_stack:get_description()

                    core.show_formspec(p_name, _def.name, x_farming.get_crate_or_bag_formspec(pos, label_copy))
                end
            end
        else
            local node_def = core.registered_nodes[node.name]

            if node_def then
                meta:set_string('infotext', node_def.short_description
                    .. ' (' .. S('owned by') .. ' ' .. meta:get_string('owner') .. ')\n'
                    .. inv_stack:get_description() .. '\n' .. S('Quantity') .. ': ' .. inv_stack:get_count())
            end
        end
    end

    _def.on_timer = function(pos, elapsed)
        if _def.name == 'x_farming:crate_empty' then
            return false
        end

        local meta = core.get_meta(pos)
        local inv = meta:get_inventory()
        if not inv or inv:is_empty('main') then
            return false
        end

        local pos_above = { x = pos.x, y = pos.y + 1, z = pos.z }
        local node_above = core.get_node(pos_above)

        if not node_above then
            x_farming.tick_again_crates(pos)
            return
        end

        if node_above.name ~= 'air' then
            x_farming.tick_again_crates(pos)
            return
        end

        local rand1 = math.random(1, 2) / 10

        core.add_particlespawner({
            amount = 60,
            time = 15,
            -- Modern attributes (Luanti v5.6+)
            pos = {
                min = vector.new(pos_above.x - 0.1, pos_above.y - 0.3, pos_above.z - 0.1),
                max = vector.new(pos_above.x + 0.1, pos_above.y + 0.4, pos_above.z + 0.1),
            },
            vel = {
                min = vector.new(-rand1, -rand1, -rand1),
                max = vector.new(rand1, rand1, rand1),
            },
            acc = {
                min = vector.new(-rand1, -rand1, -rand1),
                max = vector.new(rand1, rand1, rand1),
            },
            exptime = { min = 1, max = 1.5 },
            size = { min = 0.1, max = 0.3 },
            -- Legacy client fallback (< v5.6)
            minpos = { x = pos_above.x - 0.1, y = pos_above.y - 0.3, z = pos_above.z - 0.1 },
            maxpos = { x = pos_above.x + 0.1, y = pos_above.y + 0.4, z = pos_above.z + 0.1 },
            minvel = { x = rand1 * -1, y = rand1 * -1, z = rand1 * -1 },
            maxvel = { x = rand1, y = rand1, z = rand1 },
            minacc = { x = rand1 * -1, y = rand1 * -1, z = rand1 * -1 },
            maxacc = { x = rand1, y = rand1, z = rand1 },
            minexptime = 1,
            maxexptime = 1.5,
            minsize = 0.1,
            maxsize = 0.3,
            texture = 'x_farming_fly.png',
            collisiondetection = true,
            object_collision = true,
        })

        x_farming.tick_crates(pos)
    end

    x_farming.registered_crates[_def.name] = _def

    if _def.name ~= 'x_farming:crate_empty' then
        table.insert(x_farming.lbm_nodenames_crates, _def.name)
    end

    core.register_node(_def.name, _def)
end

---Bag
function x_farming.register_bag(name, def)
    local _def = table.copy(def) or {}

    _def._custom = _def._custom or {}

    _def.name = 'x_farming:' .. name
    _def.description = def.description or name
    _def.short_description = def.short_description or (def.description and def.description:match('^[^\n]+')) or def.description
    _def.drawtype = 'mesh'
    _def.paramtype = 'light'
    _def.paramtype2 = 'facedir'
    _def.mesh = 'x_farming_bag.obj'
    _def.tiles = def.tiles
    _def.use_texture_alpha = 'clip'
    _def.sounds = def.sounds or x_farming.node_sound_sand_defaults()
    _def.is_ground_content = false
    _def.groups = def.groups or {
        -- MTG
        choppy = 2,
        oddly_breakable_by_hand = 2,
        -- MCL
        handy = 1,
        building_block = 1,
        deco_block = 1,
        -- ALL
        not_in_creative_inventory = 1,
        flammable = 2
    }
    -- MCL
    _def._mcl_hardness = 0.6
    _def._mcl_blast_resistance = 0.6
    _def.stack_max = def.stack_max or 1
    _def.mod_origin = 'x_farming'

    if _def._custom.bag_item then
        x_farming.allowed_bag_items[_def._custom.bag_item] = true
    end

    _def.on_construct = function(pos)
        local meta = core.get_meta(pos)
        local inv = meta:get_inventory()
        meta:set_string('infotext', _def.short_description)
        meta:set_string('owner', '')
        inv:set_size('main', 1)
    end

    _def.after_place_node = function(pos, placer, itemstack, pointed_thing)
        local meta = core.get_meta(pos)
        local meta_st = itemstack and itemstack:get_meta()
        local bag_inv = meta_st and core.deserialize(meta_st:get_string('bag_inv'))
        local inv = meta:get_inventory()

        if bag_inv then
            inv:add_item('main', ItemStack(bag_inv))
        end

        local node = core.get_node(pos)
        local p_name = placer and placer:is_player() and placer:get_player_name() or ''

        meta:set_string('owner', p_name)

        if not inv:is_empty('main') then
            local inv_stack = inv:get_stack('main', 1)

            meta:set_string('infotext', _def.short_description .. ' (' .. S('owned by') .. ' '
                .. meta:get_string('owner') .. ')\n' .. inv_stack:get_description()
                .. '\n' .. S('Quantity') .. ': ' .. inv_stack:get_count())
        else
            local swap_node = core.registered_nodes['x_farming:bag_empty']
            if swap_node and inv:is_empty('main') and node.name ~= swap_node.name then
                core.swap_node(pos, { name = swap_node.name, param2 = node.param2 })
                meta:set_string('infotext', swap_node.short_description
                    .. ' (' .. S('owned by') .. ' ' .. meta:get_string('owner') .. ')')
            end
        end
    end

    _def.on_rightclick = function(pos, node, clicker, itemstack, pointed_thing)
        if not clicker or not clicker:is_player() then
            return itemstack
        end

        local p_name = clicker:get_player_name()

        if core.is_protected(pos, p_name) then
            core.record_protection_violation(pos, p_name)
            return itemstack
        end

        local meta = core.get_meta(pos)
        local inv = meta:get_inventory()
        local inv_stack = inv:get_stack('main', 1)
        local label_copy = _def.short_description .. ' (' .. S('owned by') .. ' ' .. meta:get_string('owner') .. ')\n'
            .. inv_stack:get_description()
        core.show_formspec(p_name, _def.name, x_farming.get_crate_or_bag_formspec(pos, label_copy))
        core.sound_play('x_farming_sand_footstep', { gain = 0.3, pos = pos, max_hear_distance = 10 }, true)
    end

    _def.on_blast = function(pos, intensity)
        if core.is_protected(pos, '') then
            return
        end

        local drops = {}
        local inv = core.get_meta(pos):get_inventory()
        local n = #drops

        for i = 1, inv:get_size('main') do
            local stack = inv:get_stack('main', i)
            if stack:get_count() > 0 then
                drops[n + 1] = stack:to_table()
                n = n + 1
            end
        end

        drops[#drops + 1] = _def.name
        core.remove_node(pos)
        return drops
    end

    _def.can_dig = function(pos, player)
        local p_name = player and player:is_player() and player:get_player_name() or ''
        return not core.is_protected(pos, p_name)
    end

    _def.preserve_metadata = function(pos, oldnode, oldmeta, drops)
        local stack = drops and drops[1]
        if not stack then
            return
        end

        local meta = core.get_meta(pos)
        local inv = meta:get_inventory()
        local meta_drop = stack:get_meta()

        local inv_stack
        if not inv:is_empty('main') then
            inv_stack = inv:get_stack('main', 1)
        elseif oldmeta and oldmeta.inventory and oldmeta.inventory.main and oldmeta.inventory.main[1] then
            inv_stack = ItemStack(oldmeta.inventory.main[1])
        end

        if inv_stack and not inv_stack:is_empty() then
            meta_drop:set_string('bag_inv', core.serialize(inv_stack:to_table()))
            meta_drop:set_string('description', stack:get_description() .. '\n'
                .. inv_stack:get_description() .. '\n' .. S('Quantity') .. ': ' .. inv_stack:get_count())

            return
        end
    end

    _def.allow_metadata_inventory_put = function(pos, listname, index, stack, player)
        local p_name = player and player:is_player() and player:get_player_name() or ''
        if core.is_protected(pos, p_name) or not x_farming.allowed_bag_items[stack:get_name()] then
            return 0
        end

        return stack:get_count()
    end

    _def.allow_metadata_inventory_take = function(pos, listname, index, stack, player)
        local p_name = player and player:is_player() and player:get_player_name() or ''
        if core.is_protected(pos, p_name) then
            return 0
        end

        return stack:get_count()
    end

    _def.on_metadata_inventory_put = function(pos, listname, index, stack, player)
        local stack_name = stack:get_name()

        if not stack_name or stack_name == '' then
            return
        end

        local meta = core.get_meta(pos)
        local inv = meta:get_inventory()
        local split_name = stack_name:split(':')
        local node = core.get_node(pos)
        local swap_node = core.registered_nodes['x_farming:bag_' .. split_name[2]]
        local inv_stack = inv:get_stack('main', 1)

        if not swap_node then
            return
        end

        if not inv:is_empty(listname) and node.name ~= swap_node.name then
            core.swap_node(pos, { name = swap_node.name, param2 = node.param2 })

            if player and player:is_player() then
                local p_name = player:get_player_name()
                local label_copy = swap_node.short_description .. ' (' .. S('owned by') .. ' ' .. meta:get_string('owner') .. ')\n'
                    .. inv_stack:get_description()

                core.show_formspec(p_name, _def.name, x_farming.get_crate_or_bag_formspec(pos, label_copy))
            end
        end

        meta:set_string('infotext', swap_node.short_description .. ' (' .. S('owned by')
            .. ' ' .. meta:get_string('owner') .. ')\n'
            .. inv_stack:get_description() .. '\n' .. S('Quantity') .. ': ' .. inv_stack:get_count())
    end

    _def.on_metadata_inventory_take = function(pos, listname, index, stack, player)
        local meta = core.get_meta(pos)
        local inv = meta:get_inventory()
        local inv_stack = inv:get_stack('main', 1)
        local node = core.get_node(pos)

        if inv:is_empty(listname) then
            local swap_node = core.registered_nodes['x_farming:bag_empty']

            if swap_node then
                core.swap_node(pos, { name = swap_node.name, param2 = node.param2 })
                meta:set_string('infotext', swap_node.short_description
                    .. ' (' .. S('owned by') .. ' ' .. meta:get_string('owner') .. ')')

                if player and player:is_player() then
                    local p_name = player:get_player_name()
                    local label_copy = swap_node.short_description
                        .. ' (' .. S('owned by') .. ' ' .. meta:get_string('owner') .. ')\n' .. inv_stack:get_description()

                    core.show_formspec(p_name, _def.name, x_farming.get_crate_or_bag_formspec(pos, label_copy))
                end
            end
        else
            local node_def = core.registered_nodes[node.name]

            if node_def then
                meta:set_string('infotext', node_def.short_description .. ' (' .. S('owned by') .. ' '
                    .. meta:get_string('owner') .. ')\n' .. inv_stack:get_description()
                    .. '\n' .. S('Quantity') .. ': ' .. inv_stack:get_count())
            end
        end
    end

    core.register_node(_def.name, _def)
end

--
---Bonemeal
--

------------
---Main API for x_bonemeal Mod
---@author Juraj Vajda
---@license GNU LGPL 2.1
----

---Check if creative mode is enabled for player
---@param name string name
---@return boolean
function x_farming.x_bonemeal.is_creative(name)
    return core.is_creative_enabled(name)
end

---Check if node has a soil below its self
---@param under Vector of position
---@return boolean
function x_farming.x_bonemeal.is_on_soil(under)
    local below = core.get_node_or_nil({ x = under.x, y = under.y - 1, z = under.z })

    if not below then
        return false
    end

    if core.get_item_group(below.name, 'soil') == 0
        and core.get_item_group(below.name, 'soil_sapling') == 0
        and below.name ~= 'mcl_farming:soil_wet'
    then
        return false
    end

    return true
end

---Check if node has a sand below its self
---@param under Vector of position
---@return boolean
function x_farming.x_bonemeal.is_on_sand(under)
    local below = core.get_node_or_nil({ x = under.x, y = under.y - 1, z = under.z })

    if not below then
        return false
    end

    if core.get_item_group(below.name, 'sand') == 0
        and core.get_item_group(below.name, 'everness_sand') == 0
    then
        return false
    end

    return true
end

---Growth steps for farming plants, tracked in x_farming.farming_steps
local farming_steps = x_farming.farming_steps

---Particle and sound effect after the bone meal is successfully used
---@param pos Vector containing position
function x_farming.x_bonemeal.particle_effect(pos)
    core.sound_play('x_farming_x_bonemeal_grow', {
        pos = pos,
        gain = 0.5,
    })

    core.add_particlespawner({
        amount = 6,
        time = 3,
        -- Modern attributes (Luanti v5.6+)
        pos = {
            min = vector.new(pos.x - 0.4, pos.y - 0.4, pos.z - 0.4),
            max = vector.new(pos.x + 0.4, pos.y, pos.z + 0.4),
        },
        vel = {
            min = vector.new(0, 0, 0),
            max = vector.new(0, 0.1, 0),
        },
        acc = {
            min = vector.new(0, 0, 0),
            max = vector.new(0, 0.1, 0),
        },
        exptime = { min = 2, max = 3 },
        size = { min = 1, max = 3 },
        -- Legacy client fallback (< v5.6)
        minpos = { x = pos.x - 0.4, y = pos.y - 0.4, z = pos.z - 0.4 },
        maxpos = { x = pos.x + 0.4, y = pos.y, z = pos.z + 0.4 },
        minvel = { x = 0, y = 0, z = 0 },
        maxvel = { x = 0, y = 0.1, z = 0 },
        minacc = { x = 0, y = 0, z = 0 },
        maxacc = { x = 0, y = 0.1, z = 0 },
        minexptime = 2,
        maxexptime = 3,
        minsize = 1,
        maxsize = 3,
        texture = 'x_farming_x_bonemeal_particles.png',
        animation = {
            type = 'vertical_frames',
            aspect_w = 8,
            aspect_h = 8,
            length = 3,
        },
    })
end

function x_farming.x_bonemeal.tableContains(tbl, value)
    local found = false

    if not tbl or type(tbl) ~= 'table' then
        return found
    end

    for _, v in ipairs(tbl) do
        if v == value then
            found = true
            break
        end
    end

    return found
end

function x_farming.x_bonemeal.groupContains(groups, fertility, value)
    local found = false

    if not groups or type(groups) ~= 'table' then
        return found
    end

    if groups[fertility] and groups[fertility] == value then
        found = true
    end

    return found
end

---Handle growth of decorations based on biome
---@param itemstack ItemStack
---@param user ObjectRef | nil
---@param pointed_thing PointedThingDef
---@return { ['success']: boolean, ['itemstack']: ItemStack }
function x_farming.x_bonemeal.grow_grass_and_flowers(itemstack, user, pointed_thing)
    local result = {
        success = false,
        itemstack = itemstack
    }
    local node = core.get_node(pointed_thing.under)

    if not node then
        return result
    end

    local pos0 = vector.subtract(pointed_thing.under, 3)
    local pos1 = vector.add(pointed_thing.under, 3)
    local biome_data = core.get_biome_data(pointed_thing.under)

    if not biome_data then
        return result
    end

    local biome_name = core.get_biome_name(biome_data.biome)

    if not biome_name then
        return result
    end

    local random_number = math.random(2, 6)
    local registered_decorations_filtered = {}
    ---@type ItemStack | nil
    local returned_itemstack
    local node_def = core.registered_nodes[node.name]
    local below_water = false
    local floats_on_water = false
    local node_in_decor = false
    local positions_dirty
    local positions = {}
    local decor_place_on = {}
    -- print('biome_name', biome_name)

    ---check 1 node below pointed node (floats on water)
    local test_node = core.get_node({
        x = pointed_thing.under.x,
        y = pointed_thing.under.y - 1,
        z = pointed_thing.under.z
    })
    local test_node_def = core.registered_nodes[test_node.name]

    if test_node_def
        and test_node_def.liquidtype == 'source'
        and core.get_item_group(test_node_def.name, 'water') > 0
    then
        floats_on_water = true
    end

    ---check 2 nodes above pointed nodes (below water)
    local water_nodes_above = 0
    for i = 1, 2 do
        local test_node2 = core.get_node({
            x = pointed_thing.under.x,
            y = pointed_thing.under.y + i,
            z = pointed_thing.under.z
        })
        local test_node_def2 = core.registered_nodes[test_node2.name]

        if test_node_def2
            and test_node_def2.liquidtype == 'source'
            and core.get_item_group(test_node_def2.name, 'water') > 0
        then
            water_nodes_above = water_nodes_above + 1
        end
    end

    if water_nodes_above == 2 then
        below_water = true
    end

    if below_water then
        positions_dirty = core.find_nodes_in_area(pos0, pos1, node.name)
    elseif floats_on_water then
        positions_dirty = core.find_nodes_in_area(pos0, pos1, 'air')
    else
        positions_dirty = core.find_nodes_in_area_under_air(pos0, pos1, node.name)
    end

    ---find suitable decorations
    for _, v in pairs(core.registered_decorations) do
        ---only for 'simple' decoration types
        if v.deco_type == 'simple' then
            ---filter based on biome name in `biomes` table and node name in `place_on` table
            if x_farming.x_bonemeal.tableContains(v.biomes, biome_name) then
                table.insert(registered_decorations_filtered, v)
            end
        end

        ---clicked node is in decoration
        local _decoration = v.decoration

        if type(v.decoration) == 'string' then
            _decoration = { v.decoration }
        end

        if x_farming.x_bonemeal.tableContains(_decoration, node.name) then
            node_in_decor = true
        end

        ---all nodes on which decoration can be placed on
        ---indexed by name
        if not decor_place_on[v.place_on] then
            if type(v.place_on) == 'string' then
                decor_place_on[v.place_on] = true
            elseif type(v.place_on) == 'table' then
                for _, v2 in ipairs(v.place_on) do
                    decor_place_on[v2] = true
                end
            end
        end
    end

    ---find suitable positions
    for j, pos_value in ipairs(positions_dirty) do
        local node_at_pos = core.get_node(pos_value)

        if below_water then
            ---below water
            local water_nodes_above2 = 0

            ---check if 2 nodes above are water
            for i = 1, 2 do
                local test_node3 = core.get_node({ x = pos_value.x, y = pos_value.y + i, z = pos_value.z })
                local test_node_def3 = core.registered_nodes[test_node3.name]

                if test_node_def3
                    and test_node_def3.liquidtype == 'source'
                    and core.get_item_group(test_node_def3.name, 'water') > 0
                then
                    water_nodes_above2 = water_nodes_above2 + 1
                end
            end

            if water_nodes_above2 == 2 and decor_place_on[node_at_pos.name] then
                table.insert(positions, pos_value)
            end
        else
            ---above water (not on water)
            if decor_place_on[node_at_pos.name] then
                table.insert(positions, pos_value)
            end
        end
    end

    ---find suitable positions (float on water)
    if floats_on_water then
        for _, pos_value in ipairs(positions_dirty) do
            local node_at_pos_below = core.get_node({ x = pos_value.x, y = pos_value.y - 1, z = pos_value.z })
            local test_node_def4 = core.registered_nodes[node_at_pos_below.name]

            if test_node_def4
                and test_node_def4.liquidtype == 'source'
                and core.get_item_group(test_node_def4.name, 'water') > 0
            then
                table.insert(positions, pos_value)
            end
        end
    end

    local returned_itemstack_success = 0

    ---place decorations on random positions
    if #positions > 0 and #registered_decorations_filtered > 0 then
        for i = 1, random_number do
            local idx = math.random(1, #positions)
            local random_pos = positions[idx]
            local random_decor = registered_decorations_filtered[math.random(1, #registered_decorations_filtered)]
            local random_decor_item = random_decor.decoration

            if floats_on_water and node_in_decor then
                random_decor_item = node.name
            elseif type(random_decor.decoration) == 'table' then
                random_decor_item = random_decor.decoration[math.random(1, #random_decor.decoration)]
            end

            local random_decor_item_def = core.registered_nodes[random_decor_item]

            if random_pos and random_decor_item_def and random_decor_item_def.drawtype ~= 'airlike' then
                local player_name = user and user:is_player() and user:get_player_name() or ''
                local pos_y = floats_on_water and 0 or (random_decor.place_offset_y or 1)
                local target_pos = {
                    x = random_pos.x,
                    y = random_pos.y + pos_y,
                    z = random_pos.z
                }

                if not core.is_protected(target_pos, player_name) then
                    if random_decor_item_def.on_place and node_def and not node_def.on_rightclick then
                        ---on_place
                        local pt = {
                            type = 'node',
                            above = target_pos,
                            under = {
                                x = random_pos.x,
                                y = floats_on_water and (random_pos.y - 1) or random_pos.y,
                                z = random_pos.z
                            }
                        }

                        returned_itemstack = random_decor_item_def.on_place(ItemStack(random_decor_item), user, pt)

                        if returned_itemstack and returned_itemstack:is_empty() then
                            returned_itemstack_success = returned_itemstack_success + 1
                            x_farming.x_bonemeal.particle_effect(pt.above)
                        end
                    else
                        ---everything else
                        x_farming.x_bonemeal.particle_effect(random_pos)
                        core.set_node(target_pos, { name = random_decor_item })
                        returned_itemstack_success = returned_itemstack_success + 1
                    end
                end

                table.remove(positions, idx)
            end
        end
    else
        return result
    end

    ---take item
    local p_name = user and user:is_player() and user:get_player_name() or ''
    if p_name ~= '' and returned_itemstack_success > 0
        and not x_farming.x_bonemeal.is_creative(p_name)
    then
        itemstack:take_item()
    end

    if returned_itemstack_success > 0 then
        result.success = true
    end
    result.itemstack = itemstack
    return result
end

---Handle farming and farming addons plants.
---Adapted from farming mod to omit unnecessary checks (e.g. light)
---@param itemstack ItemStack
---@param user ObjectRef | nil
---@param pointed_thing PointedThingDef
---@return { ['success']: boolean, ['itemstack']: ItemStack }
function x_farming.x_bonemeal.grow_farming(itemstack, user, pointed_thing)
    local pos_center = pointed_thing.under
    if pointed_thing.above then
        local above_node = core.get_node(pointed_thing.above)
        if core.get_item_group(above_node.name, 'plant') > 0 or core.get_item_group(above_node.name, 'seed') > 0 then
            pos_center = pointed_thing.above
        end
    end

    local pos0 = vector.subtract(pos_center, 3)
    local pos1 = vector.add(pos_center, 3)
    local positions = core.find_nodes_in_area(pos0, pos1, { 'group:plant', 'group:seed' })
    local player_name = user and user:get_player_name() or ''
    local take_item = false

    for _, pos in ipairs(positions) do
        if not core.is_protected(pos, player_name) then
            local isFertile = false
            local replace_node_name = core.get_node(pos).name

        ---check if on wet soil
        local below = core.get_node({ x = pos.x, y = pos.y - 1, z = pos.z })
        local below_def = core.registered_nodes[below.name]

        if core.get_item_group(below.name, 'soil') == 3
            or below.name == 'mcl_farming:soil_wet'
            or below.name == 'x_farming:silt_loam_soil'
        then
            local current_step = tonumber(replace_node_name:match('_(%d+)$'))
            local max_step = farming_steps[replace_node_name:gsub('_%d+', '', 1)]

            ---check if seed
            ---farming:seed_wheat
            local mod_plant = replace_node_name:split(':')
            local modname = mod_plant[1]
            local nodename = mod_plant[2] or ''
            local seed_name = replace_node_name

            if nodename:sub(1, 5) == 'seed_' then
                current_step = 0
                local crop_base = nodename:sub(6)
                replace_node_name = modname .. ':' .. crop_base
                max_step = farming_steps[replace_node_name]
                replace_node_name = replace_node_name .. '_' .. current_step
            else
                local crop_base = nodename:gsub('_%d+$', '')
                seed_name = modname .. ':seed_' .. crop_base
                if not core.registered_nodes[seed_name] and not core.registered_items[seed_name] then
                    seed_name = modname .. ':' .. crop_base
                end
            end

            ---search for fertility (again after checking soil)
            local seed_def = core.registered_nodes[seed_name]

            if seed_def and seed_def.fertility and below_def and below_def.groups then
                for _, v in ipairs(seed_def.fertility) do
                    if not isFertile then
                        isFertile = x_farming.x_bonemeal.groupContains(below_def.groups, v, 1)
                            or below.name == 'mcl_farming:soil_wet'
                            or below.name == 'x_farming:silt_loam_soil'
                    end
                end
            elseif below.name == 'mcl_farming:soil_wet'
                or below.name == 'x_farming:silt_loam_soil'
                or core.get_item_group(below.name, 'soil') == 3
            then
                isFertile = true
            end

            if current_step and max_step and isFertile then
                if current_step ~= max_step then
                    local available_steps = max_step - current_step
                    local new_step = max_step - available_steps + math.random(available_steps)
                    local new_plant = replace_node_name:gsub('_%d+', '_' .. new_step, 1)
                    take_item = true

                    local placenode_def = core.registered_nodes[new_plant]

                    local placenode = { name = new_plant }
                    if placenode_def and placenode_def.place_param2 then
                        placenode.param2 = placenode_def.place_param2
                    end
                    x_farming.x_bonemeal.particle_effect(pos)
                    core.swap_node(pos, placenode)
                else
                    local stem_def = core.registered_nodes[replace_node_name]
                    if stem_def and (stem_def.next_plant == 'x_farming:pumpkin_fruit' or stem_def.next_plant == 'x_farming:melon_fruit') then
                        local fruit_before = core.find_node_near(pos, 1, { stem_def.next_plant })
                        if not fruit_before then
                            x_farming.grow_block(pos)
                            local fruit_after = core.find_node_near(pos, 1, { stem_def.next_plant })
                            if fruit_after then
                                x_farming.x_bonemeal.particle_effect(fruit_after)
                                take_item = true
                            end
                        end
                    end
                end
            end
        end
        end
    end

    ---take item if not in creative
    if user and not x_farming.x_bonemeal.is_creative(player_name) and take_item then
        itemstack:take_item()
    end

    return {
        success = take_item,
        itemstack = itemstack
    }
end

---XBonemeal on_use
---@param self table x_farming.x_bonemeal
---@param itemstack ItemStack
---@param user ObjectRef | nil
---@param pointed_thing any
---@return { ['success']: boolean, ['itemstack']: ItemStack }
function x_farming.x_bonemeal.on_use(self, itemstack, user, pointed_thing)
    local result = {
        success = false,
        itemstack = itemstack
    }

    if not user or not user:is_player() then
        return result
    end

    local under = pointed_thing.under

    if not under then
        return result
    end
    if pointed_thing.type ~= 'node' then
        return result
    end

    local player_name = user:get_player_name()
    if core.is_protected(under, player_name) then
        core.record_protection_violation(under, player_name)
        return result
    end

    local node = core.get_node(under)

    if not node then
        return result
    end
    if node.name == 'ignore' then
        return result
    end

    local mod = node.name:split(':')[1]
    local above_node = pointed_thing.above and core.get_node(pointed_thing.above)
    local above_mod = above_node and above_node.name:split(':')[1]

    local is_farming = (mod == 'farming' or mod == 'x_farming' or mod == 'mcl_farming')
        and not string.find(node.name, '_sapling')
        and not string.find(node.name, '_seedling')

    local is_above_farming = above_mod
        and (above_mod == 'farming' or above_mod == 'x_farming' or above_mod == 'mcl_farming')
        and not string.find(above_node.name, '_sapling')
        and not string.find(above_node.name, '_seedling')

    if is_farming or is_above_farming then
        --
        -- Farming
        --
        local farming_result = self.grow_farming(itemstack, user, pointed_thing)
        if farming_result.success then
            return farming_result
        elseif not is_farming then
            return self.grow_grass_and_flowers(itemstack, user, pointed_thing)
        else
            return farming_result
        end
    elseif self.tree_defs[node.name] then
        --
        -- Default (Trees, Bushes, Papyrus)
        --
        local def = self.tree_defs[node.name]
        local chance = math.random(1, def.chance)

        if chance == 1 then
            local success = def.grow_tree(under)

            if not success then
                return result
            end

            self.particle_effect({ x = under.x, y = under.y + 1, z = under.z })
        end

        -- take item if not in creative
        if not self.is_creative(player_name) then
            itemstack:take_item()
        end

        return {
            success = true,
            itemstack = itemstack
        }
    else
        return self.grow_grass_and_flowers(itemstack, user, pointed_thing)
    end
end

--- API for registering tree growing from saplings using bonemeal
function x_farming.x_bonemeal.register_tree_defs(self, defs)
    if not defs or type(defs) ~= 'table' then
        core.log('warning', '[x_farming][x_bonemeal] Missing or incorrect definition: \n' .. dump(defs))
        return
    end

    for _, value in pairs(defs) do
        if value and value.name and not self.tree_defs[value.name] then
            self.tree_defs[value.name] = value
            if core.registered_nodes[value.name] then
                core.override_item(value.name, {
                    _on_bone_meal = x_farming.on_bone_meal_tree,
                    _mcl_bonemeal_action = x_farming.on_bone_meal_tree,
                })
            end
        end
    end
end

-- TheTermos (MIT)
-- vec components can be omitted e.g. vec={y=1}
function x_farming.pos_shift(pos, vec)
    return {
        x = pos.x + (vec.x or 0),
        y = pos.y + (vec.y or 0),
        z = pos.z + (vec.z or 0),
    }
end

-- TheTermos (MIT)
function x_farming.get_node_pos(pos)
    return {
        x = math.floor(pos.x + 0.5),
        y = math.floor(pos.y + 0.5),
        z = math.floor(pos.z + 0.5),
    }
end

-- TheTermos (MIT)
function x_farming.nodeatpos(pos)
    local node = core.get_node_or_nil(pos)
    if node then
        return core.registered_nodes[node.name]
    end
end

-- TheTermos (MIT)
function x_farming.get_node_height(pos)
    local npos = x_farming.get_node_pos(pos)
    local node = x_farming.nodeatpos(npos)
    if node == nil then
        return nil
    end

    if node.walkable then
        if node.drawtype == 'nodebox' then
            if node.node_box and node.node_box.type == 'fixed' then
                if type(node.node_box.fixed[1]) == 'number' then
                    return npos.y + node.node_box.fixed[5], 0, false
                elseif type(node.node_box.fixed[1]) == 'table' then
                    return npos.y + node.node_box.fixed[1][5], 0, false
                else
                    -- todo handle table of boxes
                    return npos.y + 0.5, 1, false
                end
            elseif node.node_box and node.node_box.type == 'leveled' then
                return core.get_node_level(pos) / 64 - 0.5 + x_farming.get_node_pos(pos).y, 0, false
            else
                -- the unforeseen
                return npos.y + 0.5, 1, false
            end
        else
            -- full node
            return npos.y + 0.5, 1, false
        end
    else
        local liquidflag = false
        if node.drawtype == 'liquid' then liquidflag = true end
        return npos.y - 0.5, -1, liquidflag
    end
end

-- TheTermos (MIT)
-- get_terrain_height
-- steps(optional) number of recursion steps; default=3
-- dir(optional) is 1=up, -1=down, 0=both; default=0
-- liquidflag(forbidden) never provide this parameter.
-- dir is 1=up, -1=down, 0=both
function x_farming.get_terrain_height(pos, steps, dir, liquidflag)
    steps = steps or 3
    dir = dir or 0

    local h, f, l = x_farming.get_node_height(pos)
    if h == nil then
        return nil
    end
    if l then
        liquidflag = true
    end

    if f == 0 then
        return h, liquidflag
    end

    if dir == 0 or dir == f then
        steps = steps - 1
        if steps <= 0 then
            return nil
        end

        return x_farming.get_terrain_height(x_farming.pos_shift(pos, { y = f }), steps, f, liquidflag)
    else
        return h, liquidflag
    end
end

-- TheTermos (MIT)
-- modified by SaKeL
function x_farming.get_spawn_pos_abr(dtime, intrvl, radius, chance, reduction)
    dtime = math.min(dtime, 1.0)
    local players = core.get_connected_players()
    if #players == 0 then
        return
    end
    intrvl = 1 / intrvl

    if math.random() < dtime * (intrvl * #players) then
        -- choose random player
        local player = players[math.random(#players)]
        local vel = player:get_velocity()
        local pos = player:get_pos()
        if not vel or not pos then
            return
        end
        local spd = vector.length(vel)
        chance = (1 - chance) * 1 / (spd * 0.75 + 1)

        local yaw
        if spd > 1 then
            -- spawn in the front arc
            yaw = core.dir_to_yaw(vel) + (math.random() - 0.5) * 0.7
        else
            -- random yaw
            yaw = math.random() * math.pi * 2 - math.pi
        end

        local dir = vector.multiply(core.yaw_to_dir(yaw), radius)
        local pos2 = vector.add(pos, dir)

        pos2.y = pos2.y - 5

        local height, liquidflag = x_farming.get_terrain_height(pos2, 32)
        if height then
            local bee_near = core.find_node_near(pos2, math.min(radius * 1.1, 24), { 'group:bee' })
            if bee_near then
                chance = chance + (1 - chance) * reduction
            end

            if chance < math.random() then
                pos2.y = height
                local objs = core.get_objects_inside_radius(pos2, 10)

                -- do not spawn if a player is right at the spawn location
                for _, obj in ipairs(objs) do
                    if obj:is_player() then
                        return
                    end
                end

                return pos2, liquidflag
            end
        end
    end
end

function x_farming.on_flood_candle(pos, oldnode, newnode)
    local drops = core.get_node_drops(oldnode)

    for _, item_name in ipairs(drops) do
        core.add_item(pos, ItemStack(item_name))
    end

    -- Play flame-extinguish sound if liquid is not an 'igniter'
    local nodedef = core.registered_items[newnode.name]

    if not (nodedef and nodedef.groups
        and nodedef.groups.igniter and nodedef.groups.igniter > 0)
        and core.get_item_group(oldnode.name, 'candle_on') > 0
    then
        core.sound_play(
            'x_farming_extinguish_candle',
            { pos = pos, max_hear_distance = 16, gain = 0.07 },
            true
        )
    end

    -- Remove the torch node
    return false
end

-- Feasts
function x_farming.register_feast(name, def)
    local g = {
        -- MTG
        choppy = 3,
        oddly_breakable_by_hand = 3,
        compost = 100,
        no_silktouch = 1,
        -- MCL
        handy = 1,
        shearsy = 1,
        deco_block = 1,
        non_mycelium_plant = 1,
        fire_encouragement = 60,
        fire_flammability = 100,
        dig_by_water = 1,
        destroy_by_lava_flow = 1,
        compostability = 100,
        food = 2,
        eatable = 1,
        -- ALL
        flammable = 2,
        attached_node = 1,
    }

    -- merge groups from `def`
    if def.groups then
        for group, value in pairs(def.groups) do
            g[group] = value
        end
    end

    local _def = {
        description = def.description,
        short_description = def.short_description or def.description,
        drawtype = 'mesh',
        mesh = def.mesh,
        use_texture_alpha = def.use_texture_alpha or 'clip',
        inventory_image = def.inventory_image or ('x_farming_' .. name .. '_item.png'),
        wield_image = def.wield_image or ('x_farming_' .. name .. '_item.png'),
        wield_scale = { x = 2, y = 2, z = 1 },
        paramtype = 'light',
        paramtype2 = '4dir',
        is_ground_content = false,
        walkable = false,
        selection_box = def.selection_box,
        groups = g,
        _mcl_blast_resistance = 0,
        _mcl_hardness = 0,
        sounds = def.sounds or x_farming.node_sound_wood_defaults(),
        sunlight_propagates = true,
    }

    for i = 1, def.steps do
        local d = table.copy(_def)

        d._next_step = i + 1
        d.tiles = {
            { name = 'x_farming_' .. name .. '_mesh.png', backface_culling = def.tiles_backface_culling or false },
            { name = 'x_farming_' .. name .. '_mesh_' .. i .. '.png', backface_culling = def.tiles_backface_culling or false },
        }

        if i ~= 1 then
            d.groups['not_in_creative_inventory'] = 1
        end

        -- last (no more food) step
        if i == def.steps then
            d.drop = def.last_drop or 'x_farming:bowl'
        else
            d.drop = {
                max_items = def.steps - i,
                items = {
                    {
                        rarity = 1,
                        items = {
                            'x_farming:bowl_' .. name
                        }
                    },
                    {
                        rarity = 1,
                        items = {
                            'x_farming:bowl_' .. name
                        }
                    },
                    {
                        rarity = 1,
                        items = {
                            'x_farming:bowl_' .. name
                        }
                    },
                    {
                        rarity = 1,
                        items = {
                            'x_farming:bowl_' .. name
                        }
                    },
                }
            }
        end

        d.on_rightclick = function(pos, node, clicker, itemstack, pointed_thing)
            if not clicker or not clicker:is_player() then
                return itemstack
            end

            local p_name = clicker:get_player_name()

            if core.is_protected(pos, p_name) then
                core.record_protection_violation(pos, p_name)
                return itemstack
            end

            local n = core.registered_nodes[node.name]
            local inv = clicker:get_inventory()
            local stack_name = itemstack:get_name()

            if not n then
                return itemstack
            end

            -- last (no more food) step
            if n._next_step > def.steps then
                core.chat_send_player(p_name, S('There is no more food left!'))
                return itemstack
            end

            if stack_name == 'x_farming:bowl' then
                core.swap_node(pos, { name = 'x_farming:' .. name .. '_' .. n._next_step, param2 = node.param2 })

                if not core.is_creative_enabled(p_name) then
                    itemstack:take_item()
                end

                core.sound_play('x_farming_wooden_bowl', {
                    pos = pos,
                    gain = 0.4,
                    max_hear_distance = 16
                })

                local stack_bowl = ItemStack({ name = 'x_farming:bowl_' .. name })

                if inv and inv:room_for_item('main', stack_bowl) then
                    inv:add_item('main', stack_bowl)
                else
                    -- drop on the ground
                    core.add_item(clicker:get_pos(), stack_bowl)
                end
            else
                core.chat_send_player(p_name, S('You need to hold empty bowl if you want to take portion of the food!'))
            end

            return itemstack
        end

        -- Node
        core.register_node('x_farming:' .. name .. '_' .. i, d)
    end

    -- Craftitem definition
    local craftitem_def = {
        description = def.short_description .. ' ' .. S('Bowl') .. '\n'
            .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 100%') .. '\n'
            .. core.colorize(x_farming.colors.brown, S('Hunger') .. ': 8') .. '\n'
            .. core.colorize(x_farming.colors.gray, S('A generous portion served in a bowl. Returns an empty bowl when consumed.')),
        short_description = def.short_description .. ' ' .. S('Bowl'),
        inventory_image = 'x_farming_bowl_' .. name .. '.png',
        wield_image = 'x_farming_bowl_' .. name .. '.png',
        groups = {
            -- MTG
            -- X Farming
            compost = 100,
            -- MCL
            food = 3,
            eatable = 10,
            compostability = 100,
        },
        -- MCL
        _mcl_saturation = 12.0,
        on_use = core.item_eat(8, 'x_farming:bowl'),
        on_secondary_use = core.item_eat(8, 'x_farming:bowl'),
    }

    -- Craftitem
    core.register_craftitem('x_farming:bowl_' .. name, craftitem_def)
end

-- Pies

function x_farming.register_pie(name, def)
    local g = {
        -- MTG
        choppy = 3,
        oddly_breakable_by_hand = 3,
        compost = 100,
        no_silktouch = 1,
        -- MCL
        handy = 1,
        shearsy = 1,
        deco_block = 1,
        non_mycelium_plant = 1,
        fire_encouragement = 60,
        fire_flammability = 100,
        dig_by_water = 1,
        destroy_by_lava_flow = 1,
        compostability = 100,
        -- ALL
        flammable = 2,
        attached_node = 1,
    }

    -- merge groups from `def`
    if def.groups then
        for group, value in pairs(def.groups) do
            g[group] = value
        end
    end

    local _def = {
        description = def.description,
        short_description = def.short_description or def.description,
        drawtype = 'mesh',
        mesh = def.mesh,
        use_texture_alpha = def.use_texture_alpha or 'clip',
        inventory_image = def.inventory_image or ('x_farming_' .. name .. '_item.png'),
        wield_image = def.wield_image or ('x_farming_' .. name .. '_item.png'),
        wield_scale = { x = 2, y = 2, z = 1 },
        paramtype = 'light',
        paramtype2 = '4dir',
        is_ground_content = false,
        walkable = false,
        selection_box = {
            type = 'fixed',
            fixed = { -7 / 16, -8 / 16, -7 / 16, 7 / 16, -3 / 16, 7 / 16 }
        },
        groups = g,
        _mcl_blast_resistance = 0,
        _mcl_hardness = 0,
        sounds = def.sounds or x_farming.node_sound_wood_defaults(),
        sunlight_propagates = true,
        item_eat = 6
    }

    for i = 1, def.steps do
        local d = table.copy(_def)

        d._next_step = i + 1
        d.tiles = {
            { name = 'x_farming_' .. name .. '_mesh_' .. i .. '.png', backface_culling = def.tiles_backface_culling or false },
        }

        if i ~= 1 then
            d.groups['not_in_creative_inventory'] = 1
        end

        d.drop = {
            max_items = def.steps - i + 1,
            items = {
                {
                    rarity = 1,
                    items = {
                        'x_farming:slice_' .. name
                    }
                },
                {
                    rarity = 1,
                    items = {
                        'x_farming:slice_' .. name
                    }
                },
                {
                    rarity = 1,
                    items = {
                        'x_farming:slice_' .. name
                    }
                },
                {
                    rarity = 1,
                    items = {
                        'x_farming:slice_' .. name
                    }
                },
            }
        }

        d.on_construct = function(pos)
            local meta = core.get_meta(pos)
            local remaining = def.steps - i + 1
            meta:set_string('infotext', _def.short_description .. ' (' .. S('@1/@2 slices left', tostring(remaining), tostring(def.steps)) .. ')')
        end

        d.on_rightclick = function(pos, node, clicker, itemstack, pointed_thing)
            if not clicker or not clicker:is_player() then
                return itemstack
            end

            local p_name = clicker:get_player_name()

            if core.is_protected(pos, p_name) then
                core.record_protection_violation(pos, p_name)
                return itemstack
            end

            local n = core.registered_nodes[node.name]

            if not n then
                return itemstack
            end

            if i < def.steps then
                core.swap_node(pos, { name = 'x_farming:' .. name .. '_' .. n._next_step, param2 = node.param2 })
                local meta = core.get_meta(pos)
                local remaining = def.steps - i
                meta:set_string('infotext', _def.short_description .. ' (' .. S('@1/@2 slices left', tostring(remaining), tostring(def.steps)) .. ')')
            else
                core.remove_node(pos)
                core.check_for_falling(pos)
            end

            local sound_name = 'x_farming_wooden_bowl'

            if core.get_modpath('hunger_ng') then
                hunger_ng.alter_hunger(p_name, _def.item_eat)
                sound_name = 'hunger_ng_eat'
            elseif core.get_modpath('hbhunger') then
                hbhunger.eat(_def.item_eat, nil, ItemStack({ name = 'x_farming:' .. name .. '_1' }), clicker, pointed_thing)
                sound_name = nil
            elseif core.get_modpath('stamina') and core.global_exists('stamina') then
                -- extra check for global variable since there are some mods called "stamina" without registering global "stamina" namespace
                -- @see https://forum.luanti.org/viewtopic.php?t=6791
                stamina.change_saturation(clicker, _def.item_eat)
                sound_name = 'stamina_eat'
            elseif core.get_modpath('mcl_hunger') then
                local h = mcl_hunger.get_hunger(clicker)
                mcl_hunger.set_hunger(clicker, math.min(h + _def.item_eat, 20))
                sound_name = 'mcl_hunger_bite'
            else
                clicker:set_hp(clicker:get_hp() + _def.item_eat, { type = 'eat', from = 'x_farming' })
            end

            if sound_name then
                core.sound_play(sound_name, { pos = pos, gain = 0.7, max_hear_distance = 5 }, true)
            end

            return itemstack
        end

        -- Node
        core.register_node('x_farming:' .. name .. '_' .. i, d)
    end

    local craftitem_def = {
        description = def.short_description .. ' ' .. S('Slice') .. '\n'
            .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 100%') .. '\n'
            .. core.colorize(x_farming.colors.brown, S('Hunger') .. ': ' .. _def.item_eat) .. '\n'
            .. core.colorize(x_farming.colors.gray, S('A delicious slice of freshly baked pie.')),
        short_description = def.short_description .. ' ' .. S('Slice'),
        inventory_image = 'x_farming_slice_' .. name .. '.png',
        wield_image = 'x_farming_slice_' .. name .. '.png',
        groups = {
            -- MTG
            -- X Farming
            compost = 100,
            -- MCL
            food = 3,
            eatable = 10,
            compostability = 100,
        },
        -- MCL
        _mcl_saturation = 10.0,
        on_use = core.item_eat(_def.item_eat),
        on_secondary_use = core.item_eat(_def.item_eat),
    }

    -- Craftitem
    core.register_craftitem('x_farming:slice_' .. name, craftitem_def)
end

--
-- MCL
--

function x_farming.mcl.create_soil(pos, inv)
    if pos == nil then
        return false
    end
    local node = core.get_node(pos)
    local name = node.name
    local above = core.get_node({ x = pos.x, y = pos.y + 1, z = pos.z })
    if core.get_item_group(name, 'cultivatable') == 2 then
        if above.name == 'air' then
            node.name = 'mcl_farming:soil'
            core.set_node(pos, node)
            core.sound_play('x_farming_dirt_hit', { pos = pos, gain = 0.5 }, true)
            return true
        end
    elseif core.get_item_group(name, 'cultivatable') == 1 then
        if above.name == 'air' then
            node.name = 'mcl_core:dirt'
            core.set_node(pos, node)
            core.sound_play('x_farming_dirt_hit', { pos = pos, gain = 0.6 }, true)
            return true
        end
    end
    return false
end

function x_farming.mcl.hoe_on_place_function(uses)
    return function(itemstack, user, pointed_thing)
        if not user or not user:is_player() or not pointed_thing or pointed_thing.type ~= 'node' then
            return itemstack
        end

        -- Call on_rightclick if the pointed node defines it
        local node = core.get_node(pointed_thing.under)
        local ndef = core.registered_nodes[node.name]

        -- Custom: add support for MTG definition farming
        if ndef and ndef.soil and ndef.soil.wet and ndef.soil.dry then
            return x_farming.hoe_on_use(itemstack, user, pointed_thing, uses)
        end

        if not user:get_player_control().sneak then
            if ndef and ndef.on_rightclick then
                return ndef.on_rightclick(pointed_thing.under, node, user, itemstack) or itemstack
            end
        end

        local p_name = user:get_player_name()

        if core.is_protected(pointed_thing.under, p_name) then
            core.record_protection_violation(pointed_thing.under, p_name)
            return itemstack
        end

        if x_farming.mcl.create_soil(pointed_thing.under, user:get_inventory()) then
            if not core.is_creative_enabled(p_name) then
                itemstack:add_wear_by_uses(uses)
            end
        end

        return itemstack
    end
end

core.register_on_mods_loaded(function()
    for sapling_name, _ in pairs(x_farming.x_bonemeal.tree_defs) do
        if core.registered_nodes[sapling_name] then
            core.override_item(sapling_name, {
                _on_bone_meal = x_farming.on_bone_meal_tree,
                _mcl_bonemeal_action = x_farming.on_bone_meal_tree,
            })
        end
    end
end)

