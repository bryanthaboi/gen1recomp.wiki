return function(mod)
  mod.content.pokemon:register("TUTORIAL_EMBERKIT", {
    id = "TUTORIAL_EMBERKIT", name = "EMBERKIT", dex = 152, types = { "FIRE" },
    baseStats = { hp = 45, attack = 60, defense = 40, speed = 65, special = 50 },
    catchRate = 190, baseExp = 64, growthRate = "MEDIUM_FAST",
    level1Moves = { "TACKLE" }, learnset = { { level = 7, move = "GROWL" } },
    evolutions = {}, frontSize = 5,
    spriteFront = mod.assets:path("assets/emberkit_front.png"),
    spriteBack = mod.assets:path("assets/emberkit_back.png"),
    dexEntry = {
      kind = "TUTORIAL", heightFt = 1, heightIn = 4, weight = 12,
      text = "A friendly original\nexample species.",
    },
  })
  mod.content.icons:register("TUTORIAL_EMBERKIT", {
    image = mod.assets:path("assets/emberkit_icon.png"), frames = 2,
  })
  mod.content.encounters:patch("ROUTE_1", {
    grass = { slots = { __prepend = { { species = "TUTORIAL_EMBERKIT", level = 3 } } } },
  })
end
