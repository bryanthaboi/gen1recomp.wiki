-- From the engine root (with imported Red data):
-- luajit ../pokemon-gen1-recomp-project-wiki/examples/tests/cookbook_integration_test.lua
package.path = "./?.lua;./?/init.lua;" .. package.path
local Sdk = require("tests.modkit").sdk
local Data = require("src.core.Data")
local ItemEffects = require("src.inventory.ItemEffects")
Data:load()
local script = arg[0]:gsub("\\", "/")
local examples = assert(script:match("^(.*)/tests/[^/]+$"), "run using the script path")
local path = examples .. "/cookbook/berry"
local original = {}
for i, id in ipairs(Data.text_pointers.ViridianMart.TEXT_VIRIDIANMART_CLERK.mart) do
  original[i] = id
end
local loaded = Sdk.loadMod(path, { data = Data, root = path:sub(1,1) == "/" and "/" or "." })
local count = 0
local function check(ok, message)
  assert(ok, message)
  count = count + 1
end
check(loaded.mod ~= nil, "the example must actually be discovered")
check(loaded.mod.state == "loaded", "the example must be loaded")
check(#loaded.errors == 0, "no load errors")
local mart = loaded.data.text_pointers.ViridianMart.TEXT_VIRIDIANMART_CLERK.mart
check(#mart == #original + 1, "append adds exactly one shop item")
for i, id in ipairs(original) do check(mart[i] == id, "existing shop item preserved") end
check(mart[#mart] == "MODBERRY", "the shop sells MODBERRY")
local save = { player = { name = "TEST" } }
local mon = { hp = 3, stats = { hp = 20 } }
local result = ItemEffects.use(loaded.data, save, "MODBERRY", mon)
check(result == "consumed" and mon.hp == 13, "injured target heals 10 and consumes item")
mon.hp = 18
result = ItemEffects.use(loaded.data, save, "MODBERRY", mon)
check(result == "consumed" and mon.hp == 20, "healing caps at maximum HP")
result = ItemEffects.use(loaded.data, save, "MODBERRY", mon)
check(result == "failed" and mon.hp == 20, "full-HP target keeps berry")
mon.hp = 0
result = ItemEffects.use(loaded.data, save, "MODBERRY", mon)
check(result == "failed" and mon.hp == 0, "fainted target is not revived")
result = ItemEffects.use(loaded.data, save, "MODBERRY", nil)
check(result == "failed", "missing target is rejected")
local native = { hp = 3, maxHp = 20 }
result = loaded.data.item_effects.MODBERRY_EFFECT.use({ target = native })
check(result == "consumed" and native.hp == 13, "maxHp party record heals")
loaded.release()
print(("PASS: %d cookbook integration checks"):format(count))
