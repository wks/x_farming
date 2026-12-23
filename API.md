# [Mod] X Farming [x_farming] API

The `x_farming` mod provides an extensible API allowing other mods to hook into crop registration, zero-fuel solar drying recipes, bonemeal sapling tree growth, communal feasts, artisan pies, and storage crates.

---

## Table of Contents

1. [Solar Drying Recipes](#1-solar-drying-recipes)
2. [Bonemeal & Sapling Growth](#2-bonemeal--sapling-growth)
3. [Crop Registration (`register_plant`)](#3-crop-registration-register_plant)
4. [Artisan Pies (`register_pie`)](#4-artisan-pies-register_pie)
5. [Communal Feasts (`register_feast`)](#5-communal-feasts-register_feast)
6. [Storage Crates & Bags](#6-storage-crates--bags)
7. [Composter Integration](#7-composter-integration)

---

## 1. Solar Drying Recipes

The Solar Drying Rack (`x_farming:drying_rack`) dehydrates food under direct sunlight (light level $\ge 13$) without consuming fuel.

### `x_farming.register_drying(input, output, time)`

Registers a drying recipe.

```typescript
function register_drying(
    input: string,   // itemstring of the raw food/input item
    output: string,  // itemstring of the resulting dried food
    time: number     // duration in seconds of direct sunlight exposure required
): void
```

**Example:**
```lua
-- Register a custom tropical fruit for drying
x_farming.register_drying('mymod:mango_slice', 'x_farming:dried_fruit', 20)

-- Register custom raw fish for drying
x_farming.register_drying('mymod:trout_raw', 'x_farming:dried_fish', 25)
```

### `x_farming.get_drying_output(itemname)`

Retrieves the drying output recipe for a given item name.

```typescript
function get_drying_output(
    itemname: string
): { output: string, time: number } | nil
```

---

## 2. Bonemeal & Sapling Growth

### Types

```typescript
type BonemealTreeDef = {
    // Sapling node name
    name: string
    // Chance of success (1 in `chance`, e.g. 2 = 50% chance)
    chance: number
    // Callback to generate the tree from the sapling; returns true if successful
    grow_tree: (pos: Vector) => boolean
}
```

### Methods

#### `x_farming.x_bonemeal:register_tree_defs(defs)`

Registers tree growth definitions so bonemeal and scarecrows can sprout custom trees from saplings.

```typescript
function register_tree_defs(
    defs: BonemealTreeDef[]
): void
```

**Example:**
```lua
x_farming.x_bonemeal:register_tree_defs({
    {
        name = 'mymod:maple_sapling',
        chance = 2,
        grow_tree = function(pos)
            if not x_farming.x_bonemeal.is_on_soil(pos) then
                return false
            end
            core.place_schematic(
                { x = pos.x - 2, y = pos.y, z = pos.z - 2 },
                core.get_modpath('mymod') .. '/schematics/maple_tree.mts',
                'random',
                nil,
                false
            )
            return true
        end
    }
})
```

#### `x_farming.x_bonemeal.is_on_soil(pos)`

Checks whether the node directly beneath `pos` belongs to the soil group.

```typescript
function is_on_soil(pos: Vector): boolean
```

#### `x_farming.x_bonemeal.is_on_sand(pos)`

Checks whether the node directly beneath `pos` belongs to the sand group.

```typescript
function is_on_sand(pos: Vector): boolean
```

---

## 3. Crop Registration (`register_plant`)

Registers a multi-stage agricultural crop with seeds, growth stages, fertility requirements, light levels, harvest drops, and compatibility aliases.

### `x_farming.register_plant(name, def)`

```typescript
type PlantDef = {
    description?: string            // Seed item tooltip description
    harvest_description?: string    // Mature harvest produce description
    inventory_image?: string        // Seed inventory texture
    steps: number                   // Total count of growth stages (e.g. 8)
    minlight?: number               // Minimum light required for growth (default: 1)
    maxlight?: number               // Maximum light required for growth (default: 15)
    fertility?: string[]            // Required soil groups, e.g. {'soil', 'sand'}
    groups?: { [key: string]: number } // Additional node groups
}

function register_plant(name: string, def: PlantDef): void
```

**Example:**
```lua
x_farming.register_plant('mymod:cabbage', {
    description = 'Cabbage Seeds',
    harvest_description = 'Cabbage',
    inventory_image = 'mymod_cabbage_seed.png',
    steps = 8,
    minlight = 3,
    maxlight = 15,
    fertility = { 'soil' },
})
```

---

## 4. Artisan Pies (`register_pie`)

Registers a 4-slice placeable and eatable artisan pie complete with 3D mesh stages, slice items, hunger restoration, and audio.

### `x_farming.register_pie(name, def)`

```typescript
type PieDef = {
    description: string             // Full pie node description
    short_description?: string       // Short name displayed in tooltips
    mesh: string                    // 3D mesh model file
    steps: number                   // Slices count (typically 4)
    item_eat?: number               // Nutrition / HP restored per slice (default: 6)
    sounds?: NodeSoundSpec          // Audio specification
    groups?: { [key: string]: number }
}

function register_pie(name: string, def: PieDef): void
```

**Example:**
```lua
x_farming.register_pie('apple_pie', {
    description = 'Apple Pie',
    short_description = 'Apple Pie',
    mesh = 'x_farming_pie.obj',
    steps = 4,
    item_eat = 6,
})
```

---

## 5. Communal Feasts (`register_feast`)

Registers a placeable 5-portion communal feast bowl that players can scoop with empty wooden bowls (`x_farming:bowl`).

### `x_farming.register_feast(name, def)`

```typescript
type FeastDef = {
    description: string
    short_description: string
    mesh: string
    steps: number                   // Portions count (typically 5)
    last_drop?: string              // Item dropped on the final empty serving (default: 'x_farming:bowl')
    groups?: { [key: string]: number }
}

function register_feast(name: string, def: FeastDef): void
```

---

## 6. Storage Crates & Bags

### `x_farming.allowed_crate_items`

Table containing itemstrings permitted for storage in agricultural crates (`x_farming:crate_*`).

```lua
-- Allow third-party produce to be packed into crates
x_farming.allowed_crate_items['mymod:fresh_blueberry'] = true
x_farming.allowed_crate_items['mymod:sweet_cherry'] = true
```

### `x_farming.register_crate(name, def)`

Registers a single-stack portable crate node that preserves inventory metadata when dug and carried.

```typescript
function register_crate(name: string, def: Table): void
```

---

## 7. Composter Integration

Any node or craftitem from external mods can be made compostable in the Composter (`x_farming:composter`) by assigning it the `compost` group with a percentage chance (1 to 100):

```lua
core.override_item('mymod:pruned_leaves', {
    groups = { compost = 65 }
})

core.override_item('mymod:rotten_fruit', {
    groups = { compost = 85 }
})
```
