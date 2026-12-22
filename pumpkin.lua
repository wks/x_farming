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

-- PUMPKIN
x_farming.register_plant('x_farming:pumpkin', {
    description = S('Pumpkin Seed') .. '\n' .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 30%'),
    short_description = S('Pumpkin Seed'),
    inventory_image = 'x_farming_pumpkin_seed.png',
    steps = 8,
    minlight = 13,
    maxlight = 14,
    fertility = { 'grassland', 'desert' },
    groups = { flammable = 4 },
    place_param2 = 3,
})

local function is_shears(item)
    if not item then return false end
    local name = (type(item) == 'string' and item) or (item.get_name and item:get_name()) or ''
    return core.get_item_group(name, 'shears') > 0
        or name == 'default:shears'
        or name == 'mcl_tools:shears'
        or name == 'mobs:shears'
        or string.find(name, 'shears') ~= nil
        or name == 'x_farming:honeycomb_saw'
end

x_farming.is_shears = is_shears

local function is_torch(item)
    if not item then return false end
    local name = item:get_name()
    return core.get_item_group(name, 'torch') > 0
        or name == 'default:torch'
        or name == 'mcl_torches:torch'
        or string.find(name, 'torch') ~= nil
end

local function carve_pumpkin(pos, node, clicker, itemstack, pointed_thing)
    if not clicker or not clicker:is_player() then
        return itemstack
    end

    local player_name = clicker:get_player_name()

    if not is_shears(itemstack) then
        if itemstack:is_empty() then
            core.chat_send_player(player_name, S('Right-click with Shears to carve this pumpkin.'))
        end
        return itemstack
    end

    if core.is_protected(pos, player_name) then
        core.record_protection_violation(pos, player_name)
        return itemstack
    end

    local creative = core.is_creative_enabled(player_name)

    -- Determine orientation facing the clicker / carving face
    local dir
    if pointed_thing and pointed_thing.above and pointed_thing.under and pointed_thing.above.y == pointed_thing.under.y then
        dir = vector.subtract(pointed_thing.under, pointed_thing.above)
    else
        local ppos = clicker:get_pos()
        dir = vector.direction({ x = ppos.x, y = ppos.y, z = ppos.z }, pos)
    end
    local param2 = core.dir_to_facedir(dir)

    -- Check if player is sneaking and has a torch in inventory to carve directly into Jack-o'-Lantern
    local target_node = 'x_farming:pumpkin_carved'
    local controls = clicker:get_player_control()
    local inv = clicker:get_inventory()
    if controls and controls.sneak and inv then
        local torch_stack = nil
        for _, item_name in ipairs({ 'default:torch', 'mcl_torches:torch' }) do
            if inv:contains_item('main', item_name) then
                torch_stack = item_name
                break
            end
        end
        if not torch_stack then
            local main_list = inv:get_list('main') or {}
            for _, stack in ipairs(main_list) do
                if not stack:is_empty() and core.get_item_group(stack:get_name(), 'torch') > 0 then
                    torch_stack = stack:get_name()
                    break
                end
            end
        end

        if torch_stack then
            target_node = 'x_farming:pumpkin_lantern'
            if not creative then
                inv:remove_item('main', torch_stack .. ' 1')
            end
        end
    end

    -- If this was a growing pumpkin fruit on a stem, notify parent stem so it can regrow
    local meta = core.get_meta(pos)
    local parent = meta:get_string('parent')
    if parent and parent ~= '' then
        local parent_pos = core.string_to_pos(parent)
        if parent_pos then
            local parent_node = core.get_node(parent_pos)
            if parent_node and parent_node.name == 'x_farming:pumpkin_8' then
                x_farming.tick_block(parent_pos)
            end
        end
    end

    -- Transform node
    core.swap_node(pos, { name = target_node, param2 = param2 })
    local meta_new = core.get_meta(pos)
    if target_node == 'x_farming:pumpkin_lantern' then
        meta_new:set_string('infotext', S('Jack-o\'-Lantern'))
    else
        meta_new:set_string('infotext', S('Carved Pumpkin') .. '\n' .. S('Right-click with a Torch to light into a Jack-o\'-Lantern.'))
    end

    -- Sound
    core.sound_play('x_farming_wood_hit', { pos = pos, gain = 0.8 }, true)

    -- Modern cartoon-ish particle burst of pumpkin flesh, rind shavings and seeds
    local out_dir = (pointed_thing and pointed_thing.above and pointed_thing.under)
        and vector.subtract(pointed_thing.above, pointed_thing.under)
        or vector.direction(pos, clicker:get_pos())
    if out_dir.y ~= 0 then
        out_dir.y = 0
    end
    if vector.length(out_dir) > 0 then
        out_dir = vector.normalize(out_dir)
    else
        out_dir = { x = 0, y = 0, z = 1 }
    end

    local min_vel = vector.new(out_dir.x * 1.5 - 0.8, 1.4, out_dir.z * 1.5 - 0.8)
    local max_vel = vector.new(out_dir.x * 2.8 + 0.8, 3.2, out_dir.z * 2.8 + 0.8)

    core.add_particlespawner({
        amount = 24,
        time = 0.2,
        collisiondetection = true,
        collision_removal = false,
        object_collision = false,
        glow = 2,
        -- Modern attributes (Luanti v5.6+)
        bounce = { min = 0.35, max = 0.65 },
        drag = {
            min = vector.new(0.2, 0.05, 0.2),
            max = vector.new(0.5, 0.15, 0.5),
        },
        jitter = {
            min = vector.new(-0.25, -0.1, -0.25),
            max = vector.new(0.25, 0.1, 0.25),
        },
        pos = {
            min = vector.new(pos.x - 0.35, pos.y - 0.2, pos.z - 0.35),
            max = vector.new(pos.x + 0.35, pos.y + 0.35, pos.z + 0.35),
        },
        vel = {
            min = min_vel,
            max = max_vel,
        },
        acc = {
            min = vector.new(0, -9.81, 0),
            max = vector.new(0, -9.81, 0),
        },
        exptime = { min = 0.6, max = 1.2 },
        size = { min = 1.5, max = 3.2 },
        texpool = {
            {
                name = 'x_farming_pumpkin_fruit_top.png^[colorize:#ff9400:190',
                blend = 'alpha',
                scale_tween = { { x = 1.3, y = 1.3 }, { x = 0.4, y = 0.4 } },
                alpha_tween = { 1.0, 0.2 },
            },
            {
                name = 'x_farming_pumpkin_fruit_side.png^[colorize:#e67e22:140',
                blend = 'alpha',
                scale_tween = { { x = 1.2, y = 1.2 }, { x = 0.3, y = 0.3 } },
                alpha_tween = { 1.0, 0.2 },
            },
            {
                name = 'x_farming_pumpkin_seed.png',
                blend = 'alpha',
                scale_tween = { { x = 1.1, y = 1.1 }, { x = 0.5, y = 0.5 } },
                alpha_tween = { 1.0, 0.4 },
            },
        },
        -- Legacy client fallback (< v5.6)
        minpos = { x = pos.x - 0.35, y = pos.y - 0.2, z = pos.z - 0.35 },
        maxpos = { x = pos.x + 0.35, y = pos.y + 0.35, z = pos.z + 0.35 },
        minvel = min_vel,
        maxvel = max_vel,
        minacc = { x = 0, y = -9.81, z = 0 },
        maxacc = { x = 0, y = -9.81, z = 0 },
        minexptime = 0.6,
        maxexptime = 1.2,
        minsize = 1.5,
        maxsize = 3.2,
        texture = 'x_farming_pumpkin_fruit_top.png^[colorize:#ff9400:190',
    })

    -- Drops: x_farming:seed_pumpkin 4 and x_farming:pumpkin_mash 2
    local drop_pos = (pointed_thing and pointed_thing.above) or { x = pos.x, y = pos.y + 0.5, z = pos.z }
    core.add_item(drop_pos, 'x_farming:seed_pumpkin 4')
    core.add_item(drop_pos, 'x_farming:pumpkin_mash 2')

    -- Apply wear to shears
    if not creative then
        itemstack:add_wear_by_uses(238)

        if itemstack:get_count() == 0 then
            local wdef = core.registered_items[itemstack:get_name()]
            local break_sound = (wdef and wdef.sound and wdef.sound.breaks) or 'x_farming_tool_breaks'
            core.sound_play(break_sound, { pos = pos, gain = 0.5 }, true)
        end
    end

    return itemstack
