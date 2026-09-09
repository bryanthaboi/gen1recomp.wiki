return function(mod)
  for id, record in mod.content.moves:each() do
    mod.log:info("%s: %s", id, record.name or "(no display name)")
  end
end
