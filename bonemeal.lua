--[[
    X Farming Bonemeal. Extends Luanti farming mod with new plants, crops and ice fishing.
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

--- Register craftitem definition - added to core.registered_items[name]
core.register_craftitem('x_farming:bonemeal', {
    description = S('Bonemeal') .. '\n' .. S('Fertilizer for plants, crops, and saplings. Right-click to accelerate growth.'),
    short_description = S('Bonemeal'),
    inventory_image = 'x_farming_x_bonemeal_bonemeal.png',
    on_place = function(itemstack, placer, pointed_thing)
        local result = x_farming.x_bonemeal:on_use(itemstack, placer, pointed_thing)
        return result.itemstack
    end,
    on_secondary_use = function(itemstack, user, pointed_thing)
        local result = x_farming.x_bonemeal:on_use(itemstack, user, pointed_thing)
        return result.itemstack
    end,
})

--
-- Crafting
--

core.register_craft({
    output = 'x_farming:bonemeal 4',
    recipe = {
        { 'bones:bones' }
    }
})

if core.get_modpath('default') then
    core.register_craft({
        output = 'x_farming:bonemeal 4',
        recipe = {
            { 'default:coral_skeleton' }
        }
    })
end

core.register_on_mods_loaded(function()
    if core.get_modpath('everness') then
        core.register_craft({
            output = 'x_farming:bonemeal 4',
            recipe = {
                { 'everness:coral_skeleton' }
            }
        })
    end
end)
