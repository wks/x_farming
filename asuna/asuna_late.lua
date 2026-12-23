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

print("[x_farming] Begin Asuna-specific late changes...")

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

    -- Let mapgen put dragon fruit on cactus.
    core.register_decoration({
        deco_type = "simple",
        decoration = "x_farming:cactus_fruit",
        param2 = 20, -- Leave a "x_farming:cactus_fruit_mark" when dug.
        place_on = "default:cactus",
        sidelen = 80,
        y_min = 4,
        y_max = 31000,
        fill_ratio = 0.05,
    })
end

--- Cocoa: We use the jungle tree and related items from default,
--- but we cocoa beans grow on the default jungle trees, too.
if core.get_modpath("default") then
    -- Alias
    core.register_alias_force("x_farming:jungle_tree", "default:jungletree")
    core.register_alias_force("x_farming:jungle_wood", "default:junglewood")
    core.register_alias_force("x_farming:jungle_leaves", "default:jungleleaves")
    core.register_alias_force("x_farming:jungle_with_cocoa_sapling", "default:junglesapling")
    core.register_alias_force("stairs:stair_jungle_wood", "stairs:stair_junglewood")
    core.register_alias_force("stairs:stair_inner_jungle_wood", "stairs:stair_inner_junglewood")
    core.register_alias_force("stairs:stair_outer_jungle_wood", "stairs:stair_outer_junglewood")
    core.register_alias_force("stairs:slab_jungle_wood", "stairs:slab_junglewood")

    -- Use mapgen to add cocoa beans on jungle trees.
    local c_jungletree = core.get_content_id("default:jungletree")
    local c_cocoa2 = core.get_content_id("x_farming:cocoa_2")
    local c_cocoa3 = core.get_content_id("x_farming:cocoa_3")

    abdecor.register_advanced_decoration("x_farming_cocoa", {
        target = {
            place_on = "default:jungletree",
            fill_ratio = 0.0075,
            biomes = asuna.features.crops.cocoa,
            y_min = 6,
            y_max = 31000,
        },
        fn = function(mapgen)
            -- Get provided values
            local pos = mapgen.pos
            local va = mapgen.voxelarea
            local vdata = mapgen.data
            local vparam2 = mapgen.param2

            -- Get stride values and adjust position
            local ystride = va.ystride
            local zstride = va.zstride
            pos = va:index(pos.x, pos.y + 2, pos.z)

            -- Get adjacent tree trunk direction
            local cardinal = {
                zstride,
                1,
                -zstride,
                -1,
            }
            for i = 1, 4 do
                local treepos = pos + cardinal[i]
                if vdata[treepos] == c_jungletree then
                    for j = 2, 6 do
                        pos = pos + ystride
                        treepos = treepos + ystride
                        if j % 2 == 0 and vdata[treepos] == c_jungletree and vdata[pos] == core.CONTENT_AIR then
                            vdata[pos] = (pos + 2 * j) % 7 == 0 and c_cocoa2 or c_cocoa3
                            vparam2[pos] = i - 1
                        end
                    end
                end
            end
        end,
        flags = {
            param2 = true,
        },
    })

    -- Sapling growth.
    local odgnjt = default.grow_new_jungle_tree
    function default.grow_new_jungle_tree(pos, bad)
        -- Randomly choose between default and x_farming's schematics.
        if math.random(2) == 1 then
            x_farming.grow_jungle_tree(pos)
            -- It already contains cocoa beans.
        else
            odgnjt(pos, bad)
            -- TODO: Attach cocoa beans.
        end
    end
end

-- Cotton and string aliases
if core.get_modpath("default") then
    core.register_alias_force("x_farming:cotton", "farming:cotton")
    core.register_alias_force("x_farming:seed_cotton", "farming:seed_cotton")
    core.register_alias_force("x_farming:string", "farming:string")
end

