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

local scriptedMonsters = {
	"crate",
	"Blood Totem",
	"Blind Monstrosity",
	"Ink Splash",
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
local _, zallarSpawns = npcs:gsub("name=\"S'Zallar M'Andar\"", "")
assert(zallarSpawns == 1)
print("Summer spawn catalog passed")
