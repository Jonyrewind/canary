-- Run: luajit tests/lua/test_custom_monster_loot_defaults.lua
-- Every monster receives global loot. Bosses also receive the boss drop.
local event
local created = {}

GlobalEvent = function()
	event = { register = function() end }
	return event
end
logger = { debug = function() end, error = function() end }
local function monsterType(name, race)
	return {
		getName = function()
			return name
		end,
		bossRace = function()
			return race
		end,
		createLoot = function(_, items)
			created[name] = created[name] or {}
			table.insert(created[name], items[1])
		end,
	}
end
Game = {
	getMonsterTypeByName = monsterType,
	getMonsterTypes = function()
		return { Boss = monsterType("Boss", "Nemesis"), Rat = monsterType("Rat") }
	end,
}

dofile("data/scripts/systems/custom_monster_loot.lua")
event.onStartup()

assert(#created.Rat == 1 and #created.Boss == 2)
for _, drops in pairs(created) do
	local global = drops[1]
	assert(global.id == 22118 and global.chance == 50 and global.minCount == 1 and global.maxCount == 5)
end
local boss = created.Boss[2]
assert(boss.id == 22118 and boss.chance == 30000 and boss.minCount == 5 and boss.maxCount == 10)
print("1 passed, 0 failed")