-- Crafting
do
    -- Extra rope recipies
    core.register_craft({
        output = 'x_farming:rope',
        recipe = {
            { '', 'group:vine', '' },
            { '', 'group:vine', '' },
            { '', 'group:vine', '' }
        }
    })

    -- X Farming doesn't have ethereal dependency.
    -- We register these recipies when mods are loaded.
    core.register_on_mods_loaded(function()
        if core.get_modpath("ethereal") then
            core.register_craft({
                output = 'x_farming:rope',
                recipe = {
                    { '', 'ethereal:vine', '' },
                    { '', 'ethereal:vine', '' },
                    { '', 'ethereal:vine', '' }
                }
            })
        end
    end)

    -- Alias the ropes.
    -- TODO: Move it to asuna_alias.
    if core.get_modpath("farming") and farming.mod == "redo" then
        core.register_alias_force("farming:hemp_rope", "x_farming:rope")
    end

    -- Rejected recipies
    if false then
        -- In older versions, pumpkin_fruit was uncarved, and pumpkin_block was carved.
        -- This recipe was used to carve pumpkin without shears.
        -- But now pumpkin_block is uncarved, and there is pumpkin_carved.
        -- pumpkin_fruit drops pumpkin_block when dug.
        -- So this recipe is useless now.
        core.register_craft({
            type = 'shapeless',
            output = 'x_farming:pumpkin_block',
            recipe = { 'x_farming:pumpkin_fruit' }
        })

        -- Farming Redo already has a recipes of
        -- 6 * hemp_fibre + 3 * cotton  -> 6 * rope
        -- Since we made farming:hemp_rope an alias of x_farming:rope,
        -- this recipe is not very useful now.
        if core.get_modpath("farming") and farming.mod == "redo" then
            core.register_craft({
                output = 'x_farming:rope',
                recipe = {
                    { '', 'farming:hemp_fibre', '' },
                    { '', 'farming:hemp_fibre', '' },
                    { '', 'farming:hemp_fibre', '' }
                }
            })
        end
    end
end

-- Pine: We use the pine tree in default, but let it grow pine nuts.
if core.get_modpath("default") then
    -- Alias blocks and saplings.
    core.register_alias_force("x_farming:pine_nut_tree", "default:pine_tree")
    core.register_alias_force("x_farming:pine_nut_leaves", "default:pine_needles")
    core.register_alias_force("x_farming:pine_nut_sapling", "default:pine_sapling")
    core.register_alias_force("x_farming:pine_nut_wood", "default:pine_wood")
    core.register_alias_force("stairs:stair_pine_nut_wood", "stairs:stair_pine_wood")
    core.register_alias_force("stairs:stair_inner_pine_nut_wood", "stairs:stair_inner_pine_wood")
    core.register_alias_force("stairs:stair_outer_pine_nut_wood", "stairs:stair_outer_pine_wood")
    core.register_alias_force("stairs:slab_pine_nut_wood", "slab:stair_pine_wood")

    -- TODO: Override sapling growth to add pine nuts, too.

    -- Let mapgen put pine nuts on pine trees.
    local c_pine_nut = core.get_content_id("x_farming:pine_nut")

    local c_pine_tree = {}
    for _, tree in ipairs({
        "default:pine_tree",
        "naturalbiomes:alppine1_trunk",
        "naturalbiomes:alppine2_trunk",
    }) do
        c_pine_tree[core.get_content_id(tree)] = true
    end

    local c_pine_needles = {}
    for _, needles in ipairs({
        "default:pine_needles",
        "naturalbiomes:alppine1_leaves",
        "naturalbiomes:alppine2_leaves",
    }) do
        c_pine_needles[core.get_content_id(needles)] = true
    end

    abdecor.register_advanced_decoration("x_farming_pine_nut", {
        target = {
            place_on = {
                "default:dirt_with_coniferous_litter",
                "default:dirt_with_snow",
                "naturalbiomes:alpine_litter",
            },
            spawn_by = {
                "default:pine_tree",
                "naturalbiomes:alppine1_trunk",
                "naturalbiomes:alppine2_trunk",
            },
            num_spawn_by = 1,
            fill_ratio = 0.0275,
            biomes = asuna.features.crops.pine_nut,
            y_min = 5,
            y_max = 31000,
            sidelen = 80,
        },
        fn = function(mapgen)
            -- Get provided values
            local pos = mapgen.pos
            local va = mapgen.voxelarea
            local vdata = mapgen.data

            -- Get stride values and adjust position
            local ystride = va.ystride
            local zstride = va.zstride
            pos = va:index(pos.x, pos.y + 1, pos.z)

            -- Align pos with center of tree if possible
            local tpos
            for x = -1, 1, 1 do
                for z = -zstride, zstride, zstride do
                    tpos = pos + x + z
                    if c_pine_tree[vdata[tpos]] then
                        pos = tpos
                        break
                    end
                end
            end

            -- Scan nodes for pine nut placement
            local pnpos
            local place = {}
            for x = -2, 2, 1 do
                for z = -2 * zstride, 2 * zstride, zstride do
                    for y = 0, 11 * ystride, ystride do
                        pnpos = pos + x + z + y
                        if vdata[pnpos] == core.CONTENT_AIR and c_pine_needles[vdata[pnpos + ystride]] then
                            table.insert(place, pnpos)
                            y = y + ystride
                        end
                    end
                end
            end

            -- Ensure that placement locations exist
            local p = #place
            if p == 0 then
                return
            end

            -- Place pine nuts at random placement locations
            local pcgr = PcgRandom(mapgen.seed)
            for i = 1, pcgr:next(1, math.ceil(p / 7)) do
                vdata[place[pcgr:next(1, p)]] = c_pine_nut
            end
        end,
    })
