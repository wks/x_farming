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
local rand = PcgRandom(tonumber(tostring(os.time()):reverse():sub(1, 9)))

local function update_hive_infotext(pos)
    local meta = core.get_meta(pos)
    local data = core.deserialize(meta:get_string('x_farming'))

    if data then
        local text = S('Occupancy') .. ': ' .. data.occupancy .. ' / 3\n'
            .. S('Saturation') .. ': ' .. data.saturation .. ' / 5'
        meta:set_string('infotext', text)
    end
end

local function bee_particles(pos)
    core.add_particlespawner({
        amount = 5,
        time = 0.1,
        collisiondetection = true,
        -- Modern attributes (Luanti v5.6+)
        pos = {
            min = vector.new(pos.x - 0.25, pos.y, pos.z - 0.25),
            max = vector.new(pos.x + 0.25, pos.y, pos.z + 0.25),
        },
        vel = {
            min = vector.new(-0.5, -2, -0.5),
            max = vector.new(0.5, -2, 0.5),
        },
        acc = {
            min = vector.new(-0.5, -2, -0.5),
            max = vector.new(0.5, -2, 0.5),
        },
        exptime = { min = 0.5, max = 1 },
        size = { min = 0.5, max = 0.5 },
        -- Legacy client fallback (< v5.6)
        minpos = { x = pos.x - 0.25, y = pos.y, z = pos.z - 0.25 },
        maxpos = { x = pos.x + 0.25, y = pos.y, z = pos.z + 0.25 },
        minvel = { x = -0.5, y = -2, z = -0.5 },
        maxvel = { x = 0.5, y = -2, z = 0.5 },
        minacc = { x = -0.5, y = -2, z = -0.5 },
        maxacc = { x = 0.5, y = -2, z = 0.5 },
        minexptime = 0.5,
        maxexptime = 1,
        minsize = 0.5,
        maxsize = 0.5,
        texture = 'x_farming_default_particle.png^[colorize:#FFD69C:255',
    })
end

local function is_flower_node(pos)
    local node = core.get_node(pos)
    if not node or node.name == 'air' or node.name == 'ignore' then
        return false
    end
    return core.get_item_group(node.name, 'flower') > 0
        or core.get_item_group(node.name, 'flora') > 0
end

local function stop_pollen_particles(pos)
    local meta = core.get_meta(pos)
    local spawner_id = meta:get_int('pollen_spawner_id')
    if spawner_id and spawner_id > 0 then
        core.delete_particlespawner(spawner_id)
        meta:set_int('pollen_spawner_id', 0)
    end
end

local function start_pollen_particles(pos)
    local flower_pos = vector.new(pos.x, pos.y - 1, pos.z)
    if not is_flower_node(flower_pos) then
        stop_pollen_particles(pos)
        return
    end

    stop_pollen_particles(pos)

    local pollen_def = {
        amount = 1,
        time = 0,
        collisiondetection = false,
        collision_removal = false,
        object_collision = false,
        -- Spawning zone: directly inside the flower blossom/petals below the bee
        pos = {
            min = vector.new(pos.x - 0.12, pos.y - 1.05, pos.z - 0.12),
            max = vector.new(pos.x + 0.12, pos.y - 0.75, pos.z + 0.12),
        },
        -- Very gentle, slow upward drift lifting pollen off flower petals
        vel = {
            min = vector.new(-0.015, 0.04, -0.015),
            max = vector.new(0.015, 0.10, 0.015),
        },
        -- Subtle drift flutter from bee wing turbulence
        jitter = {
            min = vector.new(-0.012, -0.006, -0.012),
            max = vector.new(0.012, 0.006, 0.012),
        },
        -- Point attractor: gently suctions pollen into the bee's mouth / underside (~3x slower)
        attract = {
            kind = 'point',
            origin = vector.new(pos.x, pos.y - 0.15, pos.z),
            strength = { min = 0.20, max = 0.35 },
            die_on_contact = true,
        },
        -- Subtle, delicate pollen dust grain size
        size = { min = 0.25, max = 0.40 },
        exptime = { min = 2.0, max = 3.0 },
        glow = 1,
        -- Legacy client fallback (< v5.6)
        minpos = { x = pos.x - 0.12, y = pos.y - 1.05, z = pos.z - 0.12 },
        maxpos = { x = pos.x + 0.12, y = pos.y - 0.75, z = pos.z + 0.12 },
        minvel = { x = -0.015, y = 0.04, z = -0.015 },
        maxvel = { x = 0.015, y = 0.10, z = 0.015 },
        minexptime = 2.0,
        maxexptime = 3.0,
        minsize = 0.25,
        maxsize = 0.40,
        texture = 'x_farming_default_particle.png^[colorize:#FFD13B:220',
    }

    if core.has_feature({ dynamic_add_media_table = true, particlespawner_tweenable = true }) then
        pollen_def.texture = {
            name = 'x_farming_default_particle.png^[colorize:#FFD13B:220',
            blend = 'alpha',
            scale_tween = {
                style = 'fwd',
                reps = 1,
                { x = 0.8, y = 0.8 },
                { x = 0.15, y = 0.15 },
            },
            alpha_tween = {
                style = 'fwd',
                reps = 1,
                0.70,
                0.15,
            },
        }
    end

    local spawner_id = core.add_particlespawner(pollen_def)

    if spawner_id and spawner_id ~= -1 then
        local meta = core.get_meta(pos)
        meta:set_int('pollen_spawner_id', spawner_id)
    end
