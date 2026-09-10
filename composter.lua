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

local function particle_effect(pos)
    core.add_particlespawner({
        amount = 8,
        time = 2,
        pos = {
            min = { x = pos.x - 0.4, y = pos.y + 0.4, z = pos.z - 0.4 },
            max = { x = pos.x + 0.4, y = pos.y + 0.6, z = pos.z + 0.4 },
        },
        vel = {
            min = { x = -0.1, y = 0, z = -0.1 },
            max = { x = 0.1, y = 0.1, z = 0.1 },
        },
        acc = {
            min = { x = -0.1, y = 0, z = -0.1 },
            max = { x = 0.1, y = 0.1, z = 0.1 },
        },
        exptime = { min = 1, max = 2 },
        size = { min = 1, max = 2 },
        -- Legacy client fallback (< v5.6)
        minpos = { x = pos.x - 0.4, y = pos.y + 0.4, z = pos.z - 0.4 },
        maxpos = { x = pos.x + 0.4, y = pos.y + 0.6, z = pos.z + 0.4 },
        minvel = { x = -0.1, y = 0, z = -0.1 },
        maxvel = { x = 0.1, y = 0.1, z = 0.1 },
        minacc = { x = -0.1, y = 0, z = -0.1 },
        maxacc = { x = 0.1, y = 0.1, z = 0.1 },
        minexptime = 1,
        maxexptime = 2,
        minsize = 1,
        maxsize = 2,
        texture = 'x_farming_x_bonemeal_particles.png',
        animation = {
            type = 'vertical_frames',
            aspect_w = 8,
            aspect_h = 8,
            length = 3,
        },
    })
end

local function update_composter_infotext(pos, status, stage)
    local meta = core.get_meta(pos)
    if stage == 5 then
        meta:set_string('infotext', S('Composter (Ready!)\nRight-click to harvest Bonemeal.'))
    elseif stage == 4 then
        meta:set_string('infotext', S('Composter (Decomposing...)\nWill produce Bonemeal shortly.'))
    elseif status and status > 0 then
        meta:set_string('infotext', S('Composter (Filling: @1%)\nKeep adding organic materials.', tostring(status)))
    else
        meta:set_string('infotext', S('Composter (Empty)\nRight-click with organic materials (plants, seeds, food) to fill.'))
    end
end