end

-- mapgen for crops
do
    core.register_decoration(asuna.features.crops.barley.inject_decoration({
        deco_type = "simple",
        sidelen = 8,
        noise_params = {
            offset = -0.4125,
            scale = 0.3575,
            spread = { x = 14, y = 14, z = 14 },
            seed = 1100,
            octaves = 2,
            persist = 0.62,
            lacunarity = 0.675,
        },
        y_max = 31000,
        y_min = 5,
        decoration = {
            "x_farming:barley_5",
            "x_farming:barley_6",
            "x_farming:barley_7",
            "x_farming:barley_8",
        },
    }))

    core.register_decoration(asuna.features.crops.beetroot.inject_decoration({
        deco_type = "simple",
        sidelen = 8,
        noise_params = {
            offset = -0.4125,
            scale = 0.3575,
            spread = { x = 14, y = 14, z = 14 },
            seed = 1101,
            octaves = 2,
            persist = 0.62,
            lacunarity = 0.675,
        },
        y_max = 31000,
        y_min = 5,
        decoration = {
            "x_farming:beetroot_5",
            "x_farming:beetroot_6",
            "x_farming:beetroot_7",
            "x_farming:beetroot_8",
        },
    }))

    -- No decoration for x_farming_large_cactus.mts

    core.register_decoration(asuna.features.crops.carrot.inject_decoration({
        deco_type = "simple",
        sidelen = 8,
        noise_params = {
            offset = -0.4125,
            scale = 0.3575,
            spread = { x = 14, y = 14, z = 14 },
            seed = 1103,
            octaves = 2,
            persist = 0.62,
            lacunarity = 0.675,
        },
        y_max = 31000,
        y_min = 5,
        decoration = {
            "x_farming:carrot_5",
            "x_farming:carrot_6",
            "x_farming:carrot_7",
            "x_farming:carrot_8",
        },
    }))

    -- Cocoa just uses the jungle tree from default.  No decoration needed.

    core.register_decoration(asuna.features.crops.coffee.inject_decoration({
        deco_type = "simple",
        sidelen = 8,
        noise_params = {
            offset = -0.4125,
            scale = 0.3575,
            spread = { x = 14, y = 14, z = 14 },
            seed = 1104,
            octaves = 2,
            persist = 0.62,
            lacunarity = 0.675,
        },
        y_max = 31000,
        y_min = 5,
        decoration = {
            "x_farming:coffee_3",
            "x_farming:coffee_4",
            "x_farming:coffee_5",
        },
    }))

    core.register_decoration(asuna.features.crops.corn.inject_decoration({
        deco_type = "simple",
        sidelen = 8,
        noise_params = {
            offset = -0.4125,
            scale = 0.3575,
            spread = { x = 14, y = 14, z = 14 },
            seed = 1105,
            octaves = 2,
            persist = 0.62,
            lacunarity = 0.675,
        },
        y_max = 31000,
        y_min = 5,
        decoration = {
            "x_farming:corn_6",
            "x_farming:corn_7",
            "x_farming:corn_8",
            "x_farming:corn_9",
            "x_farming:corn_10",
        },
    }))

    -- We use cotton from Farming Redo.  No decoration here.

    core.register_decoration(asuna.features.crops.kiwi.inject_decoration({
        deco_type = "schematic",
        sidelen = 16,
        noise_params = {
            offset = -0.0005,
            scale = 0.001,
            spread = { x = 80, y = 80, z = 80 },
            seed = 2,
            octaves = 1,
            persist = 0.66
        },
        y_max = 31000,
        y_min = 5,
        schematic = core.get_modpath("x_farming") .. '/schematics/x_farming_kiwi_tree.mts',
        flags = 'place_center_x, place_center_z',
        rotation = 'random',
    }))

    core.register_decoration(asuna.features.crops.melon.inject_decoration({
        deco_type = "simple",
        sidelen = 8,
        noise_params = {
            offset = -0.4125,
            scale = 0.3575,
            spread = { x = 14, y = 14, z = 14 },
            seed = 1107,
            octaves = 2,
            persist = 0.62,
            lacunarity = 0.675,
        },
        y_max = 31000,
        y_min = 5,
        decoration = {
            "x_farming:melon_5",
            "x_farming:melon_6",
            "x_farming:melon_7",
            "x_farming:melon_8",
            "x_farming:melon_block",
        },
    }))

    core.register_decoration({
        deco_type = "simple",
        place_on = { "default:obsidian" },
        biomes = { "fiery", "fiery_below" },
        sidelen = 8,
        fill_ratio = 0.1,
        y_max = 31000,
        y_min = -31000,
        place_offset_y = -1,
        flags = "force_placement",
        decoration = "x_farming:obsidian_wart_decor",
    })

    -- We use the pine trees from default and naturalbiomes.  No decoration needed here.

    core.register_decoration(asuna.features.crops.potato.inject_decoration({
        deco_type = "simple",
        sidelen = 8,
        noise_params = {
            offset = -0.4125,
            scale = 0.3575,
            spread = { x = 14, y = 14, z = 14 },
            seed = 1109,
            octaves = 2,
            persist = 0.62,
            lacunarity = 0.675,
        },
        y_max = 31000,
        y_min = 5,
        decoration = {
            "x_farming:potato_5",
            "x_farming:potato_6",
            "x_farming:potato_7",
            "x_farming:potato_8",
        },
    }))

    core.register_decoration(asuna.features.crops.pumpkin.inject_decoration({
        deco_type = "simple",
        sidelen = 8,
        noise_params = {
            offset = -0.4125,
            scale = 0.3575,
            spread = { x = 14, y = 14, z = 14 },
            seed = 1110,
            octaves = 2,
            persist = 0.62,
            lacunarity = 0.675,
        },
        y_max = 31000,
        y_min = 5,
        decoration = {
            "x_farming:pumpkin_5",
            "x_farming:pumpkin_6",
            "x_farming:pumpkin_7",
            "x_farming:pumpkin_fruit",
        },
    }))

    -- We use the rice from Farming Redo.
    -- TODO: Rename and re-enable the rice from X Farming.

    core.register_decoration(asuna.features.crops.soybean.inject_decoration({
        deco_type = "simple",
        sidelen = 8,
        noise_params = {
            offset = -0.4125,
            scale = 0.3575,
            spread = { x = 14, y = 14, z = 14 },
            seed = 1112,
            octaves = 2,
            persist = 0.62,
            lacunarity = 0.675,
        },
        y_max = 31000,
        y_min = 5,
        decoration = {
            "x_farming:soybean_5",
            "x_farming:soybean_6",
            "x_farming:soybean_7",
        },
    }))

    core.register_decoration(asuna.features.crops.stevia.inject_decoration({
        deco_type = "simple",
        sidelen = 8,
        noise_params = {
            offset = -0.4125,
            scale = 0.3575,
            spread = { x = 14, y = 14, z = 14 },
            seed = 1113,
            octaves = 2,
            persist = 0.62,
            lacunarity = 0.675,
        },
        y_max = 31000,
        y_min = 5,
        decoration = {
            "x_farming:stevia_5",
            "x_farming:stevia_6",
            "x_farming:stevia_7",
            "x_farming:stevia_8",
        },
    }))

    core.register_decoration(asuna.features.crops.strawberry.inject_decoration({
        deco_type = "simple",
        sidelen = 8,
        noise_params = {
            offset = -0.4125,
            scale = 0.3575,
            spread = { x = 14, y = 14, z = 14 },
            seed = 1114,
            octaves = 2,
            persist = 0.62,
            lacunarity = 0.675,
        },
        y_max = 31000,
        y_min = 5,
        decoration = {
            "x_farming:strawberry_1",
            "x_farming:strawberry_2",
            "x_farming:strawberry_3",
            "x_farming:strawberry_4",
        },
    }))
