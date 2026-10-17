# X Farming [x_farming]

An extensive, modular farming and survival extension for Luanti featuring diverse agricultural crops, arboriculture, apiculture with wild bees, biome-based ice fishing, interactive cooking appliances, composting, portable crate storage, and an intelligent multi-game deduplication engine.

![X Farming Showcase](screenshot.png)

[![ContentDB](https://content.luanti.org/packages/SaKeL/x_farming/shields/title/)](https://content.luanti.org/packages/SaKeL/x_farming/)
[![License: LGPL 2.1](https://img.shields.io/badge/License-LGPL_v2.1-blue.svg)](LICENSE.txt)
[![Media License: CC-BY-SA 4.0](https://img.shields.io/badge/Media-CC_BY--SA_4.0-lightgrey.svg)](LICENSE.txt)
[![Luanti Forum](https://img.shields.io/badge/Luanti_Forum-Thread_26464-orange.svg)](https://forum.luanti.org/viewtopic.php?t=26464)
[![Showcase Video](https://img.shields.io/badge/YouTube-Showcase_Video-red.svg)](https://youtu.be/1MhusGD1-w8)

---

## Table of Contents

- [Features](#features)
- [Intelligent Deduplication & Game Settings](#intelligent-deduplication--game-settings)
- [Crops & Agricultural Systems](#crops--agricultural-systems)
- [Arboriculture & Foraging](#arboriculture--foraging)
- [Apiculture (Bees & Honey)](#apiculture-bees--honey)
- [Biome-Based Ice Fishing](#biome-based-ice-fishing)
- [Interactive Appliances & Utilities](#interactive-appliances--utilities)
  - [The Rustic Stove](#the-rustic-stove)
  - [Solar Drying Rack](#solar-drying-rack)
  - [Watering Can & Irrigation Troughs](#watering-can--irrigation-troughs)
  - [Replanting Sickles](#replanting-sickles)
  - [Composter & Bonemeal](#composter--bonemeal)
  - [Protective Scarecrow](#protective-scarecrow)
  - [Storage Crates & Bags](#storage-crates--bags)
  - [Ropes, Ladders, Fences & Safety Nets](#ropes-ladders-fences--safety-nets)
  - [Beeswax Candles](#beeswax-candles)
- [Food & Nutrition Reference](#food--nutrition-reference)
- [World Generation & Biome Spawns](#world-generation--biome-spawns)
- [Configuration Reference](#configuration-reference)
- [Developer API](#developer-api)
- [Compatibility & Supported Games](#compatibility--supported-games)
- [Installation](#installation)
- [License](#license)

---

## Features

- **20+ Agricultural Crops & Plants**: Diverse farming mechanics including stem-regrowing melons and pumpkins, dark-growing obsidian wart on wet obsidian soil, vertical cocoa farming on jungle wood, and wetland paddy rice.
- **Intelligent Multi-Game Deduplication Engine**: Choose how duplicate items and blocks are handled across base games like Luanti Game (MTG), VoxeLibre, and Mineclonia with zero lost functionality or missing blocks.
- **Complete Apiculture System**: Naturally spawning wild beehives, ambient bee swarms, bee jar capturing, domestic beehive management, honeycomb slicing, and pure honey harvesting.
- **Biome-Specific Ice Fishing & Utility Effects**: Drill holes into frozen lakes using the Ice Auger, place fishing rigs, and catch over 50 unique fish, crustaceans, and cephalopods with temporary consumption buffs (Speed, Jump, Water Breathing, Night Vision, Feather Fall, Magma Regeneration), plus rare sunken treasures. Can be toggled off via settings for pure farming setups.
- **Interactive Rustic Stove**: Visual 3D wielditem entity cooking matrix that cooks up to 6 items simultaneously with real-time cooking times, torch/flint ignition, and particle flames.
- **Zero-Fuel Solar Drying Rack**: Sun-dry raw fish into protein-rich dried fish, seaweed into crisp nori, and fruits into sweet raisins/dried fruit on a 6-item visual 3D slatted table.
- **Watering Can & Irrigation Troughs**: Interactive crop watering with blue particles and daily growth stimulation, paired with walkable wooden aqueduct troughs that hydrate surrounding soil cleanly without trench pitfalls.
- **Harvest & Replant Sickles**: Reaping tools in 4 tiers (Wood, Stone, Steel, Diamond) that harvest crops and replant them in one swing, with Diamond Sickles clearing a 3x3 area.
- **Composter & Bonemeal**: Recycle organic waste, leaves, and seeds into potent bonemeal to instantly advance crop growth stages and enrich soils.
- **Protective Scarecrows**: Animated guardians that repel aggressive swarming bees and automatically fertilize surrounding crops when charged with bonemeal.
- **Portable Single-Stack Storage Crates & Bags**: Store raw harvests in compact placeable crates that retain their full contents and visual crop front when dug and relocated.
- **Climbing Ropes & Safety Nets**: Self-extending downward ropes, rope ladders, rustic rope fencing, and bouncy safety nets that completely eliminate fall damage.
- **16 Colored Beeswax Candles & Animated Flames**: Handcraft candles in all standard dye colors with authentic 8-frame flickering flame animation and interactive lighting/extinguishing mechanics.
- **Modern Particle Spawners**: High-performance particle effects with graceful backwards compatibility for Luanti 5.4+.
- **Unified Tooltip Visual Hierarchy**: Color-coded stat values (Hunger in sand brown, Health/Heal in soft red, Compost chance in mint green, lore/hints in muted gray, and vibrant status effect indicators).
- **Placeable & Shareable Foods**: Shareable 4-slice artisan pies (Strawberry, Chocolate, Honey Kiwi, Pumpkin), hot cups of coffee, and placeable popcorn tubs.
- **Extensive Mod & Hunger Support**: Native integration with `hbhunger`, `hunger_ng`, `stamina`, `playerphysics`, `playereffects`, `candles_3d`, `stairs`, `dungeon_loot`, and `everness`.

---

## Intelligent Deduplication & Game Settings

When playing with various Luanti games (such as Luanti Game (MTG), VoxeLibre, or Mineclonia), similar items (like carrots, potatoes, beetroots, cotton, wool/pillows, and cacti) can appear duplicated in inventories or creative tabs.

**X Farming** features an intelligent deduplication engine configured via `settingtypes.txt` or `luanti.conf`.

### Master Mode: `x_farming_deduplication_mode`

| Mode | Behavior |
| :--- | :--- |
| `both` *(Default)* | Keeps all `x_farming` items and base game items registered distinctly. Adds reciprocal cross-crafting recipes so either variant can be used interchangeably in all recipes. |
| `game` | Intelligently falls back to base game items and blocks (e.g. `mcl_farming:carrot` or `farming:carrot`). Aliases all growing crop stages, registers world migration LBMs so existing world nodes seamlessly transition to game equivalents, and permits game items inside storage crates. |
| `x_farming` | Enforces `x_farming` items and blocks by aliasing base game items to `x_farming` equivalents. |

### Granular Category Toggles

When master mode is set to `game` or `x_farming`, you can customize which specific categories are deduplicated:

- `x_farming_dedup_crops` *(Default: `true`)*: Carrot, potato, and beetroot crops, items, and seeds.
- `x_farming_dedup_cotton` *(Default: `true`)*: Cotton plants, cotton balls, and string.
- `x_farming_dedup_food` *(Default: `true`)*: Common staples including bread, flour, cookies, and pumpkin pie.
- `x_farming_dedup_pillows` *(Default: `false`)*: Deduplicate x_farming pillows with base game wool.
- `x_farming_dedup_cactus` *(Default: `false`)*: Deduplicate cactus blocks.

---

## Crops & Agricultural Systems

| Crop | Seed / Planting Material | Planting Medium | Growth Stages | Special Mechanics |
| :--- | :--- | :--- | :---: | :--- |
| **Carrot** | `x_farming:seed_carrot` | Wet Soil | 8 | Yields fresh carrots; can be crafted into restorative Golden Carrots. |
| **Potato** | `x_farming:potato` | Wet Soil | 8 | Can be baked in a furnace/stove; rare chance to harvest a Poisonous Potato. |
| **Beetroot** | `x_farming:seed_beetroot` | Wet Soil | 8 | Yields beetroots; craftable into hearty Beetroot Soup with a soup bowl. |
| **Melon** | `x_farming:seed_melon` | Wet Soil | 8 | When fully grown, spawns an adjacent Melon Block. Harvesting the block leaves the stem intact to regrow more melons. |
| **Pumpkin** | `x_farming:seed_pumpkin` | Wet Soil | 8 | Spawns an adjacent Pumpkin Block. Stem remains after harvest to regrow pumpkins indefinitely. Carve with Shears from any face to yield Seeds and Pumpkin Mash with bouncy cartoon particle bursts. Light with a Torch to craft glowing Jack-o'-Lanterns. |
| **Corn** | `x_farming:seed_corn` | Wet Soil | 10 | Yields corn cobs. Roast over fire into Roasted Corn on the Cob, pop into Popped Corn/buckets, or bake into golden Cornbread and thin Tortillas. |
| **Coffee** | `x_farming:seed_coffee` | Wet Soil | 5 | Yields Coffee Beans. Brew into cold coffee, heat into hot coffee cups, mix with ice/snow for Iced Coffee (grants a 20s speed boost), blend into rich Mocha, or bake into espresso Coffee Cake. |
| **Cocoa** | `x_farming:cocoa_bean` | Jungle Tree Trunks | 3 | Vertical farming: Plant directly onto the side of jungle tree trunks. Yields cocoa beans for crafting chocolate, cookies, and donuts. |
| **Barley** | `x_farming:seed_barley` | Wet Soil | 8 | Traditional cereal grain; can be milled into flour and baked into bread. |
| **Rice** | `x_farming:seed_rice` | Wet / Flooded Soil | 8 | Wetland crop; craftable into bowls of steamed rice, sushi maki, and sushi nigiri. |
| **Soybean** | `x_farming:seed_soybean` | Wet Soil | 7 | High-protein legume; extracted into Raw Soymilk and cooked into wholesome drinkable Soymilk Bottles. |
| **Stevia** | `x_farming:seed_stevia` | Wet Soil | 8 | Natural sweetener; alternative ingredient for sugar in baking recipes. |
| **Strawberry** | `x_farming:seed_strawberry` | Wet Soil | 4 | Delicate berries; eaten raw, baked into artisan pies, cooked into Strawberry Jam, or crafted into Chocolate-Covered Strawberries and Fruit Bowls. |
| **Cotton** | `x_farming:seed_cotton` | Wet Soil | 8 | Produces cotton balls and string for crafting ropes, safety nets, Medical Bandages (restores HP & stamina), and woven Canvas blocks. |
| **Obsidian Wart** | `x_farming:obsidian_wart` | Wet Obsidian Soil | 6 | **Dark Farming**: Grows in complete darkness without sunlight. Cultivated using an Obsidian Hoe. Harvested to craft Wart Bricks, Wart Blocks, and Wartrack. |

---

## Arboriculture & Foraging

- **Kiwi Tree**: Found in savannas. Yields delicious kiwi fruit, saplings, and a distinct wood set complete with planks, stairs, and slabs. Kiwi fruits regrow on the trunk over time.
- **Pine Nut Tree**: Found in taigas and coniferous forests. Harvest pine cones to extract pine nuts, which can be roasted on the stove or eaten raw. Features full wood and stair sets.
- **Large Cactus with Dragon Fruit**: Thrives in arid deserts. Requires an axe to carefully harvest ripe Dragon Fruits. Fruits naturally regrow on the cactus pads. Seedlings can be crafted for domestic farming.
- **Christmas Tree**: A decorative evergreen tree adorned with glowing animated colored lights and a golden star topper. Lights can be toggled on and off.
- **Salt Formations**: Naturally generates in rainforest swamps and savanna shores. Mined to produce cooking salt, an essential seasoning for stews and baked dishes.

---

## Apiculture (Bees & Honey)

Establish a domestic apiary to boost your farm's productivity and harvest sweet honey:

1. **Wild Beehives**: Naturally spawn hanging under tree branches in temperate and tropical biomes, surrounded by buzzing bee particles, ambient sounds, and animated 3D bees with fluttering translucent wings.
2. **Catching Bees**: Craft an Empty Glass Jar (`x_farming:jar_empty`). Approach a flying bee or wild hive and right-click to capture it into a `x_farming:jar_with_bee`.
3. **Domestic Beehives**: Craft a wooden Beehive (`x_farming:bee_hive`) and place it near flowering plants. Right-click with your bee jar to populate the hive (holds up to 3 bees).
4. **Pollination**: Bees will exit the hive during daylight, fly to nearby flowers, pollinate crops to accelerate growth, and return with nectar.
5. **Harvesting**:
   - **Honey Bottles**: When the hive is dripping with honey, right-click with an empty glass bottle (`x_farming:glass_bottle`, `vessels:glass_bottle`, or `mcl_bottles:glass_bottle`) to collect a **Honey Bottle**.
   - **Honeycomb**: Right-click a full hive with Shears or a **Honeycomb Saw** (`x_farming:honeycomb_saw`) to harvest raw **Honeycomb** without damaging the hive.
6. **Bee Defenses**: Punching a bee or disturbing a wild hive without care will agitate the bees, inflicting stinging damage. Install a **Scarecrow** nearby to pacify bees and protect yourself!

---

## Biome-Based Ice Fishing

Brave the frozen waters for unique marine catches:

1. **Drill an Ice Hole**: Craft an **Ice Auger** (`x_farming:ice_auger`) from steel and wood. Right-click ice above water to drill an opening.
2. **Deploy the Rig**: Place an **Ice Fishing Rig** (`x_farming:ice_fishing`) directly into the drilled hole.
3. **Surrounding Ice Check**: The rig checks for undisturbed ice surrounding the hole. More open ice sheets yield faster, higher-tier catches!
4. **Catches & Treasures**: Over 50 distinct species are distributed across global biomes:
   - **Icesheet & Ocean**: Frozen Boneminnow, Angler, Pearl Isopod, Paddlefish, Dwarf Caiman, Electric Eel.
   - **Swamps & Rivers**: Swamp Darter, Swamp Frog, Sturgeon, Sunfish, Swordfish.
   - **Tropical & Coral**: Angelfish, Manta Ray, Magma Slimefish, Lingcod, Moray Eel.
   - **Sunken Treasures**: Diamonds, Mese Crystals, Diamond Anglers, Goldfish, True Goldfish, Father Sun, and Mother Moon artifacts.

### Fish Species & Temporary Utility Effects

Consuming fresh catches provides thematic, short-duration utility buffs that reward adventurous anglers:

| Effect Category | Examples | Duration | Mechanics & Compatibility |
| :--- | :--- | :---: | :--- |
| **Speed Boost** | Electric Eel, Barracuda, Swordfish | 15–20s | +30% to +40% movement speed; integrates with `playerphysics`, `mcl_potions`, and physics overrides. |
| **Jump Boost** | Flying Fish, Grass Carp, Mudskipper, Rainbow Trout | 15–20s | +35% to +45% jump height; safely restores default jump upon expiration. |
| **Water Breathing** | Pearl Isopod, Moray Eel, Giant Barb, Pufferfish | 20–30s | Replenishes oxygen bubbles immediately and prolongs submerged breath capacity. |
| **Night Vision** | Anglerfish, Diamond Angler, Deep Sea Gulper | 30–45s | Boosts visual illumination in dark caverns and deep sea trenches. |
| **Feather Fall / Low Gravity** | Manta Ray, Ghost Fish | 15–20s | Reduces falling speed and gravitational pull for safe cliff descents. |
| **Magma / Fire Regen** | Magma Slimefish, Magma Guppy | 15s | Grants rapid heat healing (+5 to +8 HP) when exposed to extreme temperatures. |
| **Vitality & Regeneration** | True Goldfish, Golden Salmon, Celestial Pearl | 20s | Periodic health restoration over time for sustained survivability. |

All effects seamlessly integrate with existing server physics frameworks (`playerphysics`, `mcl_potions`, `monoid` physics, `playereffects`, and engine `set_physics_override`).

---

## Interactive Appliances & Utilities

### The Rustic Stove

A functional culinary appliance featuring real-time 3D visual cooking:

- **Ignition**: Right-click the inactive stove with a torch or flint and steel to light the fire.
- **Visual Cooking Matrix**: Place up to 6 cookable food items onto the stove's surface. Items are rendered in real 3D on the cooktop!
- **Universal Cooking Compatibility**: Automatically supports any recipe registered with the engine's `cooking` craft method.
- **Extinguishing**: Right-click with any shovel to instantly extinguish the flame, or let it automatically cool down when cooking is finished.

### Solar Drying Rack

An eco-friendly, zero-fuel outdoor dehydrator adapting the 3D entity display matrix to dry foods under open sunlight:

- **Visual 3D Table ($2 \times 3$, 6 items)**: Place up to 6 raw fish, kelp, or fruits flat upon the slatted mesh.
- **Solar Powered**: Operates during daytime when exposed to direct sunlight (light level $\ge 13$) with clear sky above.
- **Drying Recipes**:
  - **Raw Fish** $\to$ **Dried Fish** (Hunger: 4, high protein, long shelf life).
  - **Kelp / Seaweed** $\to$ **Dried Nori** (Hunger: 1, crisp sheets essential for crafting Sushi Maki).
  - **Apples / Berries / Strawberries / Melons / Kiwi / Pumpkin** $\to$ **Dried Fruit** (Hunger: 3, portable sweet snack).
- **Nearest-Slot Retrieval**: Empty-hand right-click or sneak-right-click anywhere on the rack retrieves the nearest item pointing at the slatted surface prior to drying completion.
- **Completion Drops**: Upon drying completion, finished items drop atop the rack with subtle dust particle effects and sound effects.
- **Real-Time Infotext**: Dynamically communicates status (`Empty`, `Drying in sunlight - X items`, `Waiting for sunlight - X items`).

### Watering Can & Irrigation Troughs

- **Watering Can**: Handcrafted from steel ingots and wood. Holds up to 35 uses of water.
  - **Growth Stimulation**: Hydrating a crop advances its growth stage once per day, safely tracked via node metadata, releasing a burst of green sparkle particles and chimes.
  - **Soil Wetting**: Directly hydrates dry tilled soil into rich wet soil with blue water droplets.
  - **Water & Wear Conservation**: Wear and water charges are only consumed when watering actually takes effect. Right-clicking fully grown crops, already-watered crops, or wet soil does not consume uses and gives helpful throttled chat feedback.
  - **Refill Station**: Refill quickly at any water source node or irrigation trough.
  - **Container Safety**: Right-clicking chests, furnaces, stoves, drying racks, or doors with a watering can in hand opens the container without spraying water.
- **Irrigation Trough**: A wooden aqueduct basin reinforced with iron brackets that holds clean contained water.
  - **Safe Farmland Hydration**: Emits water moisture (`group:water`) to maintain all surrounding tilled soil permanently wet within 3–4 blocks.
  - **Walkable Surface**: Fully collision-boxed so farmers and livestock can run smoothly across fields without falling into hazardous open trenches.
  - **Refill Station**: Right-click with empty buckets or watering cans to quickly refill water.

### Replanting Sickles

Speed up farm labor with balanced harvesting and automatic field replanting:

- **4 Material Tiers**:
  - **Wooden Sickle** (30 uses)
  - **Stone Sickle** (70 uses)
  - **Steel Sickle** (200 uses)
  - **Diamond Sickle** (800 uses, **$3 \times 3$ Area Harvest**)
- **Dual Harvesting Action**: Supports left-click swinging/punching (`on_use`) and right-clicking (`on_place`).
- **Auto-Replant Mechanics**:
  - **Creative Mode**: Automatically replants harvested crops to stage 1 without consuming seeds from inventory, while retaining all harvest drops.
  - **Survival Mode**: Intelligently deducts 1 seed from the freshly harvested crop's drops to replant the field in place. If the crop drops no seeds, it seamlessly checks the player's inventory for a matching seed. If no seeds exist in drops or inventory, the crop is cleared and the player is notified (`No seeds available to replant.`).
- **Crop Protection**: Does not damage premature growing crops on accidental click. Sneak-click allows normal digging when you wish to clear or relocate fields.
- **Container Safety**: Right-clicking interactive containers (chests, furnaces, stoves, drying racks, doors) with a sickle in hand delegates to the container, opening it normally.

### Composter & Bonemeal

Recycle surplus agricultural waste into high-grade organic fertilizer:

- **Adding Material**: Right-click the composter with leaves, saplings, grass, seeds, or food. Each item has a tailored probability to advance the compost layer.
- **Harvesting Bonemeal**: Once the composter reaches maximum capacity, right-click to harvest pure **Bonemeal**.
- **Fertilizing**: Use bonemeal directly on growing crops to advance their growth stages, or apply it to soil to enrich it.

### Protective Scarecrow

Keep pests away and protect your harvests:

- **Crafting**: Assemble using wooden sticks, wool/pillows, and a carved pumpkin head.
- **Bonemeal Activation**: Right-click the scarecrow with bonemeal to activate its aura.
- **Crop Growth Aura**: In a 5-node radius, the scarecrow periodically applies bonemeal boosts to random seeds and growing plants.
- **Bee Pacification**: Dissuades aggressive bee swarms from stinging players within its sphere of influence.

### Pumpkin Carving & Jack-o'-Lanterns

- **Carving**: Right-click any side of a pumpkin block with shears. The carved face is accurately positioned on the interacting face, releasing bouncy cartoon particle bursts and dropping 4 seeds and 2 pumpkin mash.
- **Illumination**: Right-click a carved pumpkin with a torch to light it into a glowing **Jack-o'-Lantern**.
- **Culinary**: Pumpkin mash can be simmered into warm **Pumpkin Soup** or baked into **Pumpkin Pies**.

### Medical Bandages & Canvas Fabric

- **Medical Bandage**: Crafted from harvested cotton fibers. When used, it immediately heals 3 HP and restores stamina.
- **Canvas Block**: A strong, decorative woven fabric block crafted from raw cotton fibers.

### Storage Crates & Bags

Compact, stackable single-stack storage nodes designed for agricultural logistics:

- **Single-Stack Storage**: Crates store up to 1 full stack of raw farming crops (melons, pumpkins, potatoes, carrots, coffee, corn, cocoa, wheat, fish, etc.).
- **Portable Inventory**: Digging a crate preserves its item stack in metadata. You can carry filled crates in your inventory or transport them in minecarts.
- **Dynamic Visuals**: When placed, the crate dynamically renders the stored item's texture on its exterior.
- **Bags**: Specialized cloth bags specifically tailored for storing bulk salt.
- **Deduplication Aware**: Seamlessly accepts native base game items (e.g. `farming:wheat` or `mcl_farming:wheat`) when deduplication is active.

### Ropes, Ladders, Fences & Safety Nets

- **Ropes**: When placed or right-clicked on an existing rope, ropes automatically extend straight downward into ravines, caves, or wells. Climbable like ladders.
- **Safety Nets**: Woven from strong fiber. Bouncy and completely eliminates all fall damage when landed upon from any height.
- **Rope Fences**: Rustic, low-cost boundary fencing ideal for animal paddocks and crop fields.

### Beeswax Candles

- Crafted from pure beeswax harvested from domestic beehives.
- Available in all 16 standard dye colors.
- Features a lively, hand-crafted 8-frame flickering animated candle flame texture (`x_farming_candle_flame_animated.png`).
- Interactive lighting via torches/flint and extinguishing via punch/right-click.
- Automatically enhances into full 3D models when the `candles_3d` mod is present.

---

## Food & Nutrition Reference

Nutritional values when running with `hbhunger` or `hunger_ng` (falls back to health restoration if hunger mods are not installed):

| Food Item | Hunger / Saturation | Direct Health Restoration | Returns / Vessel | Special Effects |
| :--- | :---: | :---: | :--- | :--- |
| **Golden Carrot** | 10 | +10 HP | — | Supreme nourishment; restorative golden aura. |
| **Golden Melon Slice** | 10 | +10 HP | — | Supreme nourishment; restorative golden aura. |
| **Fish Stew** | 8 | +8 HP | Soup Bowl | Hearty meal made with fresh fish, baked potato, salt, and carrot. |
| **Bowl of French Potatoes** | 8 | +8 HP | Soup Bowl | Crispy seasoned potatoes. |
| **Bowl of Baked Fish** | 8 | +8 HP | Soup Bowl | Roasted fish filet with salt seasoning. |
| **Bowl of Melon Slush** | 8 | +8 HP | Soup Bowl | Chilled melon dessert. |
| **Cornbread** | 7 | +7 HP | — | Hearty golden bread baked from corn and flour. |
| **Fruit Bowl** | 7 | +7 HP | Soup Bowl | Refreshing blend of fresh fruits. |
| **Beetroot Soup** | 6 | +6 HP | Soup Bowl | Traditional warm root soup. |
| **Hot Coffee Cup** | 6 | +4 HP | Empty Glass | Placeable decor; warming restorative beverage. |
| **Baked Potato** | 6 | +6 HP | — | Cooked in a furnace or rustic stove. |
| **Pumpkin Pie** | 6 | +6 HP | — | Traditional baked festive pie. |
| **Pumpkin Soup** | 6 | +6 HP | Soup Bowl | Hearty warm pumpkin chowder. |
| **Coffee Cake** | 6 | +6 HP | — | Sweet espresso-infused crumb cake. |
| **Artisan Pie Slices** | 6 | +6 HP | — | Strawberry, Chocolate, and Honey Kiwi slices. |
| **Honey Bottle** | 6 | +6 HP | Glass Bottle | Pure raw honey; cures poison. |
| **Roasted Corn on the Cob** | 5 | +5 HP | — | Charred corn roasted over heat. |
| **Mocha** | 5 | +5 HP | Glass Bottle | Rich chocolate espresso; high saturation. |
| **Sushi Maki** | 5 | +5 HP | — | Rolled rice with seaweed and fresh fish. |
| **Bread** | 5 | +5 HP | — | Freshly baked loaf from barley or wheat flour. |
| **Popcorn Bucket** | 5 | +5 HP | — | Placeable decorative tub of popped corn. |
| **Strawberry Jam** | 4 | +4 HP | Glass Bottle | Sweet homemade strawberry preserves. |
| **Chocolate-Covered Strawberry** | 4 | +4 HP | — | Sweet ripe strawberry dipped in chocolate. |
| **Chocolate Donut** | 4 | +4 HP | — | Sweet pastry glazed with cocoa. |
| **Dried Fish** | 4 | +4 HP | — | Sun-dried salted fish with high protein and long shelf life. |
| **Dried Fruit** | 3 | +3 HP | — | Sweet medley of sun-dried berries and raisins. |
| **Raw Carrot / Beetroot** | 3 | +3 HP | — | Freshly harvested raw root vegetable. |
| **Tortilla** | 3 | +3 HP | — | Thin unleavened flatbread made from cornmeal. |
| **Sushi Nigiri** | 3 | +3 HP | — | Hand-pressed rice topped with fresh fish. |
| **Chocolate Bar** | 3 | +3 HP | — | Crafted from roasted cocoa beans. |
| **Dried Nori** | 1 | +1 HP | — | Crisp dried seaweed sheet; essential for wrapping sushi. |
| **Iced Coffee** | 2 | +2 HP | Glass Bottle | Chilled coffee; grants a 20s speed boost! |
| **Soymilk Bottle** | 2 | +2 HP | Glass Bottle | Nutritious plant milk; used in cooking and baking. |
| **Pumpkin Mash** | 2 | +2 HP | — | Carved pumpkin pulp; eaten raw or cooked into soup/pie. |
| **Raw Potato / Melon** | 2 | +2 HP | — | Light snack. |
| **Kiwi / Strawberry** | 2 | +2 HP | — | Fresh sweet fruit. |
| **Dragon Fruit** | 2 | +2 HP | — | Harvested from desert cacti. |
| **Roasted Pine Nuts** | 2 | +2 HP | — | Crispy roasted nuts from pine cones. |
| **Poisonous Potato** | -6 | -5 HP / Poison | — | Hazardous harvest defect; induces illness! |

---

## World Generation & Biome Spawns

Plants, wild beehives, and trees naturally decorate the world based on temperature, humidity, and biomes:

- **Grassland**: Carrots, Melons, Soybeans.
- **Savanna**: Kiwi Trees, Coffee Bushes, Stevia, Savanna Shore Salt deposits.
- **Coniferous Forest / Taiga**: Strawberries, Pine Nut Trees.
- **Desert / Sandstone Desert**: Large Cactus with Dragon Fruit, Corn, Pumpkins.
- **Rainforest**: Cocoa (growing on Jungle Wood), Rainforest Swamp Salt pans.
- **Cold Desert / Tundra**: Cold-hardy Potatoes, Wild Beetroots.
- **Deep Underground (below -1000)**: Wild Obsidian Wart patches growing in dark volcanic caverns.
- **Dungeon Loot Chests**: High-value seeds, rare fish treasures, and golden crops occasionally appear in underground dungeon chests.

---

## Configuration Reference

All settings can be configured through the Luanti "Settings" -> "All Settings" -> "Mods" -> "x_farming" menu or manually specified in `luanti.conf`:

```ini
# Deduplication mode: 'both' (default), 'game' (fallback to base game), or 'x_farming'
x_farming_deduplication_mode = both

# Granular deduplication toggles (active when mode is 'game' or 'x_farming')
x_farming_dedup_crops = true
x_farming_dedup_cotton = true
x_farming_dedup_food = true
x_farming_dedup_pillows = false
x_farming_dedup_cactus = false

# Enable or disable the ice fishing system, items, and node registrations
x_farming_enable_ice_fishing = true
```

---

## Developer API

Other mods can easily hook into X Farming's systems:

### 1. Register Composter Items
Give any item or node the `compost` group with a percentage value (1 to 100):
```lua
core.override_item('mymod:plant_cutting', {
    groups = { compost = 65 }
})
```

### 2. Register Sapling Bonemeal Growth
Allow bonemeal to instantly sprout custom mod saplings:
```lua
x_farming.x_bonemeal:register_tree_defs({
    {
        name = 'mymod:maple_sapling',
        chance = 2,
        grow_tree = function(pos)
            if not x_farming.x_bonemeal.is_on_soil(pos) then
                return false
            end
            core.place_schematic(pos, core.get_modpath('mymod') .. '/schematics/maple_tree.mts')
            return true
        end
    }
})
```

### 3. Register Solar Drying Recipes
Register custom food items to dehydrate on the zero-fuel Solar Drying Rack:
```lua
x_farming.register_drying('mymod:raw_mango', 'x_farming:dried_fruit', 20)
```

### 4. Register Additional Crate Items
Permit custom mod items to be stored inside storage crates:
```lua
x_farming.allowed_crate_items['mymod:fresh_blueberry'] = true
```

For complete function signatures and TypeScript type definitions, see [API.md](API.md).

---

## Compatibility & Supported Games

**Supported Games**:
- **Luanti Game (MTG)** (`default`, `farming`, `wool`, `dye`, `stairs`)
- **VoxeLibre** (`mcl_core`, `mcl_farming`, `mcl_stairs`, `mcl_dye`)
- **Mineclonia** (`mcl_core`, `mcl_farming`, `mcl_stairs`, `mcl_dye`)
- **Everness** (Native biome spawning and decoration registration)

**Supported Optional Mods**:
- `mcl_bone_meal` (Seamless bonemeal growth advancement for all x_farming crops and cocoa)
- `hbhunger` & `hunger_ng` & `stamina` (Full nutritional satiation and healing data)
- `candles_3d` (Upgrades candle visuals to detailed 3D meshes)
- `dungeon_loot` (Integrates seeds and farming loot into world dungeons)
- `mobs_animal` & `mcl_mobs` (Livestock and animals follow and breed with x_farming crops and seeds)

---

## Installation

1. Download or clone this repository into your Luanti `mods/` directory:
   ```bash
   git clone https://bitbucket.org/minetest_gamers/x_farming.git mods/x_farming
   ```
2. Enable `x_farming` in your world configuration or server settings.
3. For general instructions on installing mods in Luanti, refer to the [Luanti Mod Installation Guide](https://wiki.luanti.org/Installing_Mods).

---

## Human Authorship Certification (Zero AI)

This project is entirely handcrafted. Every line of code, commit, configuration, documentation, and creative asset was designed, authored, and verified solely by human maintainers. No generative AI or automated generation tools were used at any stage of development.

## License

- **Source Code**: [LGPL-2.1-or-later](LICENSE.txt) (GNU Lesser General Public License v2.1 or later)
- **Media (Textures, Models, Sounds)**: [CC-BY-SA-4.0](LICENSE.txt) (Creative Commons Attribution-ShareAlike 4.0 International)
- **Author**: SaKeL
