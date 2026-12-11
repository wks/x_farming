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

-- Asuna bundles the bonemeal mod.  Prefer `bonemeal:bonemeal` if available.
if core.get_modpath("bonemeal") then
    -- Alias
    core.register_alias_force("x_farming:bonemeal", "bonemeal:bonemeal")
end

--- Cactus: We use the cactus and seedling from default,
--- but we let dragon fruits grow on the default large cactus, too.

function x_farming.asuna.is_cactus(name)
    return name == "x_farming:cactus" or name == "default:cactus"
end

if core.get_modpath("default") then
    -- Alias cactus and seedling
    core.register_alias_force("x_farming:cactus", "default:cactus")
    core.register_alias_force("x_farming:large_cactus_with_fruit_seedling", "default:large_cactus_seedling")

    -- Add cactus fruits to grown large cactus
    -- Note that the `bonemeal` mod calls `default.grow_large_cactus` directly, bypassing the `on_timer`.
    -- We override `default.grow_large_cactus`.
    local odglc = default.grow_large_cactus
    function default.grow_large_cactus(pos)
        -- Randomly choose one from the two schematics.
        local retval
        if math.random(2) == 1 then
            -- The default large cactus.
            retval = odglc(pos)

            -- Randomly yield dragon fruits on cactus.
            local fruit_locations = core.find_nodes_in_area_under_air(pos:offset(-2, 1, -2),
                pos:offset(2, 8, 2), "default:cactus")
            for _, cpos in ipairs(fruit_locations) do
                if math.random(1, 10) < 7 then
                    -- param2 = 20 leaves a "x_farming:cactus_fruit_mark" which will grow into another cactus fruit over time.
                    core.set_node(cpos:offset(0, 1, 0), { name = "x_farming:cactus_fruit", param2 = 20 })
                end
            end
        else
            -- The wider cactus from X Farming.  It already contains dragon fruits.
            retval = x_farming.grow_large_cactus(pos)
        end

        return retval
    end
end