end

-- PUMPKIN FRUIT - HARVEST
local pumpkin_fruit_def = {
    description = S('Pumpkin Fruit') .. '\n'
        .. core.colorize(x_farming.colors.gray, S('Use Shears to carve into a Carved Pumpkin, yielding Pumpkin Mash and Seeds.')),
    short_description = S('Pumpkin Fruit'),
    tiles = {
        'x_farming_pumpkin_fruit_top.png',
        'x_farming_pumpkin_fruit_bottom.png',
        'x_farming_pumpkin_fruit_side.png',
    },
    paramtype2 = 'facedir',
    sounds = x_farming.node_sound_wood_defaults(),
    is_ground_content = false,
    groups = {
        -- MTG
        snappy = 3,
        flammable = 4,
        fall_damage_add_percent = -30,
        not_in_creative_inventory = 1,
        -- MCL
        handy = 1,
        axey = 1,
        plant = 1,
        dig_by_piston = 1,
    },
    _mcl_blast_resistance = 1,
    _mcl_hardness = 1,
    drop = {
        max_items = 4, -- Maximum number of items to drop.
        items = { -- Choose max_items randomly from this list.
            {
                items = { 'x_farming:pumpkin' }, -- Items to drop.
                rarity = 1, -- Probability of dropping is 1 / rarity.
            },
            {
                items = { 'x_farming:pumpkin' }, -- Items to drop.
                rarity = 2, -- Probability of dropping is 1 / rarity.
            }
        },
    },
    on_construct = function(pos)
        local meta_c = core.get_meta(pos)
        meta_c:set_string('infotext', S('Pumpkin') .. '\n' .. S('Right-click with Shears to carve.'))
    end,
    on_rightclick = carve_pumpkin,
    after_dig_node = function(pos, oldnode, oldmetadata, digger)
        local parent = oldmetadata and oldmetadata.fields and oldmetadata.fields.parent
        local parent_pos_from_child = (parent and parent ~= '') and core.string_to_pos(parent) or nil
        local parent_node = nil

        -- make sure we have position
        if parent_pos_from_child then
            parent_node = core.get_node(parent_pos_from_child)
        end

        -- tick parent if parent stem still exists
        if parent_node and parent_node.name == 'x_farming:pumpkin_8' then
            x_farming.tick_block(parent_pos_from_child)
        end
    end
}

