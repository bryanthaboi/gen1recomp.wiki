# Cookbook — species and moves

These recipes add or extend creature and move records. New content also needs a way for the player to obtain or use it.

**Setup:** a working mod from [Getting Started](Getting-Started). Examples
target **Red/local single-player** unless a recipe explicitly says otherwise.
Use [Modding Basics](Modding-Basics) for syntax and [Glossary](Glossary) for
unfamiliar terms. Save and restart after content edits. A validation pass and
an in-game checkpoint are different checks.

**Where code goes:** insert Lua fragments inside your existing
`return function(mod) ... end` in `main.lua`. A complete-file label or named
other file overrides that default. Do not paste a second entry function
inside the first. Read the recipe's requirements before copying its code.
For output, use [Read log output](Troubleshooting#read-log-output); for IDs,
use [Find internal IDs](Troubleshooting#find-internal-ids).

Record shapes: [Concepts: Data Model](Concepts-Data-Model) and
[Reference: Registries](Reference-Registries). Worked paths:
[Tutorial 03](Tutorial-03-New-Species),
[Tutorial 05](Tutorial-05-New-Move).

<a id="r11"></a>

## R11 — Add a new move (existing effect)

**Basic Lua. Before you paste:** A Red Rattata below level 15 that can gain a level. This defines the move and adds one learnset entry. Existing level-15-or-higher Pokemon do not replay an earlier level-up.

[Complete walkthrough / required concept](Tutorial-05-New-Move).

**Insert in `main.lua` inside the entry function (unless a filename is shown).**

<!-- snippet: run -->
```lua
mod.content.moves:register("MODSTRIKE", {
  id = "MODSTRIKE", name = "MODSTRIKE",
  type = "NORMAL", category = "physical",
  power = 70, accuracy = 100, pp = 15,
  effect = "NO_ADDITIONAL_EFFECT",
})
mod.content.pokemon:patch("RATTATA", {
  learnset = { __append = { { level = 15, move = "MODSTRIKE" } } },
})
```

Checkpoint: Rattata learns MODSTRIKE at 15 and it deals plain damage.
Browse effect ids with `mod.content.move_effects:each()`.

<a id="r12"></a>

## R12 — Add a custom move effect

**Callbacks. Before you paste:** Register a move that uses `MODDRAIN_EFFECT`; this effect alone is not a learnable move. The one-in-three check is random, so test several uses.

[Complete walkthrough / required concept](Tutorial-05-New-Move).

**Insert in `main.lua` inside the entry function (unless a filename is shown).**

<!-- snippet: run -->
```lua
mod.content.move_effects:register("MODDRAIN_EFFECT", {
  kind = "secondary",
  run = function(ctx)
    if ctx.rng(0, 255) < 85 then
      ctx.changeStage(ctx.target, "speed", -1)
    end
  end,
})
```

Checkpoint: a move with `effect = "MODDRAIN_EFFECT"` drops speed about a
third of the time. The `ctx` facade (`say`, `anim`, `damage`, `inflict`,
`changeStage`, `rng`) is the supported surface
(`src/battle/EffectRegistry.lua`).

<a id="r13"></a>

## R13 — Add a new species

**Basic Lua + assets. Before you paste:** Supply original `assets/front.png` and `assets/back.png`, with the dimensions described in Art Pipeline. To encounter the new species, also follow Tutorial03's encounter step.

[Complete walkthrough / required concept](Tutorial-03-New-Species).

**Insert in `main.lua` inside the entry function (unless a filename is shown).**

<!-- snippet: run -->
```lua
mod.content.pokemon:register("MODMON", {
  id = "MODMON", name = "MODMON", dex = 152, types = { "NORMAL" },
  baseStats = { hp = 60, attack = 70, defense = 55, speed = 90, special = 65 },
  catchRate = 120, baseExp = 100, growthRate = "MEDIUM_FAST",
  level1Moves = { "TACKLE" }, learnset = {}, evolutions = {},
  spriteFront = mod.assets:path("assets/front.png"),
  spriteBack = mod.assets:path("assets/back.png"),
  frontSize = 5,
})
```

Checkpoint: `modkit validate` passes; the mon battles and the dex counts
152. Full field list and the catchable checkpoint:
[Tutorial 03](Tutorial-03-New-Species).

<a id="r14"></a>

## R14 — Give a species a party icon

**Basic Lua + assets. Before you paste:** MODMON must already exist (R13). Put its original icon at `assets/icon.png`; open the party menu with MODMON in your party.

[Complete walkthrough / required concept](Tutorial-03-New-Species).

**Insert in `main.lua` inside the entry function (unless a filename is shown).**

<!-- snippet: run -->
```lua
mod.content.icons:register("MODMON", {
  image = mod.assets:path("assets/icon.png"),
})
```

Checkpoint: the party menu shows the icon. The registry is keyed by
species id — a species past dex 151 gets an icon without touching any
list.

<a id="r15"></a>

## R15 — Give a species a cry

**Basic Lua + audio. Before you paste:** For the first alternative, MODMON and `assets/cry.wav` must exist. The second alternative retunes PIKACHU instead; choose the one you intend to change.

[Complete walkthrough / required concept](Guide-Audio-Authoring).

**Insert in `main.lua` inside the entry function (unless a filename is shown).**

<!-- snippet: run -->
```lua
mod.content.cries:register("MODMON", { file = mod.assets:path("assets/cry.wav") })
-- or derive from a vanilla cry:
mod.content.cries:patch("PIKACHU", { pitch = 200 })
```

Checkpoint: the cry plays on send-out and in the dex. Def shapes: a
file, a `{ base, pitch, length }` derivation, or a chip program.

<a id="r16"></a>

## R16 — Add a growth curve

**Functions. Before you paste:** Assign `growthRate = "ERRATIC"` to a registered species before testing. The formula here is a simple cubic example, not a recreation of a later game's similarly named curve.

[Complete walkthrough / required concept](Concepts-Data-Model).

**Insert in `main.lua` inside the entry function (unless a filename is shown).**

<!-- snippet: run -->
```lua
mod.content.growth_rates:register("ERRATIC", {
  expForLevel = function(level) return level * level * level end,
})
```

Checkpoint: a species with `growthRate = "ERRATIC"` levels on your
curve. The curve must strictly increase — validation calls it at levels
1 and 2 and rejects a flat one.

<a id="r17"></a>

## R17 — Add an evolution method

**Advanced outline. Before you paste:** You must define MODMON, MODMON2, and how friendship is maintained before this outline can produce an evolution. It does not implement a friendship system by itself.

[Complete walkthrough / required concept](Reference-Registries).

**Outline / alternative — read the requirements above; this is not a complete mod.**

<!-- snippet: illustrative -->
```lua
mod.content.evolution_methods:register("FRIENDSHIP", {
  check = function(game, mon, evo, trigger)
    return trigger.kind == "levelup" and (mon.friendship or 0) >= 220
  end,
})
mod.content.pokemon:patch("MODMON", {
  evolutions = { { method = "FRIENDSHIP", species = "MODMON2" } },
})
```

Checkpoint: the evolution fires when `check` returns true (vanilla
methods: `LEVEL`, `ITEM`, `TRADE` — `src/pokemon/Evolution.lua`). The
`evolution.check` hook wraps every check if you need to intercept
globally.
