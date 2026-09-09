return function(mod)
  mod.content.maps:patch("PALLET_TOWN", {
    objects = {
      __append = {
        {
          index = 90, x = 8, y = 7, sprite = "SPRITE_BEAUTY",
          movement = "STAY", range = "NONE", text = "TEXT_TUTORIAL_WORLD",
          name = "TUTORIAL_WORLD_NPC",
        },
      },
    },
  })

  mod.content.map_scripts:register("PALLET_TOWN", {
    talk = {
      TEXT_TUTORIAL_WORLD = {
        { "face_player" },
        { "show_text", "Welcome to the\nTutorial World!" },
      },
    },
  })
end
