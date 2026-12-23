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

print("[x_farming] Begin Asuna-specific early changes...")

-- The presence of this field means we have Asuna-specific modifications.
x_farming.asuna = {
    dedup_pillows = true,
}

-- Use this to override the existing crops decorations.
function x_farming.asuna.disabled_decoration(callback)
    -- Do nothing.
end

print("[x_farming] End Asuna-specific early changes.")