end

local function update_bee_infotext(pos)
    local meta = core.get_meta(pos)
    local data = core.deserialize(meta:get_string('x_farming'))

    if data then
        meta:set_string('infotext', S('Hive position') .. ': ' .. (data.pos_hive or S('None')))
    end
end

-- how often node timers for plants will tick, +/- some random value
local function tick_hive(pos)
    core.get_node_timer(pos):start(math.random(35, 60))
end
-- how often a growth failure tick is retried (e.g. too dark)
local function tick_bee(pos)
    core.get_node_timer(pos):start(math.random(180, 300))
end

local function get_random_bee_param2()
    local rot = rand:next(0, 23)
    local color_idx = rand:next(0, 7)
    return (color_idx * 32) + rot
end

local function give_or_drop_item(clicker, item, drop_pos)
    local stack = ItemStack(item)
    local inv = clicker and clicker:is_player() and clicker:get_inventory()
    if inv and inv:room_for_item('main', stack) then
        return inv:add_item('main', stack)
    else
        return core.add_item(drop_pos, stack)
    end
end

local function is_valid_hive_position(pos, params)
    if not pos then
        return false
    end

    local _params = params or {}
    local omit_node_group_check = _params.omit_node_group_check or false

    local hive_node = core.get_node(pos)

    if not hive_node then
        return false
    end

    if not omit_node_group_check then
        if core.get_item_group(hive_node.name, 'bee_hive') == 0 then
            return false
        end
    end

    local meta_hive = core.get_meta(pos)
    local data_hive = core.deserialize(meta_hive:get_string('x_farming'))

    if not data_hive then
        return false
    end

    if not data_hive.occupancy then
        return false
    end

    if data_hive.occupancy >= 3 then
        return false
    end

    return true
end

local function get_valid_hive_position(pos_hive, pos_bee)
    local valid_pos = nil

    if pos_hive then
        valid_pos = vector.copy(pos_hive)
    end

    if is_valid_hive_position(valid_pos) then
        return valid_pos
    end

    valid_pos = nil

    -- Find neighboring bee hive position
    local hive_positions = core.find_nodes_in_area(
        vector.subtract(pos_bee, 5),
        vector.add(pos_bee, 5),
        { 'group:bee_hive' }
    )

    for _, p in ipairs(hive_positions) do
        if is_valid_hive_position(p, { omit_node_group_check = true }) then
            valid_pos = p
            break
        end
    end

    return valid_pos
end