core.register_node('x_farming:pumpkin_fruit', pumpkin_fruit_def)

-- PUMPKIN BLOCK - HARVEST from crops
core.register_node('x_farming:pumpkin_block', {
    description = S('Pumpkin Block') .. '\n' .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 65%') .. '\n'
        .. core.colorize(x_farming.colors.gray, S('Use Shears to carve into a Carved Pumpkin, yielding Pumpkin Mash and Seeds.')),
    short_description = S('Pumpkin Block'),
    tiles = {
        'x_farming_pumpkin_fruit_top.png',
        'x_farming_pumpkin_fruit_bottom.png',
        'x_farming_pumpkin_fruit_side.png',
    },
    paramtype2 = 'facedir',
    sounds = x_farming.node_sound_wood_defaults(),
    is_ground_content = false,
    groups = {
        -- MTG
        snappy = 3,
        flammable = 4,
        fall_damage_add_percent = -30,
        compost = 65,
        -- MCL
        handy = 1,
        axey = 1,
        plant = 1,
        dig_by_piston = 1,
        building_block = 1,
        enderman_takable = 1,
        compostability = 65,
        pumpkin = 1,
    },
    _mcl_blast_resistance = 1,
    _mcl_hardness = 1,
    on_construct = function(pos)
        local meta_b = core.get_meta(pos)
        meta_b:set_string('infotext', S('Pumpkin') .. '\n' .. S('Right-click with Shears to carve.'))
    end,
    on_rightclick = carve_pumpkin,
})

