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

local bee_timer_nodes = { 'x_farming:bee' }
if core.get_modpath('everness') then
    table.insert(bee_timer_nodes, 'everness:lotus_flower_purple')
    table.insert(bee_timer_nodes, 'everness:lotus_flower_pink')
end

core.register_lbm({
    -- Descriptive label for profiling purposes (optional).
    -- Definitions with identical labels will be listed as one.
    label = 'x_farming_bee_timers',

    -- Identifier of the LBM, should follow the modname:<whatever> convention
    name = 'x_farming:bee_timers',

    -- List of node names to trigger the LBM on.
    -- Names of non-registered nodes and groups (as group:groupname)
    -- will work as well.
    nodenames = bee_timer_nodes,

    -- Function triggered for each qualifying node.
    -- `dtime_s` is the in-game time (in seconds) elapsed since the block
    -- was last active
    action = function(pos, node, dtime_s)
        local timer = core.get_node_timer(pos)

        if not timer:is_started() then
            timer:start(math.random(20, 60))
        end
    end
})
