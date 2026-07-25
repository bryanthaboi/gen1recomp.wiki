# Cookbook — battle and mechanics

Hook contracts: [Reference: Hooks](Reference-Hooks); worked path:
[Tutorial 10](Tutorial-10-New-Mechanic).

## R19 — Add a custom AI brain

<!-- snippet: run -->
```lua
mod.content.trainers:patch("OPP_BROCK", {
  brain = function(battle)
    -- always pick the enemy's first usable move
    for _, mv in ipairs(battle.enemy.curMoves) do
      if mv.pp > 0 then return mv end
    end
  end,
})
```

Checkpoint: Brock picks moves your way; a `nil` return falls back to
Struggle handling. A brain supersedes the class action and move scoring
entirely (`src/battle/BattleState.lua` `vanillaEnemyAction`). Reusable
brains live in the `ai_classes` registry (`kind = "brain"`), named from
a trainer's `aiClass`; the `battle.enemy_action` hook intercepts every
trainer at once.

## R27 — React to a battle event

<!-- snippet: run -->
```lua
mod.events:on("battle.move_used", function(ev)
  mod.log:info("%s used %s", ev.user.name, ev.move.name)
end)
```

Checkpoint: a log line per move. The full battle event set —
`battle.started`, `battle.turn_started`/`turn_ended`,
`battle.damage_dealt`, `battle.fainted`, `pokemon.caught`, ... — is in
[Reference: Events](Reference-Events).

## R28 — Wrap the damage hook

<!-- snippet: run -->
```lua
mod.hooks:wrap("battle.damage", function(next, ctx)
  local dmg, info = next(ctx)
  if not ctx.user.isPlayer then dmg = math.floor(dmg * 12 / 10) end
  return dmg, info
end)
```

Checkpoint: enemy hits land 20% harder; with the mod disabled the chain
is empty and numbers are vanilla. Return both values — the second is
`{ crit, typeMult }`.

## R29 — Add a status condition

<!-- snippet: run -->
```lua
mod.content.statuses:register("CURSE", {
  label = "CURSE", hudLabel = "CRS",
  residual = function(battler)
    local mon = battler.mon
    mon.hp = math.max(0, mon.hp - math.max(1, math.floor(mon.stats.hp / 16)))
    return { ("%s's\nhurt by the curse!"):format(battler.name) }
  end,
  catchBonus = 12, cureOnSwitch = true,
})
```

Checkpoint: a move effect calling `ctx.inflict(ctx.target, "CURSE")`
ticks residual damage each turn and shows CRS on the HUD. One record
feeds the HUD, the catch math, and the turn loop
(`src/battle/Status.lua`).

## R30 — Add a type + chart row

<!-- snippet: run -->
```lua
mod.content.type_chart:register("FAIRY", { category = "special" })
mod.content.type_chart:register("FAIRY>DRAGON", { multiplier = 20 })
```

Checkpoint: FAIRY hits Dragons super-effectively. `multiplier` is base
10; bare ids are types (mind `PSYCHIC_TYPE`), `"A>B"` ids are matchup
rows — one registry holds both.

## R36 - Scale a battle sprite

<!-- snippet: run -->
```lua
-- MEW's back pic renders 1.5x; its front pic is untouched
mod.content.pokemon:patch("MEW", { battleScaleBack = 1.5 })

-- or target one image by path (beats the species scale for that pic)
mod.content.battle_sprite_scales:register("abra_back", {
  path = "assets/generated/battle/back/abrab.png",
  scale = 1.5,
})
```

Checkpoint: the rescaled pic draws bigger with its feet still flush on
the ground line. Defaults are 1x front / 2x back, exactly the Game Boy
layout; `battleScaleFront` scales the enemy pic, `battleScaleBack` the
player pic, both `0.25 .. 4.0`. The image-level registry is the only way
to reach non-species pics such as the player's trainer back sprite.
Anchoring and the send-out grow are handled for you
(`src/battle/BattleState.lua` `resolveBattleScale`, `frontPlacement`,
`backPlacement`).