-- CARVED PUMPKIN
core.register_node('x_farming:pumpkin_carved', {
    description = S('Carved Pumpkin') .. '\n' .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 65%') .. '\n'
        .. core.colorize(x_farming.colors.gray, S('Spooky carved gourd. Right-click with a Torch to light into a Jack-o\'-Lantern.')),
    short_description = S('Carved Pumpkin'),
    tiles = {
        'x_farming_pumpkin_fruit_top.png',
        'x_farming_pumpkin_fruit_bottom.png',
        'x_farming_pumpkin_fruit_side.png',
        'x_farming_pumpkin_fruit_side.png',
        'x_farming_pumpkin_fruit_side.png',
        'x_farming_pumpkin_fruit_side_off.png'
    },
    paramtype2 = 'facedir',
    sounds = x_farming.node_sound_wood_defaults(),
    is_ground_content = false,
    drop = 'x_farming:pumpkin_carved',
    on_construct = function(pos)
        local meta_cv = core.get_meta(pos)
        meta_cv:set_string('infotext', S('Carved Pumpkin') .. '\n' .. S('Right-click with a Torch to light into a Jack-o\'-Lantern.'))
    end,
    groups = {
        -- MTG
        snappy = 3,
        flammable = 4,
        fall_damage_add_percent = -30,
        compost = 65,
        -- MCL
        handy = 1,
        axey = 1,
        plant = 1,
        dig_by_piston = 1,
        building_block = 1,
        enderman_takable = 1,
        compostability = 65,
        pumpkin = 1,
    },
    _mcl_blast_resistance = 1,
    _mcl_hardness = 1,
    on_rightclick = function(pos, node, clicker, itemstack, pointed_thing)
        if not clicker or not clicker:is_player() then
            return itemstack
        end

        local player_name = clicker:get_player_name()

        if is_torch(itemstack) then
            if core.is_protected(pos, player_name) then
                core.record_protection_violation(pos, player_name)
                return itemstack
            end

            local creative = core.is_creative_enabled(player_name)
            core.swap_node(pos, { name = 'x_farming:pumpkin_lantern', param2 = node.param2 })
            local meta_l = core.get_meta(pos)
            meta_l:set_string('infotext', S('Jack-o\'-Lantern'))
            core.sound_play('x_farming_wood_place', { pos = pos, gain = 0.8 }, true)
            if not creative then
                itemstack:take_item()
            end
            return itemstack
        elseif itemstack:is_empty() then
            core.chat_send_player(player_name, S('Right-click with a Torch to light this Carved Pumpkin into a Jack-o\'-Lantern.'))
        end

        return itemstack
    end,
})

-- PUMPKIN LANTERN -- from recipe or lighted carved pumpkin
core.register_node('x_farming:pumpkin_lantern', {
    description = S('Jack-o\'-Lantern') .. '\n' ..
        core.colorize(x_farming.colors.gray, S('Decorative glowing pumpkin lantern.')),
    short_description = S('Jack-o\'-Lantern'),
    tiles = {
        'x_farming_pumpkin_fruit_top.png',
        'x_farming_pumpkin_fruit_bottom.png',
        'x_farming_pumpkin_fruit_side.png',
        'x_farming_pumpkin_fruit_side.png',
        'x_farming_pumpkin_fruit_side.png',
        'x_farming_pumpkin_fruit_side_on.png'
    },
    paramtype = 'light',
    paramtype2 = 'facedir',
    sounds = x_farming.node_sound_wood_defaults(),
    is_ground_content = false,
    light_source = 12,
    drop = 'x_farming:pumpkin_lantern',
    on_construct = function(pos)
        local meta_lt = core.get_meta(pos)
        meta_lt:set_string('infotext', S('Jack-o\'-Lantern'))
    end,
    groups = {
        -- MTG
        snappy = 3,
        flammable = 4,
        fall_damage_add_percent = -30,
        -- MCL
        handy = 1,
        axey = 1,
        dig_by_piston = 1,
        building_block = 1,
        pumpkin = 1,
    },
    _mcl_blast_resistance = 1,
    _mcl_hardness = 1,
})

-- PUMPKIN MASH
local pumpkin_mash_def = {
    description = S('Pumpkin Mash') .. '\n' .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 65%') .. '\n'
        .. core.colorize(x_farming.colors.brown, S('Hunger') .. ': 2') .. '\n'
        .. core.colorize(x_farming.colors.gray, S('Carved from pumpkins with shears, cooked into Pumpkin Soup or baked into pies.')),
    short_description = S('Pumpkin Mash'),
    inventory_image = 'x_farming_pumpkin_mash.png',
    groups = {
        food = 2,
        eatable = 2,
        craftitem = 1,
        food_pumpkin_mash = 1,
        compostability = 65,
        compost = 65,
        flammable = 2,
    },
    _mcl_saturation = 1.2,
    on_use = core.item_eat(2),
    on_secondary_use = core.item_eat(2),
}

core.register_craftitem('x_farming:pumpkin_mash', pumpkin_mash_def)

