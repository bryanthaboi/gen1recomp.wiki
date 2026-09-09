return function(mod)
  mod.content.music:register("Music_TutorialTown", {
    file = mod.assets:path("assets/town.wav"),
  })
  mod.content.map_songs:override("PALLET_TOWN", "Music_TutorialTown")
end
