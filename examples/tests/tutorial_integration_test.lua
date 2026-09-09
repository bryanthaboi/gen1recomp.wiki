-- Run one named check from the engine checkout, for example:
-- luajit ../pokemon-gen1-recomp-project-wiki/examples/tests/tutorial_integration_test.lua world
package.path = "./?.lua;./?/init.lua;" .. package.path

local T = require("tests.modkit")
local Data = require("src.core.Data")
local MapScripts = require("src.script.MapScripts")
local ScriptRunner = require("src.script.ScriptRunner")
local Bag = require("src.inventory.Bag")
local SaveSerializer = require("src.core.SaveSerializer")
local Map = require("src.world.Map")
local wiki = "../pokemon-gen1-recomp-project-wiki/examples/"

local function load(name)
  Data:load()
  require("data.scripts.init")
  local run = T.sdk.loadMod(wiki .. name .. "/finished", { data = Data })
  T.check(run.mod ~= nil, name .. " was discovered by the loader")
  T.eq(#run.errors, 0, name .. " loads cleanly")
  return run
end

local function newGame()
  local game = {
    data = Data,
    save = { flags = {}, inventory = {}, modData = {}, player = { name = "RED" } },
    stack = { states = {} },
  }
  function game.stack:push(state) self.states[#self.states + 1] = state end
  function game.stack:pop() return table.remove(self.states) end
  return game
end

local function runTalk(game, mapId, textId)
  local rows = MapScripts.talkScript(mapId, textId)
  T.check(rows ~= nil, mapId .. "." .. textId .. " resolves through compose")
  local overworld = { map = { id = mapId, def = { label = Data.maps[mapId].label } } }
  local runner = ScriptRunner.new(game, overworld)
  runner:run(rows, { source = MapScripts.talkSource(mapId, textId) })
  for _ = 1, 100 do
    if not runner:isRunning() then break end
    local state = game.stack:pop()
    if state and state.onDone then state.onDone() else runner:update() end
  end
  T.check(not runner:isRunning(), textId .. " completes")
end

if arg[1] == "shop" then
  local shop = load("tutorial-04")
  local mart = Data.text_pointers.ViridianMart.TEXT_VIRIDIANMART_CLERK.mart
  local found = {}
  for _, id in ipairs(mart) do found[id] = true end
  T.check(found.MODBERRY and found.MODBALL,
    "Tutorial 04's nested __append keeps both newly stocked items")
  shop.release()
  T.finish("wiki tutorial shop integration")
elseif arg[1] == "world" then
  local world = load("tutorial-08")
  local route = Data.maps.TUTORIAL_ROUTE
  T.eq(Data.maps.PALLET_TOWN.connections.east.map, "TUTORIAL_ROUTE",
    "Pallet Town connects to the tutorial route")
  T.eq(Data.maps.PALLET_TOWN.connections.east.offset, 2,
    "Pallet's east seam maps y13 to the route's y9 without clamping")
  T.eq(route.connections.west.map, "PALLET_TOWN", "the route connects back")
  T.eq(route.connections.west.offset, -2,
    "the route's west seam maps y9 back to Pallet y13")
  T.eq(#Data.encounters.TUTORIAL_ROUTE.grass.slots, 10, "the route has ten slots")
  T.eq(route.objects[1].item, "NUGGET", "the test route contains the quest NUGGET")
  local routeMap = Map.new(route, Data.tilesets.OVERWORLD)
  local palletMap = Map.new(Data.maps.PALLET_TOWN, Data.tilesets.OVERWORLD)
  local function reaches(map, sx, sy, tx, ty)
    local queue, head = { { sx, sy } }, 1
    local seen = { [sx .. "," .. sy] = true }
    while queue[head] do
      local cell = queue[head]
      head = head + 1
      if cell[1] == tx and cell[2] == ty then return true end
      for _, delta in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
        local x, y = cell[1] + delta[1], cell[2] + delta[2]
        local key = x .. "," .. y
        if not seen[key] and map:inBounds(x, y) and map:isWalkableCell(x, y) then
          seen[key] = true
          queue[#queue + 1] = { x, y }
        end
      end
    end
    return false
  end
  T.check(reaches(palletMap, 8, 7, 19, 13),
    "a walkable path connects the Pallet NPC to the east exit at y13")
  T.check(palletMap:isWalkableCell(19, 13) and routeMap:isWalkableCell(0, 9),
    "the reciprocal seam landing cells are walkable")
  T.check(routeMap:isWalkableCell(0, 0) and routeMap:isWalkableCell(11, 9),
    "the route's west entry and east exit cells are walkable")
  T.check(routeMap:isGrassCell(2, 2), "the authored grass block is real grass")
  local game = newGame()
  runTalk(game, "PALLET_TOWN", "TEXT_TUTORIAL_QUEST")
  T.check(game.save.modData.tutorial_world.stage,
    "accepting the quest writes private tutorial_world state")
  T.check(Bag.add(game.save, route.objects[1].item, 1, Data),
    "the map object's NUGGET can enter the bag")
  runTalk(game, "PALLET_TOWN", "TEXT_TUTORIAL_QUEST")
  T.check(game.save.modData.tutorial_world.done,
    "handing in the NUGGET records private completion")
  T.eq(game.save.inventory.NUGGET, nil, "handing in the NUGGET consumes it")
  local restored = SaveSerializer.decode(SaveSerializer.encode(game.save))
  T.check(restored.modData.tutorial_world.done,
    "private completion survives a save serialization round trip")
  world.release()
  T.finish("wiki tutorial world integration")
elseif arg[1] == "ui" then
  local world = load("tutorial-11")
  local rows = MapScripts.talkScript("PALLET_TOWN", "TEXT_TUTORIAL_QUEST")
  T.eq(rows[1][1], "push_screen", "the quest opens its quest-log screen")
  local questObjects = 0
  for _, object in ipairs(Data.maps.PALLET_TOWN.objects) do
    if object.name == "TUTORIAL_QUEST_GIVER" then questObjects = questObjects + 1 end
  end
  T.eq(questObjects, 1, "Tutorial 11 retains one quest giver")
  local Runtime = require("src.mods.Runtime")
  local menu = Runtime.call("ui.start_menu.items", function(_, rows) return rows end,
    { data = Data }, { { label = "OPTION" }, { label = "SAVE" } })
  T.eq(menu[1].label, "QUESTS", "the start menu exposes the quest-log UI")
  T.check(Data.screens.TutorialQuestLog ~= nil, "the quest-log factory is registered")
  world.release()
  T.finish("wiki tutorial UI integration")
elseif arg[1] == "mechanic" then
  local mechanic = load("tutorial-10")
  local Pokemon = require("src.pokemon.Pokemon")
  local abra = Pokemon.new(Data, "ABRA", 5)
  local knowsCurse = false
  for _, move in ipairs(abra.moves) do
    if move.id == "TUTORIAL_CURSE_MOVE" then knowsCurse = true end
  end
  T.check(knowsCurse, "the gifted level-5 Abra can use CURSE immediately")
  local effect = Data.move_effects.TUTORIAL_CURSE_EFFECT
  T.eq(effect.kind, "primary", "a zero-power move uses the primary effect pipeline")
  T.check(effect.accuracyChecked, "CURSE uses the move's normal accuracy check")
  local target = {
    name = "RATTATA", isPlayer = false, curTypes = { "NORMAL" },
    mon = { hp = 32, stats = { hp = 32 } },
  }
  local StatusRegistry = require("src.battle.StatusRegistry")
  local messages = effect.run({
    target = target,
    inflict = function(who, status)
      return StatusRegistry.inflict({ data = Data }, who, status)
    end,
  })
  T.eq(target.mon.status, "TUTORIAL_CURSE", "CURSE's registered effect inflicts its status")
  T.check(#messages == 1 and messages[1]:find("CURSE"),
    "the effect returns its status message to the battle pipeline")
  local battler = target
  messages = require("src.battle.Status").residual(battler, {}, { data = Data })
  T.eq(battler.mon.hp, 30, "CURSE residual removes one sixteenth of max HP")
  T.check(#messages == 1 and messages[1]:find("cursed"), "CURSE reports its residual effect")
  mechanic.release()
  T.finish("wiki tutorial mechanic integration")
elseif arg[1] == "capstone" then
  local capstone = load("tutorial-12")
  T.eq(Data.field.boot.startMap, "TUTORIAL_COVE", "new games start on the capstone map")
  T.check(Data.maps.TUTORIAL_COVE ~= nil, "the capstone map is registered")
  T.check(Data.pokemon.TUTORIAL_COVE_EMBERKIT ~= nil, "the starter species is registered")
  T.check(MapScripts.talkScript("TUTORIAL_COVE", "TEXT_TUTORIAL_COVE_STARTER") ~= nil,
    "the capstone map provides the starter conversation")
  local cove = Map.new(Data.maps.TUTORIAL_COVE, Data.tilesets.OVERWORLD)
  T.check(cove:isWalkableCell(3, 3) and cove:isWalkableCell(3, 2),
    "the player can walk from the spawn toward the starter guide")
  local rows = MapScripts.talkScript("TUTORIAL_COVE", "TEXT_TUTORIAL_COVE_STARTER")
  local battle = false
  for _, row in ipairs(rows) do
    if row[1] == "start_battle" then
      battle = row[2] == "wild" and row[3] == "RATTATA" and row[4] == 3
    end
  end
  T.check(battle, "the starter script contains a valid wild-battle command row")
  capstone.release()
  T.finish("wiki tutorial capstone integration")
else
  error("choose shop, world, ui, mechanic, or capstone")
end