-- PUMPKIN SOUP
local pumpkin_soup_def = {
    description = S('Pumpkin Soup') .. '\n' .. core.colorize(x_farming.colors.green, S('Compost chance') .. ': 85%') .. '\n'
        .. core.colorize(x_farming.colors.brown, S('Hunger') .. ': 6') .. '\n'
        .. core.colorize(x_farming.colors.gray, S('Warm hearty soup served in a bowl.')),
    short_description = S('Pumpkin Soup'),
    inventory_image = 'x_farming_pumpkin_soup.png',
    groups = {
        food = 2,
        eatable = 6,
        craftitem = 1,
        compostability = 85,
        compost = 85,
        flammable = 2,
    },
    _mcl_saturation = 7.0,
    on_use = core.item_eat(6, 'x_farming:bowl'),
    on_secondary_use = core.item_eat(6, 'x_farming:bowl'),
}

core.register_craftitem('x_farming:pumpkin_soup', pumpkin_soup_def)
core.register_alias('x_farming:soup_pumpkin', 'x_farming:pumpkin_soup')

-- drop blocks instead of items
core.register_alias_force('x_farming:pumpkin', 'x_farming:pumpkin_block')

-- take over the growth from farming mod from here
core.override_item('x_farming:pumpkin_8', {
    next_plant = 'x_farming:pumpkin_fruit',
    on_timer = x_farming.grow_block
})

-- replacement LBM for pre-nodetimer plants
core.register_lbm({
    name = 'x_farming:start_nodetimer_pumpkin',
    nodenames = { 'x_farming:pumpkin_8' },
    action = function(pos, node)
        x_farming.tick_block_short(pos)
    end,
})

---crate
x_farming.register_crate('crate_pumpkin_block_3', {
    description = S('Pumpkin Crate'),
    short_description = S('Pumpkin Crate'),
    tiles = { 'x_farming_crate_pumpkin_block_3.png' },
    _custom = {
        crate_item = 'x_farming:pumpkin_block'
    }
})

x_farming.register_crop_deduplication({
    x_name = 'x_farming:pumpkin_block',
    x_seed = 'x_farming:seed_pumpkin',
    mtg_name = 'farming:pumpkin',
    mtg_seed = 'farming:seed_pumpkin',
    mcl_name = 'mcl_farming:pumpkin',
    mcl_seed = 'mcl_farming:pumpkin_seeds',
    steps = 8,
})

x_farming.register_item_deduplication('crops', {
    x_name = 'x_farming:pumpkin_carved',
    mtg_name = 'farming:pumpkin_face',
    mcl_name = 'mcl_farming:pumpkin_face',
})

x_farming.register_item_deduplication('crops', {
    x_name = 'x_farming:pumpkin_lantern',
    mtg_name = 'farming:jack_o_lantern',
    mcl_name = 'mcl_farming:pumpkin_face_light',
})

x_farming.register_item_deduplication('food', {
    x_name = 'x_farming:pumpkin_pie',
    mcl_name = 'mcl_farming:pumpkin_pie',
})

x_farming.register_item_deduplication('food', {
    x_name = 'x_farming:pumpkin_soup',
    mtg_name = 'farming:pumpkin_soup',
    mcl_name = 'mcl_farming:pumpkin_soup',
})

x_farming.asuna.disabled_decoration(function()
    -- Ensure common shears items belong to group:shears for crafting compatibility
    local common_shears = {
        'default:shears',
        'mcl_tools:shears',
        'mobs:shears',
        'vines:shears',
        'animalia:shears',
        'everness:vine_shears',
        'x_farming:honeycomb_saw',
    }
    for _, sname in ipairs(common_shears) do
        local sdef = core.registered_items[sname]
        if sdef then
            local g = sdef.groups or {}
            if not g.shears or g.shears == 0 then
                local new_g = table.copy(g)
                new_g.shears = 1
                core.override_item(sname, { groups = new_g })
            end
        end
    end

    local deco_place_on = {}
    local deco_biomes = {}

    -- MTG
    if core.get_modpath('default') then
        table.insert(deco_place_on, 'default:sand')
        table.insert(deco_biomes, 'sandstone_desert')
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
            name = 'x_farming:pumpkin',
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
                'x_farming:pumpkin_5',
                'x_farming:pumpkin_6',
                'x_farming:pumpkin_7',
                'x_farming:pumpkin_8',
            },
            param2 = 3,
        })
    end
end)