end

-- Water bottle and bowl.
if core.get_modpath("bottles_default") then
    core.register_alias_force("x_farming:bottle_water", "bottles:bottle_of_water")
end

if core.get_modpath("farming") then
    core.register_alias_force("x_farming:bowl", "farming:bowl")
end

-- Crates for Farming Redo crops
if farming.mod == "redo" then
    -- Register crates for Farming Redo crops
    for crop, name in pairs({
        artichoke = "Artichoke",
        asparagus = "Asparagus",
        barley = "Barley",
        beans = "Beans",
        beetroot = "Beetroot",
        blackberry = "Blackberry",
        blueberry = "Blueberry",
        cabbage = "Cabbage",
        carrot = "Carrot",
        chili_pepper = "Chili",
        cocoa_beans = "Cocoa",
        coffee_beans = "Coffee",
        corn = "Corn",
        cucumber = "Cucumber",
        eggplant = "Eggplant",
        garlic = "Garlic",
        ginger = "Ginger",
        grapes = "Grapes",
        hemp_leaf = "Hemp",
        lettuce = "Lettuce",
        melon = "Melon",
        mint_leaf = "Mint",
        oat = "Oat",
        onion = "Onion",
        parsley = "Parsley",
        pea_pod = "Peas",
        pepper = "Pepper",
        pepper_yellow = "Yellow Pepper",
        pepper_red = "Red Pepper",
        pineapple = "Pineapple",
        potato = "Potato",
        pumpkin = "Pumpkin",
        raspberry = "Raspberry",
        rhubarb = "Rhubarb",
        rice = "Rice",
        rye = "Rye",
        soy_pod = "Soy",
        spinach = "Spinach",
        strawberry = "Strawberry",
        sunflower = "Sunflower",
        tomato = "Tomato",
        vanilla = "Vanilla",
    }) do
        if core.registered_items["farming:" .. crop] then
            x_farming.register_crate("crate_" .. crop .. "_3", {
                description = name .. " Crate",
                short_description = name .. " Crate",
                tiles = { "x_farming_crate_" .. crop .. "_3.png" },
                _custom = {
                    crate_item = "farming:" .. crop,
                },
            })
        end
    end
end

print("[x_farming] End Asuna-specific late changes.")