for i = 1, 5, 1 do
    local def = {}

    def.name = 'x_farming:composter_' .. i
    def.description = S('Composter') .. ' ' .. i
    def.short_description = S('Composter') .. ' ' .. i
    def.drawtype = 'mesh'
    def.mesh = 'x_farming_crate.obj'
    def.tiles = { 'x_farming_composter_' .. i .. '.png' }
    def.use_texture_alpha = 'clip'
    def.sounds = x_farming.node_sound_wood_defaults()
    def.paramtype = 'light'
    def.paramtype2 = 'facedir'
    def.place_param2 = 0
    def.is_ground_content = false
    def.groups = {
        -- MTG
        choppy = 2,
        oddly_breakable_by_hand = 2,
        flammable = 2,
        not_in_creative_inventory = 1,
        -- MCL
        handy = 1,
        material_wood = 1,
        deco_block = 1,
        dirtifier = 1,
        fire_encouragement = 3,
        fire_flammability = 4,
    }
    def.stack_max = 1
    def.mod_origin = 'x_farming'
    def.drop = 'x_farming:composter_1'
    def.on_rightclick = function(pos, node, clicker, itemstack, pointed_thing)
        if not clicker or not clicker:is_player() then
            return itemstack
        end

        local p_name = clicker:get_player_name()

        if core.is_protected(pos, p_name) then
            core.record_protection_violation(pos, p_name)
            return itemstack
        end

        local wield_stack_name = itemstack:get_name()

        -- percentage, higher = better, max 100%
        local chance = 0

        if core.get_item_group(wield_stack_name, 'compost') > 0 then
            -- defined in groups, e.g. `{ compost = 10 }`
            chance = core.get_item_group(wield_stack_name, 'compost')
        elseif core.get_item_group(wield_stack_name, 'food_bread') == 1
            or core.get_item_group(wield_stack_name, 'wool') == 1
            or wield_stack_name == 'farming:straw'
        then
            chance = 85
        elseif core.get_item_group(wield_stack_name, 'flora') == 1
            or core.get_item_group(wield_stack_name, 'food_apple') == 1
            or core.get_item_group(wield_stack_name, 'fern') == 1
            or core.get_item_group(wield_stack_name, 'food_wheat') == 1
            or core.get_item_group(wield_stack_name, 'food_flour') == 1
            or core.get_item_group(wield_stack_name, 'mushroom') == 1
            or core.get_item_group(wield_stack_name, 'flower') == 1
        then
            chance = 65
        elseif core.get_item_group(wield_stack_name, 'marram_grass') == 1
            or core.get_item_group(wield_stack_name, 'junglegrass') == 1
            or wield_stack_name == 'default:cactus'
            or wield_stack_name == 'default:coral_green'
            or wield_stack_name == 'default:coral_pink'
            or wield_stack_name == 'default:coral_cyan'
        then
            chance = 50
        elseif core.get_item_group(wield_stack_name, 'leaves') == 1
            or core.get_item_group(wield_stack_name, 'seed') == 1
            or core.get_item_group(wield_stack_name, 'grass') == 1
            or core.get_item_group(wield_stack_name, 'snappy') == 3
            or core.get_item_group(wield_stack_name, 'sapling') == 1
            or core.get_item_group(wield_stack_name, 'food_blueberries') == 1
            or core.get_item_group(wield_stack_name, 'food_berry') == 1
            or wield_stack_name == 'default:sand_with_kelp'
            or wield_stack_name == 'default:large_cactus_seedling'
        then
            chance = 30
        end

        if chance == 0 then
            if wield_stack_name == '' or core.get_item_group(wield_stack_name, 'tool') > 0 then
                core.chat_send_player(p_name, S('Right-click with organic materials (plants, crops, seeds, food) to fill the composter.'))
            end
            return itemstack
        end

        -- fill the composter
        if math.random() < chance / 100 then
            local meta = core.get_meta(pos)
            local prev_status = meta:get_int('composter_status')
            local status = prev_status + 10

            if status > 100 then
                status = 100
            end

            meta:set_int('composter_status', status)
            update_composter_infotext(pos, status, i)

            local node_def = core.registered_nodes[node.name]

            if math.fmod(status, 50) == 0 and node_def._next_state then
                local placenode = { name = node_def._next_state, param2 = node.param2 }

                core.swap_node(pos, placenode)
                particle_effect(pos)

                if i == 3 then
                    -- placed nr 4
                    update_composter_infotext(pos, 100, 4)
                    core.get_node_timer(pos):start(math.random(1, 2))
                end
            elseif i == 1 then
                -- convert to visual 1st level
                core.swap_node(pos, { name = 'x_farming:composter_2', param2 = node.param2 })
                particle_effect(pos)
            end
        end

        core.sound_play('x_farming_dirt_hit', { gain = 0.3, pos = pos, max_hear_distance = 10 }, true)

        if not core.is_creative_enabled(p_name) then
            itemstack:take_item()
        end

        return itemstack
    end

    if i == 1 then
        def.on_construct = function(pos)
            update_composter_infotext(pos, 0, 1)
        end
        -- empty composter is craftable, so can be in creative inventory
        def.groups = {
            -- MTG
            choppy = 2,
            oddly_breakable_by_hand = 2,
            -- MCL
            handy = 1,
            material_wood = 1,
            deco_block = 1,
            dirtifier = 1,
            fire_encouragement = 3,
            fire_flammability = 4,
            -- ALL
            flammable = 2,
        }
        def.description = S('Composter') .. '\n' .. core.colorize(x_farming.colors.gray, S('Right-click with organic materials (plants, crops, seeds, food) to produce Bonemeal.'))
        def.short_description = S('Composter')
    elseif i < 5 then
        def.description = S('Composter (Filling)') .. '\n' .. core.colorize(x_farming.colors.gray, S('Composting organic matter. Keep adding organic materials.'))
        def.short_description = S('Composter (Filling)')
    else
        def.description = S('Composter (Ready)') .. '\n' .. core.colorize(x_farming.colors.gray, S('Compost is ready! Right-click to harvest Bonemeal.'))
        def.short_description = S('Composter (Ready)')
    end

    if i < 4 then
        -- all except the last
        def._next_state = 'x_farming:composter_' .. i + 1
    end

    if i == 4 then
        def.on_rightclick = function(pos, node, clicker, itemstack, pointed_thing)
            if clicker and clicker:is_player() then
                core.chat_send_player(clicker:get_player_name(), S('Composter is processing... It will be ready shortly.'))
            end
            return itemstack
        end

        -- last step
        def.on_timer = function(pos, elapsed)
            local current_node = core.get_node(pos)
            core.swap_node(pos, { name = 'x_farming:composter_5', param2 = current_node.param2 })
            update_composter_infotext(pos, 100, 5)
        end
    end

    if i == 5 then
        def.on_rightclick = function(pos, node, clicker, itemstack, pointed_thing)
            if not clicker or not clicker:is_player() then
                return itemstack
            end

            local p_name = clicker:get_player_name()

            if core.is_protected(pos, p_name) then
                core.record_protection_violation(pos, p_name)
                return itemstack
            end

            local meta = core.get_meta(pos)
            local above = vector.new(pos.x, pos.y + 0.5, pos.z)
            local drop_pos = core.find_node_near(above, 0.5, { 'air' }) or above

            core.sound_play('x_farming_dirt_hit', { gain = 0.3, pos = pos, max_hear_distance = 10 }, true)
            -- give or drop bonemeal
            local bonemeal_stack = ItemStack({ name = 'x_farming:bonemeal', count = math.random(1, 2) })
            local inv = clicker:get_inventory()
            if inv and inv:room_for_item('main', bonemeal_stack) then
                inv:add_item('main', bonemeal_stack)
            else
                core.add_item(drop_pos, bonemeal_stack)
            end
            -- swap to beginning
            core.swap_node(pos, { name = 'x_farming:composter_1', param2 = node.param2 })
            -- reset status
            meta:set_int('composter_status', 0)
            update_composter_infotext(pos, 0, 1)

            return itemstack
        end
    end

    -- MCL
    def._mcl_hardness = 0.6
    def._mcl_blast_resistance = 0.6

    core.register_node(def.name, def)
end
