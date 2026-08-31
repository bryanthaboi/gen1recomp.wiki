# Cookbook

Task-sized recipes: one goal, one registry or hook, one code block, one
checkpoint. The fast path for people who already know the
[tutorial ladder](Tutorial-01-Sprite-And-Text-Tweak) and just need one
thing. Each recipe links the concept page that explains its mechanism.

| # | Recipe | Primary API | Page |
|---|---|---|---|
| R01 | Recolor a battle sprite | asset transform | [Tweaks](Cookbook-Tweaks) |
| R02 | Rewrite one dialogue line | `text:override` | [Tweaks](Cookbook-Tweaks) |
| R03 | Buff a move's power | `moves:patch` | [Tweaks](Cookbook-Tweaks) |
| R04 | Rebalance a species' stats | `pokemon:patch(baseStats)` | [Tweaks](Cookbook-Tweaks) |
| R05 | Change a wild encounter table | `encounters:patch` | [Tweaks](Cookbook-Tweaks) |
| R18 | Change a trainer's party | `trainers:patch(parties)` | [Tweaks](Cookbook-Tweaks) |
| R08 | Add a Mart item | `items:register` + `text_pointers` | [Items and Balls](Cookbook-Items-And-Balls) |
| R09 | Define an item use effect | `item_effects:register` | [Items and Balls](Cookbook-Items-And-Balls) |
| R10 | Add a new Poke Ball | `balls:register` | [Items and Balls](Cookbook-Items-And-Balls) |
| R11 | Add a new move (existing effect) | `moves:register` | [Species and Moves](Cookbook-Species-And-Moves) |
| R12 | Add a custom move effect | `move_effects:register` | [Species and Moves](Cookbook-Species-And-Moves) |
| R13 | Add a new species | `pokemon:register` | [Species and Moves](Cookbook-Species-And-Moves) |
| R14 | Give a species a party icon | `icons:register` | [Species and Moves](Cookbook-Species-And-Moves) |
| R15 | Give a species a cry | `cries:register` | [Species and Moves](Cookbook-Species-And-Moves) |
| R16 | Add a growth curve | `growth_rates:register` | [Species and Moves](Cookbook-Species-And-Moves) |
| R17 | Add an evolution method | `evolution_methods:register` | [Species and Moves](Cookbook-Species-And-Moves) |
| R06 | Retarget a map's music | `map_songs:override` | [Audio](Cookbook-Audio) |
| R07 | Replace one SFX with a file | `sfx:override({file=})` | [Audio](Cookbook-Audio) |
| R26 | Author a chiptune (ChipAsm) | `ChipAsm` + `music:register` | [Audio](Cookbook-Audio) |
| R20 | Add a script command | `mod.commands:register` | [World and Scripting](Cookbook-World-And-Scripting) |
| R21 | Add a text token | `tokens:register` | [World and Scripting](Cookbook-World-And-Scripting) |
| R22 | Add a talk script to an NPC | `map_scripts:register(talk)` | [World and Scripting](Cookbook-World-And-Scripting) |
| R23 | Spawn a new NPC on a map | `mod.world:spawnNpc` | [World and Scripting](Cookbook-World-And-Scripting) |
| R24 | Add an onStep trigger | `map_scripts` compose | [World and Scripting](Cookbook-World-And-Scripting) |
| R25 | Add a new map + connection | `maps:register` | [World and Scripting](Cookbook-World-And-Scripting) |
| R19 | Add a custom AI brain | `trainers:patch(brain)` | [Battle and Mechanics](Cookbook-Battle-And-Mechanics) |
| R27 | React to a battle event | `events:on("battle.move_used")` | [Battle and Mechanics](Cookbook-Battle-And-Mechanics) |
| R28 | Wrap the damage hook | `hooks:wrap("battle.damage")` | [Battle and Mechanics](Cookbook-Battle-And-Mechanics) |
| R29 | Add a status condition | `statuses:register` | [Battle and Mechanics](Cookbook-Battle-And-Mechanics) |
| R30 | Add a type + chart row | `type_chart:register` | [Battle and Mechanics](Cookbook-Battle-And-Mechanics) |
| R31 | Add a Start-menu entry | `hooks:wrap("ui.start_menu.items")` | [UI and Infrastructure](Cookbook-UI-And-Infrastructure) |
| R32 | Register a custom screen | `screens:register` + `push_screen` | [UI and Infrastructure](Cookbook-UI-And-Infrastructure) |
| R33 | Persist mod state | `mod.save:get/set` | [UI and Infrastructure](Cookbook-UI-And-Infrastructure) |
| R34 | Define a mod option | `mod.options:define` | [UI and Infrastructure](Cookbook-UI-And-Infrastructure) |
| R35 | Export an inter-mod API | `mod.exports` + `mod.find` | [UI and Infrastructure](Cookbook-UI-And-Infrastructure) |
| R36 | Scale a battle sprite | `battle_sprite_scales:register` / `pokemon:patch` | [Battle and Mechanics](Cookbook-Battle-And-Mechanics) |
| R37 | Reshape Oak's intro speech | `hooks:wrap("intro.oak_speech.build")` | [UI and Infrastructure](Cookbook-UI-And-Infrastructure) |
| R38 | Gen-2-like ruleset toggles | `rulesets` + `hyperBeamSkipRechargeOnKO` | [Battle and Mechanics](Cookbook-Battle-And-Mechanics) |
| R39 | Shiny indicator overlay | `battle.overlay` + `Stats.isShiny` | [Battle and Mechanics](Cookbook-Battle-And-Mechanics) |
| R49 | Pick Pokémon sprites on the fly | `pokemon.sprite` / `pokemon.icon` | [Battle and Mechanics](Cookbook-Battle-And-Mechanics) |
| R50 | Swap the player's trainer art | `field.playerPics` / `player.sprite` | [Battle and Mechanics](Cookbook-Battle-And-Mechanics) |
| R40 | Running shoes | `movement.speed` | [World and Scripting](Cookbook-World-And-Scripting) |
| R41 | Day / night palette | `world.tod` + `map.palette` | [World and Scripting](Cookbook-World-And-Scripting) |
| R42 | Slower / faster warp fades | `transitions:patch("warp_fade")` | [World and Scripting](Cookbook-World-And-Scripting) |
| R51 | Make an ordinary NPC battleable | `trainers:register` + `maps`/`map_scripts` | [World and Scripting](Cookbook-World-And-Scripting) |
| R43 | CD-quality map soundtrack | `music:override({file=})` | [Audio](Cookbook-Audio) |
| R44 | Distance / indoor music volume | `music.volume` | [Audio](Cookbook-Audio) |
| R45 | Bag wrap / page-jump / hold-scroll | `ui.list_menu` | [UI and Infrastructure](Cookbook-UI-And-Infrastructure) |
| R46 | Digits on the naming screen | `ui.naming.grid` | [UI and Infrastructure](Cookbook-UI-And-Infrastructure) |
| R47 | Wider survey zoom | `zoom.range` | [UI and Infrastructure](Cookbook-UI-And-Infrastructure) |
| R48 | Super Game Boy border | `render.letterbox` | [UI and Infrastructure](Cookbook-UI-And-Infrastructure) |
| R52 | One-button field actions | `mod.world:availableFieldActions` | [World and Scripting](Cookbook-World-And-Scripting) |
| R53 | Gen-2-style battle QoL toggles | `battle.caught_marker_visible` + grid navigation | [Battle and Mechanics](Cookbook-Battle-And-Mechanics) |
| R54 | React to real-world steps | `mod.steps` (`steps` permission) | [UI and Infrastructure](Cookbook-UI-And-Infrastructure) |
| R55 | Species / trainer battle theme | `pokemon:patch` + `trainers:patch(battleTheme)` | [Audio](Cookbook-Audio) |
| R56 | Trainer palette and per-party names | `trainers:patch(palette, partyNames)` | [Battle and Mechanics](Cookbook-Battle-And-Mechanics) |

No recipe reaches the total-conversion tier — that is a guided rung
([Tutorial 12](Tutorial-12-Mini-Total-Conversion)), not a copy-paste
snippet, because it coordinates every subsystem at once.
