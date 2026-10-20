# Cookbook

Find the change you want, then read that recipe's prerequisites before
copying code. **First change** recipes need only the two-file mod setup.
**Basic Lua** assumes the tables and functions in [Modding Basics](Modding-Basics).
Callbacks, hooks, rendering, and platform integrations add further concepts;
an **outline** deliberately leaves part of the feature for you to implement.

New here? Complete [Your First Change](Tutorial-00-Your-First-Change) first.
Use the [tutorials](Tutorials) when you want a whole working project. Every
recipe below links directly to its section and names a fuller walkthrough.

Recipes are written against Red. A **Gen 2 / Gen 3** line under a recipe
says what carries over to Gold, Silver and Crystal and to FireRed, LeafGreen,
Ruby, Sapphire and Emerald, and what does not. For one source that runs on
every game, see [Portable Mods across Gen 1, 2 and 3](Guide-Portable-Mods);
for Gold-specific routing, [Preparing Your Mod for Gen 2](Guide-Preparing-Your-Mod-For-Gen-2).

| # | Recipe | Level | Primary API | Page |
|---|---|---|---|---|
| R01 | [Recolor a battle sprite](Cookbook-Tweaks#r01) | Basic Lua | asset transform | [Tweaks](Cookbook-Tweaks#r01) |
| R02 | [Rewrite one dialogue line](Cookbook-Tweaks#r02) | First change | `text:override` | [Tweaks](Cookbook-Tweaks#r02) |
| R03 | [Buff a move's power](Cookbook-Tweaks#r03) | Basic Lua | `moves:patch` | [Tweaks](Cookbook-Tweaks#r03) |
| R04 | [Rebalance a species' stats](Cookbook-Tweaks#r04) | Basic Lua | `pokemon:patch(baseStats)` | [Tweaks](Cookbook-Tweaks#r04) |
| R05 | [Change a wild encounter table](Cookbook-Tweaks#r05) | Basic Lua | `encounters:patch` | [Tweaks](Cookbook-Tweaks#r05) |
| R18 | [Change a trainer's party](Cookbook-Tweaks#r18) | Basic Lua | `trainers:patch(parties)` | [Tweaks](Cookbook-Tweaks#r18) |
| R08 | [Add a Mart item](Cookbook-Items-And-Balls#r08) | Basic Lua | `items:register` + `text_pointers` | [Items and Balls](Cookbook-Items-And-Balls#r08) |
| R09 | [Define an item use effect](Cookbook-Items-And-Balls#r09) | Basic Lua | `item_effects:register` | [Items and Balls](Cookbook-Items-And-Balls#r09) |
| R10 | [Add a new Poke Ball](Cookbook-Items-And-Balls#r10) | Basic Lua | `balls:register` | [Items and Balls](Cookbook-Items-And-Balls#r10) |
| R11 | [Add a new move (existing effect)](Cookbook-Species-And-Moves#r11) | Basic Lua | `moves:register` | [Species and Moves](Cookbook-Species-And-Moves#r11) |
| R12 | [Add a custom move effect](Cookbook-Species-And-Moves#r12) | Callbacks | `move_effects:register` | [Species and Moves](Cookbook-Species-And-Moves#r12) |
| R13 | [Add a new species](Cookbook-Species-And-Moves#r13) | Basic Lua + assets | `pokemon:register` | [Species and Moves](Cookbook-Species-And-Moves#r13) |
| R14 | [Give a species a party icon](Cookbook-Species-And-Moves#r14) | Basic Lua + assets | `icons:register` | [Species and Moves](Cookbook-Species-And-Moves#r14) |
| R15 | [Give a species a cry](Cookbook-Species-And-Moves#r15) | Basic Lua + audio | `cries:register` | [Species and Moves](Cookbook-Species-And-Moves#r15) |
| R16 | [Add a growth curve](Cookbook-Species-And-Moves#r16) | Functions | `growth_rates:register` | [Species and Moves](Cookbook-Species-And-Moves#r16) |
| R17 | [Add an evolution method](Cookbook-Species-And-Moves#r17) | Advanced outline | `evolution_methods:register` | [Species and Moves](Cookbook-Species-And-Moves#r17) |
| R06 | [Retarget a map's music](Cookbook-Audio#r06) | First change | `map_songs:override` | [Audio](Cookbook-Audio#r06) |
| R07 | [Replace one SFX with a file](Cookbook-Audio#r07) | Basic Lua | `sfx:override({file=})` | [Audio](Cookbook-Audio#r07) |
| R26 | [Author a chiptune (ChipAsm)](Cookbook-Audio#r26) | Advanced audio | `ChipAsm` + `music:register` | [Audio](Cookbook-Audio#r26) |
| R20 | [Add a script command](Cookbook-World-And-Scripting#r20) | Scripting | `mod.commands:register` | [World and Scripting](Cookbook-World-And-Scripting#r20) |
| R21 | [Add a text token](Cookbook-World-And-Scripting#r21) | Functions + text | `tokens:register` | [World and Scripting](Cookbook-World-And-Scripting#r21) |
| R22 | [Add a talk script to an NPC](Cookbook-World-And-Scripting#r22) | Scripting | `map_scripts:register(talk)` | [World and Scripting](Cookbook-World-And-Scripting#r22) |
| R23 | [Spawn a new NPC on a map](Cookbook-World-And-Scripting#r23) | Events | `mod.world:spawnNpc` | [World and Scripting](Cookbook-World-And-Scripting#r23) |
| R24 | [Add an onStep trigger](Cookbook-World-And-Scripting#r24) | Callbacks | `map_scripts` compose | [World and Scripting](Cookbook-World-And-Scripting#r24) |
| R25 | [Add a new map + connection](Cookbook-World-And-Scripting#r25) | Map authoring | `maps:register` | [World and Scripting](Cookbook-World-And-Scripting#r25) |
| R19 | [Add a custom AI brain](Cookbook-Battle-And-Mechanics#r19) | Advanced callbacks | `trainers:patch(brain)` | [Battle and Mechanics](Cookbook-Battle-And-Mechanics#r19) |
| R27 | [React to a battle event](Cookbook-Battle-And-Mechanics#r27) | Events | `events:on("battle.move_used")` | [Battle and Mechanics](Cookbook-Battle-And-Mechanics#r27) |
| R28 | [Wrap the damage hook](Cookbook-Battle-And-Mechanics#r28) | Hooks | `hooks:wrap("battle.damage")` | [Battle and Mechanics](Cookbook-Battle-And-Mechanics#r28) |
| R29 | [Add a status condition](Cookbook-Battle-And-Mechanics#r29) | Advanced mechanics | `statuses:register` | [Battle and Mechanics](Cookbook-Battle-And-Mechanics#r29) |
| R30 | [Add a type + chart row](Cookbook-Battle-And-Mechanics#r30) | Basic Lua + mechanics | `type_chart:register` | [Battle and Mechanics](Cookbook-Battle-And-Mechanics#r30) |
| R31 | [Add a Start-menu entry](Cookbook-UI-And-Infrastructure#r31) | UI hooks | `hooks:wrap("ui.start_menu.items")` | [UI and Infrastructure](Cookbook-UI-And-Infrastructure#r31) |
| R32 | [Register a custom screen](Cookbook-UI-And-Infrastructure#r32) | UI callbacks | `screens:register` + `push_screen` | [UI and Infrastructure](Cookbook-UI-And-Infrastructure#r32) |
| R33 | [Persist mod state](Cookbook-UI-And-Infrastructure#r33) | Events + saves | `mod.save:get/set` | [UI and Infrastructure](Cookbook-UI-And-Infrastructure#r33) |
| R34 | [Define a mod option](Cookbook-UI-And-Infrastructure#r34) | Basic Lua | `mod.options:define` | [UI and Infrastructure](Cookbook-UI-And-Infrastructure#r34) |
| R35 | [Export an inter-mod API](Cookbook-UI-And-Infrastructure#r35) | Advanced multi-mod example | `mod.exports` + `mod.find` | [UI and Infrastructure](Cookbook-UI-And-Infrastructure#r35) |
| R36 | [Scale a battle sprite](Cookbook-Battle-And-Mechanics#r36) | Basic Lua + art | `battle_sprite_scales:register` / `pokemon:patch` | [Battle and Mechanics](Cookbook-Battle-And-Mechanics#r36) |
| R37 | [Reshape Oak's intro speech](Cookbook-UI-And-Infrastructure#r37) | UI hooks + saves | `hooks:wrap("intro.oak_speech.build")` | [UI and Infrastructure](Cookbook-UI-And-Infrastructure#r37) |
| R38 | [Gen-2-like ruleset toggles](Cookbook-Battle-And-Mechanics#r38) | Advanced mechanics | `rulesets` + `hyperBeamSkipRechargeOnKO` | [Battle and Mechanics](Cookbook-Battle-And-Mechanics#r38) |
| R39 | [Shiny indicator overlay](Cookbook-Battle-And-Mechanics#r39) | Advanced rendering | `battle.overlay` + `Stats.isShiny` | [Battle and Mechanics](Cookbook-Battle-And-Mechanics#r39) |
| R49 | [Pick Pokémon sprites on the fly](Cookbook-Battle-And-Mechanics#r49) | Advanced outline | `pokemon.sprite` / `pokemon.icon` | [Battle and Mechanics](Cookbook-Battle-And-Mechanics#r49) |
| R50 | [Swap the player's trainer art](Cookbook-Battle-And-Mechanics#r50) | Art or advanced hooks | `field.playerPics` / `player.sprite` | [Battle and Mechanics](Cookbook-Battle-And-Mechanics#r50) |
| R40 | [Running shoes](Cookbook-World-And-Scripting#r40) | Hooks | `movement.speed` | [World and Scripting](Cookbook-World-And-Scripting#r40) |
| R41 | [Day / night palette](Cookbook-World-And-Scripting#r41) | Hooks + palettes | `world.tod` + `map.palette` | [World and Scripting](Cookbook-World-And-Scripting#r41) |
| R42 | [Slower / faster warp fades](Cookbook-World-And-Scripting#r42) | Basic Lua | `transitions:patch("warp_fade")` | [World and Scripting](Cookbook-World-And-Scripting#r42) |
| R51 | [Make an ordinary NPC battleable](Cookbook-World-And-Scripting#r51) | Advanced scripting | `trainers:register` + `maps`/`map_scripts` | [World and Scripting](Cookbook-World-And-Scripting#r51) |
| R43 | [CD-quality map soundtrack](Cookbook-Audio#r43) | Basic Lua + audio | `music:override({file=})` | [Audio](Cookbook-Audio#r43) |
| R44 | [Distance / indoor music volume](Cookbook-Audio#r44) | Hooks | `music.volume` | [Audio](Cookbook-Audio#r44) |
| R45 | [Bag wrap / page-jump / hold-scroll](Cookbook-UI-And-Infrastructure#r45) | UI hooks | `ui.list_menu` | [UI and Infrastructure](Cookbook-UI-And-Infrastructure#r45) |
| R46 | [Digits on the naming screen](Cookbook-UI-And-Infrastructure#r46) | UI hooks | `ui.naming.grid` | [UI and Infrastructure](Cookbook-UI-And-Infrastructure#r46) |
| R47 | [Wider survey zoom](Cookbook-UI-And-Infrastructure#r47) | Hooks | `zoom.range` | [UI and Infrastructure](Cookbook-UI-And-Infrastructure#r47) |
| R48 | [Super Game Boy border](Cookbook-UI-And-Infrastructure#r48) | Advanced rendering + art | `render.letterbox` | [UI and Infrastructure](Cookbook-UI-And-Infrastructure#r48) |
| R52 | [One-button field actions](Cookbook-World-And-Scripting#r52) | Hooks + world API | `mod.world:availableFieldActions` | [World and Scripting](Cookbook-World-And-Scripting#r52) |
| R53 | [Gen-2-style battle QoL toggles](Cookbook-Battle-And-Mechanics#r53) | UI hooks | `battle.caught_marker_visible` + grid navigation | [Battle and Mechanics](Cookbook-Battle-And-Mechanics#r53) |
| R54 | [React to real-world steps](Cookbook-UI-And-Infrastructure#r54) | Platform integration | `mod.steps` (`steps` permission) | [UI and Infrastructure](Cookbook-UI-And-Infrastructure#r54) |
| R55 | [Species / trainer battle theme](Cookbook-Audio#r55) | Basic Lua + audio | `pokemon:patch` + `trainers:patch(battleTheme)` | [Audio](Cookbook-Audio#r55) |
| R56 | [Trainer palette and per-party names](Cookbook-Battle-And-Mechanics#r56) | Basic Lua + art | `trainers:patch(palette, partyNames)` | [Battle and Mechanics](Cookbook-Battle-And-Mechanics#r56) |

No recipe reaches the total-conversion tier; that is a guided rung
([Tutorial 12](Tutorial-12-Mini-Total-Conversion)), not a copy-paste
snippet, because it coordinates every subsystem at once.
