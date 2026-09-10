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

x_farming.effects_capabilities = {
    enabled = core.settings:get_bool('x_farming_enable_fish_effects', true),
    particles = core.settings:get_bool('x_farming_fish_effect_particles', true),
    playerphysics = core.get_modpath('playerphysics') ~= nil,
    player_monoids = core.get_modpath('player_monoids') ~= nil,
    pova = core.get_modpath('pova') ~= nil,
    mcl_potions = core.get_modpath('mcl_potions') ~= nil,
}

x_farming.effects_capabilities.physics = x_farming.effects_capabilities.enabled and (
    x_farming.effects_capabilities.playerphysics
    or x_farming.effects_capabilities.player_monoids
    or x_farming.effects_capabilities.pova
    or x_farming.effects_capabilities.mcl_potions
)

---Active player effects tracking table: [player_name] = { [effect_key] = { cancel = fn, handle = id } }
local active_player_effects = {}

---Format consistent, high-contrast, context-aware item tooltips
---@param title string Localized item title
---@param params table { hunger = int, heal = int|nil, effect = table|nil, hint = string|nil, flavor = string|nil }
---@return string
function x_farming.format_food_description(title, params)
    local lines = { title }

    -- Sustenance line
    local stats = {}
    if params.hunger then
        table.insert(stats, core.colorize(x_farming.colors.brown, S('Hunger') .. ': ' .. params.hunger))
    end
    if params.heal and params.heal ~= 0 then
        table.insert(stats, core.colorize(x_farming.colors.red, S('Heal') .. ': ' .. params.heal))
    end
    if #stats > 0 then
        table.insert(lines, table.concat(stats, ' | '))
    end

    -- Effect line (dynamically evaluated based on enabled capabilities)
    local eff = params.effect
    if eff and x_farming.effects_capabilities.enabled then
        local show_effect = true
        if eff.type == 'physics' and not x_farming.effects_capabilities.physics then
            if not eff.night_vision and not eff.regeneration and not eff.water_breathing then
                show_effect = false
            end
        end

        if show_effect then
            local col = eff.color or x_farming.colors.blue
            local eff_text = S('Effect') .. ': ' .. eff.label
            local desc_text = eff.desc
            if not x_farming.effects_capabilities.physics and eff.desc_no_physics then
                desc_text = eff.desc_no_physics
            end
            if desc_text and desc_text ~= '' then
                eff_text = eff_text .. ' (' .. desc_text .. ')'
            end
            table.insert(lines, core.colorize(col, eff_text))
        end
    end

    -- Hint or flavor line
    if params.hint and params.hint ~= '' then
        table.insert(lines, core.colorize(x_farming.colors.gray, params.hint))
    elseif params.flavor and params.flavor ~= '' then
        table.insert(lines, core.colorize(x_farming.colors.gray, params.flavor))
    end

    return table.concat(lines, '\n')
end

---Spawn subtle visual particles when an effect activates
---@param pos Vector
---@param color_hex string
local function spawn_effect_particles(pos, color_hex)
    if not x_farming.effects_capabilities.particles then
        return
    end

    local particle_tex = 'x_farming_default_particle.png^[colorize:' .. (color_hex or '#80C0FF') .. ':220'
    core.add_particlespawner({
        amount = 10,
        time = 0.5,
        -- Modern attributes (Luanti v5.6+)
        pos = {
            min = vector.new(pos.x - 0.3, pos.y + 0.5, pos.z - 0.3),
            max = vector.new(pos.x + 0.3, pos.y + 1.2, pos.z + 0.3),
        },
        vel = {
            min = vector.new(-0.2, 0.5, -0.2),
            max = vector.new(0.2, 1.0, 0.2),
        },
        acc = {
            min = vector.new(0, 0.2, 0),
            max = vector.new(0, 0.5, 0),
        },
        exptime = { min = 0.6, max = 1.2 },
        size = { min = 1.0, max = 1.8 },
        -- Legacy client fallback (< v5.6)
        minpos = { x = pos.x - 0.3, y = pos.y + 0.5, z = pos.z - 0.3 },
        maxpos = { x = pos.x + 0.3, y = pos.y + 1.2, z = pos.z + 0.3 },
        minvel = { x = -0.2, y = 0.5, z = -0.2 },
        maxvel = { x = 0.2, y = 1.0, z = 0.2 },
        minacc = { x = 0, y = 0.2, z = 0 },
        maxacc = { x = 0, y = 0.5, z = 0 },
        minexptime = 0.6,
        maxexptime = 1.2,
        minsize = 1.0,
        maxsize = 1.8,
        texture = particle_tex,
    })