-- Hive
core.register_node('x_farming:bee_hive', {
    description = S('Bee Hive') .. '\n' .. S('Houses up to 3 bees. Place near flowers (within 5 nodes) to collect pollen and produce honey.'),
    short_description = S('Bee Hive'),
    tiles = {
        'x_farming_bee_hive_top.png',
        'x_farming_bee_hive_bottom.png',
        'x_farming_bee_hive_side.png',
        'x_farming_bee_hive_side.png',
        'x_farming_bee_hive_side.png',
        'x_farming_bee_hive_front.png',
    },
    paramtype2 = 'facedir',
    groups = {
        -- MTG
        choppy = 2,
        oddly_breakable_by_hand = 1,
        bee_hive = 1,
        no_silktouch = 1,
        -- MCL
        handy = 1,
        axey = 1,
        building_block = 1,
        material_wood = 1,
        fire_encouragement = 5,
        fire_flammability = 5,
        -- ALL
        tree = 1,
        flammable = 2,
    },
    _mcl_blast_resistance = 2,
    _mcl_hardness = 2,
    sounds = x_farming.node_sound_wood_defaults(),
    on_timer = function(pos, elapsed)
        -- Hive data
        local meta_hive = core.get_meta(pos)
        local data_hive = core.deserialize(meta_hive:get_string('x_farming'))
        local node = core.get_node(pos)

        if not data_hive or data_hive.occupancy == 0 then
            return
        end

        local flower_positions = core.find_nodes_in_area_under_air(
            vector.subtract(pos, 5),
            vector.add(pos, 5),
            { 'group:flower', 'group:flora' }
        )

        if not flower_positions or #flower_positions == 0 then
            tick_hive(pos)
            return
        end

        local random_pos = flower_positions[rand:next(1, #flower_positions)]
        local pos_bee = vector.new(random_pos.x, random_pos.y + 1, random_pos.z)
        local tod = core.get_timeofday()
        local is_day = false

        if tod > 0.2 and tod < 0.805 then
            is_day = true
        end

        if data_hive and data_hive.occupancy > 0 and is_day and core.get_node(pos_bee).name == 'air' then
            local pos_hive_front = vector.subtract(vector.new(pos.x, pos.y + 0.5, pos.z), core.facedir_to_dir(node.param2))

            -- Send bee out
            data_hive.occupancy = data_hive.occupancy - 1

            core.set_node(pos_bee, { name = 'x_farming:bee', param2 = get_random_bee_param2() })

            core.sound_play('x_farming_bee', {
                pos = pos_bee,
            })

            bee_particles(pos_bee)
            bee_particles(pos_hive_front)

            -- Bee data
            local meta_bee = core.get_meta(pos_bee)
            local data_bee = {
                pos_hive = vector.new(pos):to_string()
            }

            meta_bee:set_string('x_farming', core.serialize(data_bee))
            meta_hive:set_string('x_farming', core.serialize(data_hive))

            update_hive_infotext(pos)
            update_bee_infotext(pos_bee)
        end

        if data_hive and data_hive.occupancy > 0 then
            tick_hive(pos)
        end
    end,
    on_construct = function(pos)
        local meta = core.get_meta(pos)
        local data = {
            occupancy = 0,
            saturation = 0
        }

        meta:set_string('x_farming', core.serialize(data))
        update_hive_infotext(pos)
    end,
    after_place_node = function(pos, placer, itemstack, pointed_thing)
        tick_hive(pos)
    end,
    on_rightclick = function(pos, node, clicker, itemstack, pointed_thing)
        if not clicker or not clicker:is_player() then
            return itemstack
        end

        local p_name = clicker:get_player_name()
        if core.is_protected(pos, p_name) then
            core.record_protection_violation(pos, p_name)
            return itemstack
        end

        local meta = core.get_meta(pos)
        local data = core.deserialize(meta:get_string('x_farming'))

        if not data then
            return itemstack
        end

        if data.occupancy == 3 then
            core.chat_send_player(p_name, S('This Bee Hive is full (3/3 bees).'))
            return itemstack
        end

        local item_name = itemstack:get_name()
        if core.get_item_group(item_name, 'bee') > 0 then
            data.occupancy = data.occupancy + 1
            meta:set_string('x_farming', core.serialize(data))
            update_hive_infotext(pos)

            if not core.is_creative_enabled(p_name) then
                itemstack:take_item()
            end

            if item_name == 'x_farming:jar_with_bee' then
                give_or_drop_item(clicker, 'x_farming:jar_empty', pos)
            end

            core.sound_play('x_farming_bee', {
                pos = pos,
            })
        elseif itemstack:is_empty() or core.get_item_group(item_name, 'vessel') > 0 then
            core.chat_send_player(p_name, S('Right-click with a Jar with Bee to add bees into the hive.'))
        end

        if data.occupancy > 0 and not core.get_node_timer(pos):is_started() then
            tick_hive(pos)
        end

        return itemstack
    end,
    after_dig_node = function(pos, oldnode, oldmetadata, digger)
        local data = oldmetadata and oldmetadata.fields and core.deserialize(oldmetadata.fields.x_farming)
        local positions = core.find_nodes_in_area_under_air(
            vector.subtract(pos, 5),
            vector.add(pos, 5),
            { 'group:flower', 'group:flora' }
        )

        if positions and #positions > 0 and data and data.occupancy and data.occupancy > 0 then
            for i = 1, data.occupancy do
                local p = positions[((i - 1) % #positions) + 1]

                if p then
                    local pos_bee = vector.new(p.x, p.y + 1, p.z)
                    if core.get_node(pos_bee).name == 'air' then
                        core.set_node(pos_bee, { name = 'x_farming:bee', param2 = get_random_bee_param2() })
                        bee_particles(pos_bee)

                        if i == 1 then
                            core.sound_play('x_farming_bee', {
                                pos = pos_bee,
                            })
                        end
                    end
                end
            end
        end
    end,
})

-- Hive saturated
core.register_node('x_farming:bee_hive_saturated', {
    description = S('Saturated Bee Hive') .. '\n' .. S('Full of honey! Harvest honey with a glass bottle or honeycombs with shears / honeycomb saw.'),
    short_description = S('Saturated Bee Hive'),
    tiles = {
        'x_farming_bee_hive_top.png',
        'x_farming_bee_hive_bottom.png',
        'x_farming_bee_hive_side.png^x_farming_bee_hive_saturated_overlay.png',
        'x_farming_bee_hive_side.png^x_farming_bee_hive_saturated_overlay.png',
        'x_farming_bee_hive_side.png^x_farming_bee_hive_saturated_overlay.png',
        'x_farming_bee_hive_front.png^x_farming_bee_hive_saturated_overlay.png',
    },
    paramtype2 = 'facedir',
    drop = 'x_farming:bee_hive',
    groups = {
        -- MTG
        choppy = 2,
        oddly_breakable_by_hand = 1,
        bee_hive = 1,
        no_silktouch = 1,
        not_in_creative_inventory = 1,
        -- MCL
        handy = 1,
        axey = 1,
        building_block = 1,
        material_wood = 1,
        fire_encouragement = 5,
        fire_flammability = 5,
        -- ALL
        tree = 1,
        flammable = 2,
    },
    _mcl_blast_resistance = 2,
    _mcl_hardness = 2,
    sounds = x_farming.node_sound_wood_defaults(),
    on_rightclick = function(pos, node, clicker, itemstack, pointed_thing)
        if not clicker or not clicker:is_player() then
            return itemstack
        end

        local p_name = clicker:get_player_name()
        if core.is_protected(pos, p_name) then
            core.record_protection_violation(pos, p_name)
            return itemstack
        end

        local stack_name = itemstack:get_name()
        local meta = core.get_meta(pos)
        local data = core.deserialize(meta:get_string('x_farming'))

        if not data then
            return itemstack
        end

        local is_glass_bottle = stack_name == 'vessels:glass_bottle'
            or stack_name == 'x_farming:glass_bottle'
            or stack_name == 'mcl_bottles:glass_bottle'
            or (core.get_item_group(stack_name, 'vessel') > 0 and stack_name:find('bottle') ~= nil)
        local is_shears = stack_name == 'x_farming:honeycomb_saw'
            or core.get_item_group(stack_name, 'shears') > 0
            or stack_name == 'mcl_tools:shears'
            or stack_name == 'default:shears'

        if is_glass_bottle then
            -- Fill bottle with honey and return it
            if not core.is_creative_enabled(p_name) then
                itemstack:take_item()
            end

            local pos_hive_front = vector.subtract(vector.new(pos.x, pos.y + 0.5, pos.z), core.facedir_to_dir(node.param2))

            give_or_drop_item(clicker, 'x_farming:bottle_honey', pos_hive_front)

            core.swap_node(pos, { name = 'x_farming:bee_hive', param2 = node.param2 })

            core.sound_play('x_farming_bee', {
                pos = pos,
            })

            bee_particles(pos_hive_front)

            data.saturation = 0
            meta:set_string('x_farming', core.serialize(data))
            update_hive_infotext(pos)

            tick_hive(pos)
        elseif is_shears then
            -- Add use to the tool and drop honeycomb
            if not core.is_creative_enabled(p_name) then
                if stack_name == 'x_farming:honeycomb_saw' then
                    itemstack:add_wear_by_uses(50)
                else
                    itemstack:add_wear_by_uses(256)
                end
            end

            local pos_hive_front = vector.subtract(vector.new(pos.x, pos.y + 0.5, pos.z), core.facedir_to_dir(node.param2))

            give_or_drop_item(clicker, 'x_farming:honeycomb', pos_hive_front)

            core.swap_node(pos, { name = 'x_farming:bee_hive', param2 = node.param2 })

            core.sound_play('x_farming_bee', {
                pos = pos,
            })

            bee_particles(pos_hive_front)

            data.saturation = 0
            meta:set_string('x_farming', core.serialize(data))
            update_hive_infotext(pos)

            tick_hive(pos)
        else
            core.chat_send_player(p_name, S('The beehive is saturated! Harvest honey with a glass bottle or honeycombs with shears / honeycomb saw.'))
        end

        return itemstack
    end,
    after_dig_node = function(pos, oldnode, oldmetadata, digger)
        local data = oldmetadata and oldmetadata.fields and core.deserialize(oldmetadata.fields.x_farming)
        local positions = core.find_nodes_in_area_under_air(
            vector.subtract(pos, 5),
            vector.add(pos, 5),
            { 'group:flower', 'group:flora' }
        )

        if positions and #positions > 0 and data and data.occupancy and data.occupancy > 0 then
            for i = 1, data.occupancy do
                local p = positions[((i - 1) % #positions) + 1]

                if p then
                    local pos_bee = vector.new(p.x, p.y + 1, p.z)
                    if core.get_node(pos_bee).name == 'air' then
                        core.set_node(pos_bee, { name = 'x_farming:bee', param2 = get_random_bee_param2() })
                        bee_particles(pos_bee)

                        if i == 1 then
                            core.sound_play('x_farming_bee', {
                                pos = pos_bee,
                            })
                        end
                    end
                end
            end
        end
    end,
})

-- Bee
core.register_node('x_farming:bee', {
    description = S('Bee'),
    short_description = S('Bee'),
    drawtype = 'mesh',
    mesh = 'x_farming_bee.obj',
    tiles = {
        {
            name = 'x_farming_bee_torso_mesh.png'
        },
        {
            name = 'x_farming_bee_features_mesh.png',
            color = 'white'
        },
        {
            name = 'x_farming_bee_wings_anim.png',
            animation = {
                type = 'vertical_frames',
                aspect_w = 14,
                aspect_h = 6,
                length = 0.3
            },
            backface_culling = false,
            color = 'white'
        },
    },
    use_texture_alpha = 'clip',
    paramtype = 'light',
    sunlight_propagates = true,
    paramtype2 = 'colordegrotate',
    palette = 'x_farming_bee_palette.png',
    walkable = false,
    selection_box = {
        type = 'fixed',
        fixed = { -4 / 16, -4 / 16, -4 / 16, 4 / 16, 4 / 16, 4 / 16 }
    },
    on_construct = function(pos)
        tick_bee(pos)
        start_pollen_particles(pos)
    end,
    on_destruct = function(pos)
        stop_pollen_particles(pos)
    end,
    groups = {
        -- MTG
        snappy = 2,
        cracky = 2,
        crumbly = 2,
        choppy = 2,
        fleshy = 10,
        oddly_breakable_by_hand = 1,
        disable_jump = 1,
        bee = 1,
        no_silktouch = 1,
        not_in_creative_inventory = 1,
        -- MCL
        handy = 1,
    },
    damage_per_second = 2,
    move_resistance = 7,
    _mcl_blast_resistance = 1,
    _mcl_hardness = 1,
    sounds = x_farming.node_sound_wood_defaults(),
    drop = {
        max_items = 1,
        items = {
            {
                --  1/20 chance
                items = { 'x_farming:honeycomb' },
                rarity = 10,
            }
        }
    },
    on_timer = function(pos, elapsed)
        -- Bee data
        local meta_bee = core.get_meta(pos)
        local data_bee = core.deserialize(meta_bee:get_string('x_farming')) or {}
        local pos_hive = get_valid_hive_position(data_bee.pos_hive and vector.from_string(data_bee.pos_hive) or nil, pos)

        if not pos_hive then
            -- Bee data not found, remove bee
            stop_pollen_particles(pos)
            core.remove_node(pos)

            core.sound_play('x_farming_bee', {
                pos = pos,
            })

            bee_particles(pos)

            return
        end

        local meta_hive = core.get_meta(pos_hive)
        local data_hive = core.deserialize(meta_hive:get_string('x_farming')) or { occupancy = 0, saturation = 0 }
        local node_hive = core.get_node(pos_hive)

        -- Bee go home
        data_hive.occupancy = data_hive.occupancy + 1

        local pos_below = vector.new(pos.x, pos.y - 1, pos.z)
        if is_flower_node(pos_below) and data_hive.saturation < 5 then
            data_hive.saturation = data_hive.saturation + 1
        end

        if data_hive.saturation >= 5 then
            core.swap_node(pos_hive, { name = 'x_farming:bee_hive_saturated', param2 = node_hive.param2 })
        end

        meta_hive:set_string('x_farming', core.serialize(data_hive))
        stop_pollen_particles(pos)
        core.remove_node(pos)
        update_hive_infotext(pos_hive)

        core.sound_play('x_farming_bee', {
            pos = pos,
        })

        local pos_hive_front = vector.subtract(vector.new(pos_hive.x, pos_hive.y + 0.5, pos_hive.z), core.facedir_to_dir(node_hive.param2))

        bee_particles(pos)
        bee_particles(pos_hive_front)

        if data_hive.saturation < 5 and not core.get_node_timer(pos_hive):is_started() then
            tick_hive(pos_hive)
        end
    end,
    on_punch = function(pos, node, puncher, pointed_thing)
        if not puncher or not puncher:is_player() then
            return
        end

        -- Hurt player when punching bee
        local armor_groups = puncher:get_armor_groups()
        local damage = 2

        if armor_groups.fleshy and armor_groups.fleshy > 0 then
            damage = math.round((2 * 100) / armor_groups.fleshy)
        end

        puncher:punch(puncher, 1, {
            full_punch_interval = 1,
            damage_groups = { fleshy = damage },
        }, nil)

        core.sound_play('x_farming_bee', {
            pos = pos,
        })

        bee_particles(pos)
    end,
    on_rightclick = function(pos, node, clicker, itemstack, pointed_thing)
        if not clicker or not clicker:is_player() then
            return itemstack
        end

        local p_name = clicker:get_player_name()
        if core.is_protected(pos, p_name) then
            core.record_protection_violation(pos, p_name)
            return itemstack
        end

        local stack_name = itemstack:get_name()

        if stack_name == 'x_farming:jar_empty' then
            if not core.is_creative_enabled(p_name) then
                itemstack:take_item()
            end
            stop_pollen_particles(pos)
            core.remove_node(pos)
            give_or_drop_item(clicker, 'x_farming:jar_with_bee', vector.new(pos.x, pos.y + 0.3, pos.z))

            core.sound_play('x_farming_bee', {
                pos = pos,
            })

            bee_particles(pos)
        end

        return itemstack
    end
})

core.register_lbm({
    label = 'x_farming:bee_pollen_particles',
    name = 'x_farming:bee_pollen_particles',
    nodenames = { 'x_farming:bee' },
    run_at_every_load = true,
    action = function(pos)
        start_pollen_particles(pos)
    end,
})

-- Spawn bees on flowers
local bee_spawn_timer = 0
core.register_globalstep(function(dtime)
    bee_spawn_timer = bee_spawn_timer + dtime
    if bee_spawn_timer < 1.0 then
        return
    end
    local step_dtime = bee_spawn_timer
    bee_spawn_timer = 0

    local abr = tonumber(core.settings:get('active_block_range')) or 4
    local spawn_reduction = 0.5
    local spawn_rate = 0.5
    local spawnpos, liquidflag = x_farming.get_spawn_pos_abr(step_dtime, 3, abr * 16, spawn_rate, spawn_reduction)
    local tod = core.get_timeofday()
    local is_day = false

    if tod > 0.2 and tod < 0.805 then
        is_day = true
    end

    if spawnpos and not liquidflag and is_day then
        local bee_near = core.find_node_near(spawnpos, 16, { 'group:bee' })

        if bee_near then
            return
        end

        local flower_positions = core.find_nodes_in_area_under_air(
            vector.subtract(spawnpos, 5),
            vector.add(spawnpos, 5),
            { 'group:flower', 'group:flora' }
        )

        if flower_positions and #flower_positions >= 1 then
            local rand_pos = flower_positions[rand:next(1, #flower_positions)]
            local bee_pos = vector.new(rand_pos.x, rand_pos.y + 1, rand_pos.z)

            if core.get_node(bee_pos).name == 'air' then
                core.set_node(bee_pos, { name = 'x_farming:bee', param2 = get_random_bee_param2() })

                core.log('action', '[x_farming] Added Bee at ' .. core.pos_to_string(bee_pos))
            end
        end
    end
end)
