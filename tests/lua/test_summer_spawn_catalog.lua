local datapack = "data-otservbr-global/"
local catalog = {}

setmetatable(_G, {
	__index = function(_, key)
		if key:match("^[A-Z_]+$") then
			return key
		end
	end,
})

Game = {
	createMonsterType = function(name)
		return {
			register = function(_, definition)
				assert(not catalog[name], "duplicate monster registration: " .. name)
				catalog[name] = definition
			end,
		}
	end,
}

dofile(datapack .. "monster/quests/book_world_hunters.lua")
dofile(datapack .. "monster/quests/summer_hunters.lua")
dofile(datapack .. "monster/quests/summer_2025_encounters.lua")

-- Run Headwalker's area spell through the production Lua spell parser.
MonsterType = {}
local parsed = {}
MonsterSpell = function()
	return setmetatable({}, {
		__index = function(_, method)
			return function(_, value)
				parsed[method] = value
			end
		end,
	})
end
logger = { warn = error }
dofile("data/scripts/lib/register_monster_type.lua")
local function checkHeadwalkerSpell()
	for _, attack in ipairs(catalog.Headwalker.attacks) do
		if attack.name == "drunk" then
			readSpell(attack, {
				name = function()
					return "Headwalker"
				end,
			})
			assert(parsed.setCombatEffect == CONST_ME_POFF)
			assert(parsed.setCombatRadius == 2 and parsed.setConditionDuration == 4000)
			return
		end
	end
	error("Headwalker's drunk spell is missing")
end
checkHeadwalkerSpell()

local function activeXml(path)
	local file = assert(io.open(datapack .. "world/" .. path, "r"))
	local xml = file:read("*a")
	file:close()
	return (xml:gsub("<!%-%-.-%-%->", ""))
end

local spawns = activeXml("otservbr-monster.xml")
local spawnCounts = {}
for name in spawns:gmatch('<monster name="([^"]+)"') do
	spawnCounts[name] = (spawnCounts[name] or 0) + 1
end

local expected = {
	["Norcferatu Heartless"] = 2664,
	["Varg"] = 2665,
	["Norcferatu Nightweaver"] = 2666,
	["Dworc Shadowstalker"] = 2667,
	["Orclops Bloodbreaker"] = 2668,
	["Gloom Maw"] = 2669,
	["Cinder Wyrmling"] = 2670,
	["Bramble Wyrmling"] = 2671,
	["Headwalker"] = 2672,
	["Bluebeak"] = 2673,
	["Hawk Hopper"] = 2674,
	["Shell Drake"] = 2675,
	["Crusader"] = 2677,
	["Lion Hydra"] = 2678,
}
for name, id in pairs(expected) do
	local definition = assert(catalog[name], "unregistered hunter: " .. name)
	assert(definition.raceId == id and definition.Bestiary.race)
	assert(definition.corpse > 0 and #definition.loot > 0)
	assert(spawnCounts[name], "missing hunting spawn: " .. name)
end

local inkSplash = assert(catalog["Ink Splash"])
assert(inkSplash.raceId == 2639 and inkSplash.outfit.lookType == 1064 and inkSplash.corpse == 28601)
local inkPositions = {
	["32513,31754,8"] = true,
	["32517,31756,8"] = true,
	["32520,31755,9"] = true,
	["32521,31758,9"] = true,
}
for x, y, z, group in spawns:gmatch('<monster centerx="(%d+)" centery="(%d+)" centerz="(%d+)"[^>]*>(.-)</monster>') do
	for dx, dy in group:gmatch('<monster name="Ink Splash" x="(-?%d+)" y="(-?%d+)"') do
		local position = string.format("%d,%d,%d", tonumber(x) + tonumber(dx), tonumber(y) + tonumber(dy), tonumber(z))
		assert(inkPositions[position], "unexpected or duplicate Ink Splash spawn at " .. position)
		inkPositions[position] = nil
	end
end
assert(next(inkPositions) == nil and spawnCounts["Ink Splash"] == 4)
local guardianSummons = catalog["Sir Leonard"].summon
assert(guardianSummons.maxSummons == 5 and guardianSummons.summons[1].name == "Crusader Guardian")
assert(catalog["Crusader Guardian"].experience == 0 and catalog["Vicious Ink Splash"].experience == 0)

local scriptedMonsters = {
	"crate",
	"Blood Totem",
	"Blind Monstrosity",
	"Vicious Ink Splash",
	"Inkwing",
	"Crusader Guardian",
	"Tropical Desolator",
	"Blight Mariner",
	"Wrathful Archivist",
	"Norcferatu Minion",
	"Norcferatu Abomination",
	"Vampiric Essence",
	"Vampire Bat",
	"Vladrukh",
	"Digestive Ooze",
	"Vampiric Flesh",
}
for _, name in ipairs(scriptedMonsters) do
	assert(not spawnCounts[name], "unfinished quest actor in recurring spawns: " .. name)
end

local npcs = activeXml("otservbr-npc.xml")
assert(not spawns:find("<monster center[^>]+/>"))
assert(not npcs:find("<npc center[^>]+/>"))
for entry in npcs:gmatch("<npc%s+[^>]*>") do
	if not entry:match("%scenterx%s*=") then
		local name = entry:match('%sname%s*=%s*"([^"]*)"')
		assert(name and name:find("%S"), "Missing NPC name: " .. entry)
	end
end
local _, zallarSpawns = npcs:gsub("name=\"S'Zallar M'Andar\"", "")
assert(zallarSpawns == 1)
print("Summer spawn catalog passed")