end

---Safely apply physics modifications through available frameworks
---@param player ObjectRef
---@param attr string 'speed'|'jump'|'gravity'
---@param factor number
---@param effect_id string
---@return function Cancellation function
local function apply_physics_modifier(player, attr, factor, effect_id)
    local player_name = player:get_player_name()

    if x_farming.effects_capabilities.playerphysics and core.global_exists('playerphysics') then
        playerphysics.add_physics_factor(player, attr, effect_id, factor)
        return function()
            local p = core.get_player_by_name(player_name)
            if p and p:is_player() then
                playerphysics.remove_physics_factor(p, attr, effect_id)
            end
        end
    elseif x_farming.effects_capabilities.player_monoids and core.global_exists('player_monoids') then
        local monoid = player_monoids[attr]
        if monoid and monoid.add_change then
            monoid:add_change(player, factor, effect_id)
            return function()
                local p = core.get_player_by_name(player_name)
                if p and p:is_player() and player_monoids[attr] then
                    player_monoids[attr]:del_change(p, effect_id)
                end
            end
        end
    elseif x_farming.effects_capabilities.pova and core.global_exists('pova') then
        local override_table = {}
        override_table[attr] = factor - 1
        pova.add_override(player_name, effect_id, override_table)
        pova.do_override(player)
        return function()
            local p = core.get_player_by_name(player_name)
            if p and p:is_player() then
                pova.del_override(player_name, effect_id)
                pova.do_override(p)
            end
        end
    end

    return function() end
end

---Helper to safely apply effects through mcl_potions in Mineclonia / VoxeLibre
---@param effect_name string
---@param player ObjectRef
---@param level number
---@param duration number
---@return boolean
local function give_mcl_potion_effect(effect_name, player, level, duration)
    if not (x_farming.effects_capabilities.mcl_potions and core.global_exists('mcl_potions')) then
        return false
    end
    if mcl_potions.give_effect_by_level then
        return mcl_potions.give_effect_by_level(effect_name, player, level or 1, duration)
    elseif mcl_potions.give_effect then
        return mcl_potions.give_effect(effect_name, player, level or 1, duration)
    end
    return false
end

---Cancel and clean up an existing active effect before applying a new one
---@param player_name string
---@param effect_key string
local function cancel_active_effect(player_name, effect_key)
    local p_effects = active_player_effects[player_name]
    if not p_effects then
        return
    end
    local existing = p_effects[effect_key]
    if existing then
        p_effects[effect_key] = nil
        if existing.cancel then
            existing.cancel()
        end
    end
end

---Register an active effect on a player with a duration timer
---@param player_name string
---@param effect_key string
---@param duration number
---@param cancel_fn function
local function register_active_effect(player_name, effect_key, duration, cancel_fn)
    if not active_player_effects[player_name] then
        active_player_effects[player_name] = {}
    end

    local entry = { cancel = cancel_fn }
    active_player_effects[player_name][effect_key] = entry

    core.after(duration, function()
        local cur = active_player_effects[player_name] and active_player_effects[player_name][effect_key]
        if cur == entry then
            active_player_effects[player_name][effect_key] = nil
            entry.cancel()
        end
    end)
end

