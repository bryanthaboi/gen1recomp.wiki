# Hook reference

Every hook the engine calls, with the arguments a wrapper receives after
`next`, what it must return, and the call site. Read from the
`Runtime.call` sites in `src/`. Wrap with
`mod.hooks:wrap(name, function(next, ...) ... end, priority)`; see
[Concepts: Events and Hooks](Concepts-Events-And-Hooks) for chain order
and error isolation.

A wrapper's contract: call `next(...)` at most once, return the same shape
the vanilla function returns. `next()` with no arguments forwards the
current arguments unchanged.

## Find a hook by task

| You want to change | Look in |
|---|---|
| Battle math, catches, trainer parties, or sprites | [Battle](#battle) |
| Encounters, evolution, or field-move eligibility | [Progression and encounters](#progression-and-encounters) |
| Movement, warps, palette, or time of day | [World](#world) |
| Music, rendering, or an overlay | [Presentation and audio](#presentation-and-audio) |
| Scripts, save flow, menus, or cart link fingerprints | [Scripts, saves, UI, link](#scripts-saves-ui-link) |
| Gold-only mechanics | [Gen 2 (Gold) hooks](#gen-2-gold-hooks) |

**Where code goes:** call `mod.hooks:wrap` in your mod entry file. **Status:**
each hook table is the exact contract. For an ordinary value-returning hook,
call `next`, keep its result, and return that result unless you intentionally
change it. This is not a universal rule: use the documented contract for each
hook, especially `trainer.before_battle`, draw-only hooks, and hooks whose
return is “nothing.”

In a signature such as `ctx = { battle, move }`, `ctx` is a table with those
named fields. Multiple names in a Returns cell mean the wrapper returns those
values in that order. `A | B` means either form is accepted.

**Almost every hook on this page fires on Gold as well as on Red, Blue and
Yellow.** The exceptions are called out where they appear:
`trainer.before_battle`, `battle.menu_auxiliary`,
`battle.caught_marker_visible`, `battle.move_grid_navigation` and
`ui.party.grid_navigation` currently have Gen 1 call sites only. Most of
the rest have an explicit Gen 2 call site beside the Gen 1 one; the
remainder are raised from code both generations share (`music.select`,
`music.volume`, `pokemon.icon`, `screen.render_visible`, `zoom.range`,
`link.fingerprint`, the `core.*`, `input.*` and `render.*` hooks), and 5
are Gold-only because the mechanic is. See
[Gen 2 (Gold) hooks](#gen-2-gold-hooks) at the foot of this page for
those, and for the handful of payloads that gain a key on Gold. A mod that
subscribes to a hook needs no generation branch and no `engine_internals`
permission; see
[Preparing Your Mod for Gen 2](Guide-Preparing-Your-Mod-For-Gen-2) for the
parts of the engine where that stops being true.

## Battle

| Hook | Wrapper receives (after `next`) | Returns | Call site |
|---|---|---|---|
| `battle.accuracy` | `ctx = { battle, ruleset, move, user, target, rng }` | `true` on hit | `src/battle/BattleState.lua` (`accuracyRoll`) |
| `battle.damage` | `ctx = { battle, ruleset, user, target, move, opts, rng }` | `damage, { crit, typeMult }` | `src/battle/BattleState.lua` (`computeDamage`) |
| `battle.crit` | `ctx = { ruleset, attacker, moveId, rng, highCrit }` | `true` on crit | `src/battle/Damage.lua` |
| `battle.turn_order` | `playerBattler, playerMove, enemyBattler, enemyMove, ctx = { rng, invertTie? }` | `true` when the player moves first | `src/battle/BattleState.lua`; also `src/link/LinkBattle.lua` (must stay deterministic across peers) |
| `battle.enemy_action` | `battle` | the enemy action | `src/battle/BattleState.lua` (`enemyAction` — the whole AI choke point) |
| `battle.run` | `ctx = { battle, pSpd, eSpd, attempts, rng }` | `true` on escape | `src/battle/BattleState.lua` (`runRoll`) |
| `catch.rate` | `ball, mon, def, opts = { rng, rateOverride, battle }` | `caught, shakes` | `src/battle/BattleState.lua` (`catchAttempt`) |
| `trainer.party` | `trainerClass, partyIndex, party` | the party list (`{ { species, level }, ... }`) | `src/battle/BattleState.lua` (trainer battle setup) |
| `trainer.before_battle` | `game, context = { trainerClass, partyIndex, mapId, npcId }, continue` | `true` to claim the engagement; anything else starts it now | `src/world/OverworldController.lua` (`prepareTrainerBattle`) — Gen 1 only |
| `exp.gain` | `ctx = { defeatedDef, level, isTrainer, participants, traded, mon }` | the exp number | `src/battle/Experience.lua` |
| `battle.exp_award` | `ctx = { battle, participants, alive, applyShare }` | nothing: award exp via `ctx.applyShare(mon, split, announce)`; `next(ctx)` is the whole vanilla participant/EXP.ALL split | `src/battle/BattleState.lua` (`awardExp`); Gold: `src/battle/gen2/Battle.lua` |
| `battle.catch_exp` | `ctx = { battle }` | `true` to grant exp for a successful catch (vanilla catches never do) | `src/battle/BattleState.lua` (catch path); Gold: `src/battle/gen2/Battle.lua` |
| `battle.low_health_alarm` | `ctx = { on, battle }` | nothing: vanilla starts/stops the siren loop from `ctx.on`; wrap to reshape the toggle | `src/battle/BattleState.lua`; Gold adds `ctx.data` (`src/ui/gen2/BattleState.lua`) |
| `battle.menu_auxiliary` | `game, context = { kind = "wild"\|"trainer" }` | `true` to consume START at a settled player-decision boundary; default `false`, START stays inert | `src/battle/BattleState.lua` (battle menu, gated by `BattleSafety.inspect`) - Gen 1 only |
| `battle.bottom_ui_visible` | `state` | boolean, default `true`; `false` hides the battle text/menu layer. Text boxes pushed above a battle inherit a `false` result | `src/battle/BattleState.lua`; Gold: `src/ui/gen2/BattleState.lua` |
| `battle.status_hud_visible` | `state` | boolean, default `true`; `false` hides the HP/status panels | same sites as `battle.bottom_ui_visible` |
| `battle.caught_marker_visible` | `state` (the battle) | `true` draws a caught Ball marker beside the enemy name; asked only in wild/Safari battles when the species is already owned; default `false` | `src/battle/BattleState.lua` (`caughtMarkerVisible`) - Gen 1 only |
| `battle.move_grid_navigation` | `state` | `true` enables left/right grid movement on the move list (already on in the wide layout); default `false` | `src/battle/BattleState.lua` (`moveGridNavigation`) - Gen 1 only |
| `pokemon.sprite` | `path, ctx = { species, side = "front"\|"back", kind, mon?, trueColor, data }` | image path; may set `ctx.trueColor` | `src/pokemon/Sprites.lua` (battle + menus) |
| `pokemon.icon` | `path, ctx = { species, mon, name?, data, kind = "icon" }` | party-icon image path | `src/pokemon/Sprites.lua` / `PartyMenu` |
| `player.sprite` | `path, ctx = { side = "back"\|"front", kind, demo, battle?, trueColor, data }` | image path; may set `ctx.trueColor` | `src/pokemon/Sprites.lua` (`playerPath`) — battle, intro, trainer card, Hall of Fame |

`pokemon.sprite` / `pokemon.icon` stay live after content freeze — the
way to swap skins mid-session without patching registries. Persist the
choice on the mon (a bag field, `mod.save`, etc.) and read it from
`ctx.mon`:

<!-- snippet: run -->
```lua
mod.hooks:wrap("pokemon.sprite", function(next, path, ctx)
  path = next(path, ctx)
  local skin = ctx.mon and ctx.mon.skin
  if skin then
    ctx.trueColor = true
    return mod.assets:path("skins/" .. ctx.species .. "_" .. skin .. ".png")
  end
  return path
end)
```

`ctx.kind` is `"battle"`, `"summary"`, `"dex"`, `"evolution"`, `"hof"`,
`"trade"`, `"title"`, `"oak"`, or `"credits"`. Battle pics are resolved
when the battler is built; reopen the summary / party menu (or rebuild
the battler) to pick up a mid-fight change.

`player.sprite` is the same seam for the player's *own* trainer art: the
battle back pic (`RedPicBack`), the catch-tutorial old man
(`OldManPicBack`), and the front pic the intro, trainer card and Hall of
Fame share (`RedPicFront`). The vanilla paths come from
[`field.playerPics`](Reference-Registries#field); the hook runs on top of
whatever that resolved to, so the pic can follow save state the registry
cannot see:

<!-- snippet: run -->
```lua
mod.hooks:wrap("player.sprite", function(next, path, ctx)
  path = next(path, ctx)
  if ctx.demo then return path end          -- leave the old man alone
  local outfit = mod.save:get("outfit")
  if not outfit then return path end
  return mod.assets:path(("art/%s_%s.png"):format(outfit, ctx.side))
end)
```

`ctx.kind` is `"battle"`, `"intro"`, `"trainer_card"` or `"hof"`.
`ctx.side` is `"back"` (battle only) or `"front"`; `ctx.demo` is true for
the catch tutorial's old man, and `ctx.battle` is the live battle when
`ctx.kind == "battle"`. The path you return is loaded through the same
pipeline as the vanilla one, so a replacement back pic keeps the SGB
recolor, the fade-to-white on transitions, the transparent-padding
measurement that keeps feet flush on the text-box top, and
`battle_sprite_scales` lookups (register *your* path to rescale it). The
back pic is resolved once, in `BattleState:enter` — a change made
mid-battle shows on the next one.

Example — a global difficulty scaler:

<!-- snippet: run -->
```lua
mod.hooks:wrap("battle.damage", function(next, ctx)
  local dmg, info = next(ctx)
  if not ctx.user.isPlayer then
    dmg = math.floor(dmg * 1.25)
  end
  return dmg, info
end)
```

### Deferring a trainer battle

`trainer.before_battle` is the gate every overworld trainer engagement
passes through — the sight-line walk-up and an A press on a trainer both
reach it (`OverworldState.prepareTrainerBattle`,
`src/world/OverworldController.lua`). It is the one hook on this page
whose wrapper is handed a continuation instead of a value:

<!-- snippet: run -->
```lua
mod.hooks:wrap("trainer.before_battle", function(next, game, context, continue)
  -- context = { trainerClass, partyIndex, mapId, npcId }, data only
  if context.trainerClass ~= "OPP_YOUNGSTER" then return next() end
  continue({ playerPartyIndices = { 1 } })   -- ace-only duel
  return true
end)
```

Return `true` and the engagement is yours: the engine builds no battle
and waits for `continue`. Return anything else — or just call `next` —
and the battle starts immediately, exactly as vanilla. `continue` is
one-shot: the first call wins and returns `true`, every later call
returns `false`, so one engagement can never open two battles.
`continue({ cancel = true })` calls the encounter off instead; on the
sight-line route the engine remembers that refusal against `npcId` and
the player's cell, so the trainer does not re-engage on the tile the
player is standing on.

`options` is the table `BattleState.newTrainer` receives. The one key it
reads today is `playerPartyIndices`: an ordered, dense, duplicate-free
list of `save.party` indices that scopes the fight to part of the party
(`src/battle/BattleState.lua`). A malformed scope is logged and ignored,
and the full party fights.

`context` is data only — ids and indices, no live objects — and `npcId`
is the stable object id
([Map objects and object ids](Concepts-Data-Model#map-objects-and-object-ids)),
so it is also the key to hang per-NPC state off. The hook is cold on a
no-mod boot: with nothing wrapped, the engine skips the path entirely.

## Progression and encounters

| Hook | Wrapper receives | Returns | Call site |
|---|---|---|---|
| `evolution.check` | `game, mon, evo, trigger` | `true` when the evolution fires | `src/pokemon/Evolution.lua` (`pendingFor`) |
| `encounter.roll` | `encDef, ctx = { mapId, terrain, rng }` | an encounter (`{ species, level }`) or `nil` | `src/world/OverworldController.lua` (`rollEncounter`) |
| `encounter.species` | `enc, ctx` | the (possibly rewritten) encounter | `src/world/OverworldController.lua` (after a non-nil roll, before repel filtering) |
| `encounter.fishing` | `rod, mapId, candidates` | an encounter or `nil` | `src/world/OverworldController.lua` (`goFishing`) |
| `fieldmove.eligibility` | `moveId, ctx = { save, data }` | the qualifying party mon, or `nil`; `next(moveId, ctx)` is the vanilla badge-gate + party-moves check, so call it first to keep vanilla answers winning | `src/world/OverworldController.lua` (`partyKnows`); Gold: `src/world/gen2/FieldMoves.lua` (`partyMoveUser`) |

## World

| Hook | Wrapper receives | Returns | Call site |
|---|---|---|---|
| `movement.collision` | `allowed, ctx = { map, mover, dir, fromX, fromY, toX, toY, reason }` | boolean; may rewrite `ctx.reason` | `src/world/Collision.lua` (`canMove`) |
| `movement.speed` | `frames, ctx = { onBike, surfing, player, input, save }` | step duration in frames (≥1) | `src/world/Player.lua` (`tryMove` — running shoes, dash) |
| `warp.destination` | `destMap, x, y, ctx = { warp, lastMap, data }` | `destMap, x, y` | `src/world/Warp.lua` (`destination`) |
| `map.palette` | `name, map, ctx = { tod }` | a palette name | `src/world/OverworldController.lua` |
| `world.tod` | `tod, ctx = { map, mapId, x, y, steps }` | period string (`"DAY"`, `"NIGHT"`, …) | `src/world/OverworldController.lua` (`timeOfDay`) |
| `zoom.range` | `lo, hi, S` | `lo, hi` offset bounds (vanilla `1-S .. S`) | `src/render/Zoom.lua` (`offsetRange`) |

Example — hold B to run (bike speed while on foot):

<!-- snippet: run -->
```lua
mod.hooks:wrap("movement.speed", function(next, frames, ctx)
  frames = next(frames, ctx)
  if not ctx.onBike and ctx.input and ctx.input:isDown("b") then
    return math.max(1, math.floor(frames / 2))
  end
  return frames
end)
```

Example — allow one extra survey-out step beyond vanilla:

<!-- snippet: run -->
```lua
mod.hooks:wrap("zoom.range", function(next, lo, hi, S)
  lo, hi = next(lo, hi, S)
  return lo - 1, hi
end)
```

## Presentation and audio

| Hook | Wrapper receives | Returns | Call site |
|---|---|---|---|
| `music.select` | `song, ctx = { reason, mapId, mapSong, onBike, surfing, kind, battleKind, trainerId }` | a song id | `src/core/Music.lua` (`selectSong` — every song choice passes through) |
| `music.volume` | `vol, ctx = { song, mapSong, mapId, x, y, tod, onBike, surfing, fading, optionScale }` | absolute source volume (0..) | `src/core/Music.lua` (`applyVolume` — also re-applied every frame while wrapped) |
| `transition.style` | `ctx = { trainer, stronger, dungeon, game }` | a `transitions` registry id | `src/render/BattleTransition.lua` (an unknown style falls back to vanilla) |
| `render.zones` | `game, zones` | the zones list | `src/core/Game.lua` (palette-zone pass before the blit) |
| `render.letterbox` | `ctx = { ww, wh, pw, ph, ox, oy, vpw, vph, scale, dpiX, dpiY, worldActive }` | nothing (draw-only) | `src/render/Renderer.lua` (`endFrame` — after the letterbox clear, before the game blit) |
| `render.hud` | `game, viewport = { width, height, gameX, gameY, gameWidth, gameHeight, scale, dpiX, dpiY }` | nothing (draw-only); window space, after the finished frame, before touch controls | `src/core/Game.lua` / `src/core/Game2.lua` |
| `render.compose` | `renderer, ctx` | `true` without calling `next` owns the whole window; `next` runs the normal composite to decorate around | `src/render/Renderer.lua` (`endFrame`); Gold: `src/core/Game2.lua` |
| `render.output_enabled` | (no arguments) | `true` only while output ownership is needed; default `false` | `src/render/Renderer.lua`; Gold: `src/core/Game2.lua` |
| `render.output` | `ctx = { canvas, width, height, gameX, gameY, gameWidth, gameHeight, scale, dpiX, dpiY, generation }` | `true` takes over the window; `next(ctx)` keeps normal presentation | `src/render/Renderer.lua`; Gold: `src/core/Game2.lua` |
| `screen.render_visible` | `state` | boolean, default `true`; `false` omits the state from drawing, opacity selection and palette-zone ownership while it keeps update and input. Pure predicate: may be asked more than once per frame | `src/core/StateStack.lua` |
| `battle.overlay` | `battle` | nothing (draw-only) | `src/battle/BattleState.lua` (`draw` — after HUDs/flash) |

`render.compose`'s `ctx` carries the finished `worldCanvas` and `uiCanvas`
with their SGB `zones` / `worldZones`, `worldActive`, the frame metrics
(`ww`, `wh`, `pw`, `ph`, `ox`, `oy`, `vpw`, `vph`, `scale`, `Sx`, `Sy`,
`dpiX`, `dpiY`), `renderer:blitCanvas(...)` for a palette-correct blit of
either canvas into an arbitrary rect, and the `secondScreen` bridge
(`available()` / `push(imageData, w, h)` / `pollTouch()` / `setEnabled`)
for a second physical display. `render.output_enabled` / `render.output`
are the later seam for mods that want the engine's normal single composite
rather than its separate layers: they run after registered present
pipelines and before GBCFX, `render.hud` and touch controls, and
`render.compose` takes precedence when it owns the frame. Enabling the
seam costs a full-window canvas for that frame; with no subscriber the
presentation path is unchanged.

Example — fade town music as you approach the edge:

<!-- snippet: run -->
```lua
mod.hooks:wrap("music.volume", function(next, vol, ctx)
  vol = next(vol, ctx)
  if not (ctx.x and ctx.mapId) then return vol end
  -- toy: quieter when standing near the north edge
  if ctx.y and ctx.y <= 2 then return vol * 0.4 end
  return vol
end)
```

Example — draw an SGB-style border in the letterbox bars:

<!-- snippet: run -->
```lua
local border
mod.events:on("game.ready", function()
  border = love.graphics.newImage(mod.assets:path("assets/sgb_border.png"))
end)
mod.hooks:wrap("render.letterbox", function(next, ctx)
  next(ctx)
  if border then
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(border, 0, 0, 0, ctx.ww / border:getWidth(),
                       ctx.wh / border:getHeight())
  end
end)
```

Example — shiny sparkle over the wild battler:

<!-- snippet: run -->
```lua
local Stats = require("src.pokemon.Stats")  -- supported require
mod.hooks:wrap("battle.overlay", function(next, battle)
  next(battle)
  local mon = battle.enemy and battle.enemy.mon
  if mon and Stats.isShiny(mon.dvs) then
    -- draw your sparkle at the enemy HUD / pic anchor
  end
end)
```

## Scripts, saves, UI, link

| Hook | Wrapper receives | Returns | Call site |
|---|---|---|---|
| `script.command` | `ctx, name, args` | the command's jump result (`nil`, a label, `"end"`) | `src/script/ScriptRunner.lua` (every script row) |
| `save.new_game` | `save` | the save table | `src/core/SaveData.lua` (New Game skeleton) |
| `save.write` | `game` | `false` vetoes the progress write before world state is captured or any bytes reach disk | `src/core/Game.lua` / `src/core/Game2.lua` |
| `ui.start_menu.items` | `game, items` | the items list | `src/ui/StartMenu.lua` |
| `ui.title_menu.items` | `game, items` | the items list; the safe place for a tool to offer a fresh-session action before gameplay begins | `src/ui/TitleState.lua` |
| `ui.party.submenu` | `game, items, mon, ctx = { battle, overworld }` | the items list | `src/ui/PartyMenu.lua` |
| `ui.party.grid_navigation` | `partyMenu` | `true` enables grid movement in the battle party menu; default `false` | `src/ui/PartyMenu.lua` (`gridNavigation`) - Gen 1 only |
| `ui.options.rows` | `game, rows` | the rows list | `src/ui/OptionsMenu.lua` |
| `ui.pc.items` | `game, items` | the items list | `src/world/OverworldController.lua` (the PC menu) |
| `ui.list_menu` | `opts, ctx = { game, title, kind, itemCount }` | opts table (`wrap`, `pageJump`, `keyRepeat`, `repeatDelay`, `repeatRate`) | `src/ui/ListMenu.lua` (`new` — bag uses `kind = "bag"`) |
| `ui.naming.grid` | `grid, ctx = { lower, title, maxLen, game }` | letter-grid rows (keep an `"ED"` cell and a case-switch row) | `src/ui/NamingScreen.lua` |
| `intro.oak_speech.build` | `steps, speech` | the steps list | `src/ui/OakSpeech.lua` (`buildSteps`) |
| `link.fingerprint` | `data, mods` | the digest string | `src/link/Fingerprint.lua` (`compute`; low-level cart protocol, not loose-mod approval) |

The four `ui.*` list hooks and `intro.oak_speech.build` type-check the
result: return anything but a table and the vanilla list is kept with a
logged error. Insert with the `mod.ui` helpers rather than raw
`table.insert` when position matters:

<!-- snippet: run -->
```lua
mod.hooks:wrap("ui.start_menu.items", function(next, game, items)
  mod.ui.insertBefore(items, "QUIT", {
    label = "QUESTS",
    onSelect = function() mod.ui.push(game, "QuestLog") end,
  })
  return next(game, items)
end)
```

Example — bag wrap + hold-to-scroll + page jump:

<!-- snippet: run -->
```lua
mod.hooks:wrap("ui.list_menu", function(next, opts, ctx)
  opts = next(opts, ctx) or opts
  if ctx.kind == "bag" then
    opts.wrap, opts.pageJump, opts.keyRepeat = true, true, true
  end
  return opts
end)
```

Example — add digits to the naming grid:

<!-- snippet: run -->
```lua
mod.hooks:wrap("ui.naming.grid", function(next, grid, ctx)
  grid = next(grid, ctx)
  local out = {}
  for i, row in ipairs(grid) do out[i] = row end
  out[4] = { "0", "1", "2", "3", "4", "5", "6", "7", "8" }
  return out
end)
```

Entries are `{ label, onSelect }`; anchors are stable labels
(`"POKéDEX"`, `"OPTION"`, `"QUIT"`, ...), and a missing anchor appends.

### Oak speech steps

`intro.oak_speech.build` reshapes the NEW GAME naming sequence without
replacing the whole screen. Call `next(steps, speech)` first, then
insert against stable step ids with `mod.ui.insertStepBefore` /
`insertStepAfter` / `removeStep`:

| Vanilla id | Kind | What it does |
|---|---|---|
| `oak_welcome` | `say` | Oak fades in + welcome text |
| `demo_mon` | `demo` | flipped demo species wipe + cry + text |
| `world_spiel` | `say` | pets / fights / profession |
| `ask_player_name` | `say` | "First, what is your name?" over the player pic |
| `name_player` | `name` | naming screen → `save.player.name` |
| `ask_rival_name` | `say` | rival intro over the rival pic |
| `name_rival` | `name` | naming screen → `save.player.rival` |
| `legend` | `say` | "your very own POKéMON legend..." |
| `shrink` | `shrink` | shrink-away into the overworld sprite |

Step kinds a mod may add: `say`, `demo`, `name`, `choice`, `yesno`,
`pic`, `shrink`, `fn`. Pics accept `"oak"` / `"rival"` / `"player"`, a
species id, or `{ type = "trainer"|"pokemon"|"player"|"image"|"sprite",
... }`. A `saveKey` on `choice` / `yesno` / `name` is mirrored onto
`speech.answers` and fired through
[`intro.oak_speech.answered`](Reference-Events).

<!-- snippet: run -->
```lua
mod.hooks:wrap("intro.oak_speech.build", function(next, steps, speech)
  steps = next(steps, speech)
  mod.ui.insertStepAfter(steps, "oak_welcome", {
    id = "my_quiz",
    kind = "choice",
    pic = "oak",
    saveKey = "starter_bias",
    text = "Pick a type.",
    choices = { "FIRE", "WATER", "GRASS" },
  })
  return steps
end)

mod.events:on("intro.oak_speech.answered", function(ev)
  if ev.saveKey then mod.save:set(ev.saveKey, ev.value) end
end)
```

Worked example: `mods/examples/example_silly_oak`. To replace the whole
speech instead, point `field.boot.screens.newGame` at your own screen
([Tutorial 12](Tutorial-12-Mini-Total-Conversion)).

## Engine, input and process lifecycle

Tool and platform-bridge seams. All of them are generation-agnostic.

| Hook | Wrapper receives | Returns | Call site |
|---|---|---|---|
| `input.step` | `game, dt` | nothing; runs immediately before queued button edges are promoted, so input added here is visible during that same fixed step. Must call `next(game, dt)` | `src/core/Game.lua` / `src/core/Game2.lua` |
| `input.pointer` | `game, ev = { phase, source, id, x, y, dx, dy, pressure, button }` | `true` without calling `next` consumes the event | `src/core/Game.lua` / `src/core/Game2.lua` |
| `core.logic_speed` | `game` | a `GameSpeed.LEVELS` multiplier for this frame; `next(game)` resolves the per-category GAME SPEED option. The result is clamped, and link play's 1X lock plus the `--speed` run argument stay unconditional and invisible to subscribers | `src/core/Game.lua` (`logicSpeed`, once per frame) |
| `core.update` | `game, dt` | nothing; vanilla is `game:update(dt)`. Skip `next` to pause the simulation for a frame, and poll before/after it regardless | `src/core/PlatformHooks.lua` (from `love.update`) |
| `core.quit_to_launcher` | (no arguments) | `next()` is the engine's own return-to-launcher decision; return `false` without calling `next` to let the process really quit | `src/core/PlatformHooks.lua` (from `love.quit`) |

`input.pointer` delivers uncaptured gameplay pointer events, touches and
real mouse alike, in LÖVE window units (the same space `render.hud`'s
viewport uses). `phase` is `"pressed"`, `"moved"`, `"released"` or
`"cancelled"`; `source` is `"touch"` or `"mouse"`; `id` is the LÖVE touch
id or `"mouse"`. The on-screen touch controls keep first refusal: a
pointer that begins on a virtual control belongs to the pad for its whole
lifecycle and never reaches the hook. Focus or visibility loss delivers a
`"cancelled"` for every pointer the hook saw pressed but not yet released.

## Gen 2 (Gold) hooks

Five hooks exist only on Gold, because the mechanic behind each one does. They
are ordinary hooks: same `mod.hooks:wrap` call, same `next` contract. A wrapper
registered on a Red boot simply never fires.

| Hook | Wrapper receives (after `next`) | Returns | Call site |
|---|---|---|---|
| `shiny.roll` | `ctx = { dvs, species, def, level }` | `true` when the mon is shiny | `src/battle/gen2/Mon.lua` |
| `gender.roll` | `ctx = { def, dvs, ratio, species, level }` | `"male"` / `"female"` / `"genderless"` | `src/battle/gen2/Mon.lua` |
| `held_item.trigger` | `ctx = { battle, mon, item, def, effect, parameter, trigger }` | `effect, parameter` | `src/battle/gen2/Battle.lua` |
| `breeding.compatibility` | `ctx = { data, mon1, mon2, dayCare }` | `0`-`255` compatibility | `src/core/gen2/Breeding.lua` |
| `phone.contact_list` | `save, list` | the contact list | `src/core/gen2/Phone.lua` |

Each one is clamped after the wrapper returns, so a wrapper cannot put the game
into a state the cart could not reach:

- `shiny.roll` is coerced to a boolean, and `gender.roll` falls back to the
  vanilla roll if the wrapper returns anything that is not one of the three
  genders.
- `held_item.trigger` must return a string effect or the item does nothing;
  `parameter` falls back to the vanilla value when it is not a number.
- `breeding.compatibility` is floored and clamped to `0`-`255`.
- `phone.contact_list` must return a table of exactly `Phone.CONTACT_LIST_SIZE`
  entries, and every slot is checked against the known contacts, or the vanilla
  list is used instead.

`trigger` on `held_item.trigger` names the moment the item is being consulted
(`"check"` is the default). `dayCare` on `breeding.compatibility` is true when
the question comes from the Day-Care pair rather than a speculative check.

### Payload differences on Gold

Four shared hooks carry an extra key on Gold. In each case the Gen 1 keys are
unchanged and the Gold key is *added* beside them, so a wrapper written for Gen
1 keeps working and a Gold-only refinement is a field test rather than a second
subscription.

| Hook | What Gold adds |
|---|---|
| `encounter.species` | `ctx.daytime`, `ctx.environment`, `ctx.kind` (`"wild"` / `"contest"` / `"script"` / `"sweet_scent"`), `ctx.tables`, `ctx.data` |
| `pokemon.sprite` | `ctx.letter` (Unown) and `ctx.shiny` |
| `battle.low_health_alarm` | `ctx.data`, because Gold's battle screen has no `.data` field |
| `evolution.check` | `data` in argument 1 where Gen 1 passes `game`; arguments 2-4 (`mon`, `row`, `trigger`) are unchanged |

`battle.low_health_alarm` is the one worth care: a Gen 1 wrapper that reached
through `ctx.battle.data` instead of calling `next` gets nil on Gold. Call
`next` and read `ctx.data`.

### Gen 1 only hooks

Beside `trainer.before_battle`, four QoL seams currently have Gen 1 call
sites only: `battle.menu_auxiliary`, `battle.caught_marker_visible`,
`battle.move_grid_navigation` and `ui.party.grid_navigation`. A wrapper
registered on a Gold boot simply never fires.

`trainer.before_battle` is raised from `OverworldState.prepareTrainerBattle`
(`src/world/OverworldController.lua`), which is the Gen 1 overworld's own
trainer path. Gold engages a trainer through its script VM instead
(`World:startTrainerScript` into `World:startScriptedBattle`,
`src/world/gen2/World.lua`), so a wrapper registered on a Gold boot never
fires and nothing there can be deferred or cancelled. The seam that does
fire on both is the [`world.trainer_engaged`](Reference-Events#world)
event, notification rather than control: Gen 1's three payload keys are
unchanged on Gold, which adds `trainerEvent` (the beaten-flag the trainer
struct carries) and `sight` (distance and direction when the eyesight
test engaged).

### Hooks whose Gold screen is a different screen

Three `ui.*` hooks keep their name across both generations but are raised over
a different menu, because the menu itself differs:

- `ui.pc.items` is the WHICH-PC list on Gen 1 and Bill's PC's own rows on Gold.
- `ui.start_menu.items` and `ui.options.rows` are raised over Gold's own
  `src/ui/gen2/StartMenu.lua` and `OptionsMenu.lua`, whose row sets are not the
  Gen 1 ones. Add rows by value rather than by index.
- The new-game speech keeps Gen 1's four `intro.oak_speech.*` names and payload
  keys even though Gold's scene is Elm's, because it is the same moment: the
  intro asking for the answers a save is built from.