---Apply a fish effect to a player
---@param player ObjectRef
---@param effect table Effect definition table
function x_farming.apply_fish_effect(player, effect)
    if not x_farming.effects_capabilities.enabled or not effect then
        return
    end
    if not player or not player:is_player() then
        return
    end

    local player_name = player:get_player_name()
    local duration = effect.duration or 20
    local ppos = player:get_pos()

    -- 1. SPEED BUFF
    if effect.speed and x_farming.effects_capabilities.physics then
        cancel_active_effect(player_name, 'speed')
        if not give_mcl_potion_effect('swiftness', player, 1, duration) then
            local cancel = apply_physics_modifier(player, 'speed', effect.speed, 'x_farming:fish_speed')
            register_active_effect(player_name, 'speed', duration, cancel)
        end
        spawn_effect_particles(ppos, x_farming.colors.blue)
    end

    -- 2. JUMP BUFF
    if effect.jump and x_farming.effects_capabilities.physics then
        cancel_active_effect(player_name, 'jump')
        if not give_mcl_potion_effect('leaping', player, 1, duration) then
            local cancel = apply_physics_modifier(player, 'jump', effect.jump, 'x_farming:fish_jump')
            register_active_effect(player_name, 'jump', duration, cancel)
        end
        spawn_effect_particles(ppos, x_farming.colors.green)
    end

    -- 3. LOW GRAVITY / BUOYANCY
    if effect.gravity and x_farming.effects_capabilities.physics then
        cancel_active_effect(player_name, 'gravity')
        if not give_mcl_potion_effect('slow_falling', player, 1, duration) then
            local cancel = apply_physics_modifier(player, 'gravity', effect.gravity, 'x_farming:fish_gravity')
            register_active_effect(player_name, 'gravity', duration, cancel)
        end
        spawn_effect_particles(ppos, x_farming.colors.purple)
    end

    -- 4. WATER BREATHING
    if effect.water_breathing then
        cancel_active_effect(player_name, 'water_breathing')
        if not give_mcl_potion_effect('water_breathing', player, 1, duration) then
            local remaining_ticks = duration
            local running = true

            local function breath_step()
                if not running then
                    return
                end
                local p = core.get_player_by_name(player_name)
                if p and p:is_player() then
                    local max_breath = (p.get_properties and p:get_properties().breath_max) or 10
                    local cur_breath = p:get_breath()
                    if cur_breath and cur_breath < max_breath then
                        p:set_breath(max_breath)
                    end
                else
                    running = false
                    return
                end

                remaining_ticks = remaining_ticks - 1
                if remaining_ticks > 0 and running then
                    core.after(1, breath_step)
                end
            end

            core.after(1, breath_step)
            register_active_effect(player_name, 'water_breathing', duration, function()
                running = false
            end)
        end
        spawn_effect_particles(ppos, x_farming.colors.cyan)
    end

    -- 5. ABYSSAL / NIGHT VISION
    if effect.night_vision then
        cancel_active_effect(player_name, 'night_vision')
        if not give_mcl_potion_effect('night_vision', player, 1, duration) then
            player:override_day_night_ratio(1)
            register_active_effect(player_name, 'night_vision', duration, function()
                local p = core.get_player_by_name(player_name)
                if p and p:is_player() then
                    p:override_day_night_ratio(nil)
                end
            end)
        end
        spawn_effect_particles(ppos, x_farming.colors.gold)
    end

    -- 6. REGENERATION / HEALTH
    if effect.regeneration then
        cancel_active_effect(player_name, 'regeneration')
        if not give_mcl_potion_effect('regeneration', player, 1, duration) then
            local remaining_ticks = math.floor(duration / 3)
            local running = true

            local function regen_step()
                if not running then
                    return
                end
                local p = core.get_player_by_name(player_name)
                if p and p:is_player() then
                    local max_hp = (p.get_properties and p:get_properties().hp_max) or 20
                    local hp = p:get_hp()
                    if hp and hp > 0 and hp < max_hp then
                        p:set_hp(hp + 1)
                    end
                else
                    running = false
                    return
                end

                remaining_ticks = remaining_ticks - 1
                if remaining_ticks > 0 and running then
                    core.after(3, regen_step)
                end
            end

            core.after(3, regen_step)
            register_active_effect(player_name, 'regeneration', duration, function()
                running = false
            end)
        end
        spawn_effect_particles(ppos, x_farming.colors.red)
    end

    -- 7. HAZARD (POISON / NAUSEA)
    if effect.hazard then
        cancel_active_effect(player_name, 'hazard')
        local mcl_p = give_mcl_potion_effect('poison', player, 1, effect.hazard_duration or 10)
        local mcl_n = give_mcl_potion_effect('nausea', player, 1, effect.hazard_duration or 8)
        if not (mcl_p or mcl_n) then
            local cur_hp = player:get_hp()
            if cur_hp > 2 then
                player:set_hp(cur_hp - 2)
            end
        end
        spawn_effect_particles(ppos, '#448822')
    end
end

---Clear all active fish effects from a player (called on die / leave)
---@param player ObjectRef
function x_farming.clear_fish_effects(player)
    if not player or not player:is_player() then
        return
    end

    local player_name = player:get_player_name()
    local p_effects = active_player_effects[player_name]
    if not p_effects then
        return
    end

    for _, entry in pairs(p_effects) do
        if entry and entry.cancel then
            entry.cancel()
        end
    end

    active_player_effects[player_name] = nil
end

-- Clear active effects on player death
core.register_on_dieplayer(function(player)
    if player and player:is_player() then
        x_farming.clear_fish_effects(player)
    end
end)

-- Clear active effects on player disconnect
core.register_on_leaveplayer(function(player)
    if player and player:is_player() then
        x_farming.clear_fish_effects(player)
    end
end)
