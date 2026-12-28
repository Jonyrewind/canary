local base = "data-otservbr-global/"
local scripts = base .. "scripts/quests/summer_2025/"
local actions, moves, events, callbacks, definitions = {}, {}, {}, {}, {}
local players, monsters, tiles = {}, {}, {}
local time, serial, failSpawn = 100000, 1000, false

CORE_DIRECTORY = "data"
DATA_DIRECTORY = "data-otservbr-global"
package.path = "./?.lua;" .. package.path
configManager = {
	getNumber = function()
		return 1
	end,
}
configKeys = { MONK_QUEST_TOTAL_SHRINES = 1 }
VOCATION = { BASE_ID = { SORCERER = 1, DRUID = 2, PALADIN = 3, KNIGHT = 4, MONK = 5 } }

dofile(base .. "lib/core/storages.lua")
local journal = dofile(base .. "lib/core/quests/catalog/init.lua")
assert(journal[56].startStorageId == 49156 and journal[57].startStorageId == 49155)

setmetatable(_G, {
	__index = function(_, name)
		if name:match("^[A-Z_0-9]+$") then
			return name
		end
	end,
})
os.time = function()
	return time
end
os.mtime = function()
	return time * 1000
end

local function noop() end
local function key(pos)
	return pos.x .. "," .. pos.y .. "," .. pos.z
end
local positionMeta = {
	__eq = function(a, b)
		return key(a) == key(b)
	end,
}
function Position(x, y, z)
	return setmetatable({
		x = x,
		y = y,
		z = z,
		sendMagicEffect = noop,
		getDistance = function(a, b)
			return math.max(math.abs(a.x - b.x), math.abs(a.y - b.y), math.abs(a.z - b.z))
		end,
		isInRange = function(p, a, b)
			return p.x >= a.x and p.x <= b.x and p.y >= a.y and p.y <= b.y and p.z == a.z
		end,
	}, positionMeta)
end
function Tile(pos)
	return tiles[key(pos)]
end
local function tile(pos, id, ground)
	tiles[key(pos)] = {
		getGround = function()
			return ground and {
				getId = function()
					return id
				end,
			} or nil
		end,
		getItemById = function(_, requested)
			return requested == id and not ground and {
				getId = function()
					return id
				end,
			} or nil
		end,
	}
end

local function register(target, name)
	return {
		position = function(self, pos)
			self.keys = { key(pos) }
		end,
		id = function(self, ...)
			self.keys = { ... }
		end,
		allowFarUse = noop,
		type = noop,
		interval = noop,
		register = function(self)
			for _, k in ipairs(self.keys or { name }) do
				if self.onStepOut then
					k = "stepout:" .. k
				end
				assert(not target[k], "duplicate registration " .. k)
				target[k] = self
			end
		end,
	}
end
function Action()
	return register(actions)
end
function MoveEvent()
	return register(moves)
end
function CreatureEvent(name)
	return register(events, name)
end
function GlobalEvent(name)
	return register(events, name)
end
function EventCallback(name)
	return register(callbacks, name)
end
function Player(id)
	return players[id]
end
function Monster(id)
	return monsters[id]
end

Game = {
	getSpectators = function()
		local spectators = {}
		for _, player in pairs(players) do
			spectators[#spectators + 1] = player
		end
		return spectators
	end,
	createMonsterType = function(name)
		return {
			register = function(_, spec)
				definitions[name] = spec
			end,
		}
	end,
	createMonster = function(name, pos)
		if failSpawn == true or failSpawn == name or not definitions[name] then
			return nil
		end
		serial = serial + 1
		local m = { id = serial, name = name, pos = pos, values = {}, hp = 1000 }
		function m:getId()
			return self.id
		end
		function m:getName()
			return self.name
		end
		function m:getPosition()
			return self.pos
		end
		function m:setStorageValue(k, value)
			self.values[k] = value
		end
		function m:getStorageValue(k)
			return self.values[k]
		end
		function m:remove()
			monsters[self.id] = nil
		end
		function m:registerEvent(event)
			self.event = assert(events[event])
		end
		function m:getMaxHealth()
			return 2000
		end
		function m:addHealth(value)
			self.hp = self.hp + value
		end
		monsters[m.id] = m
		return m
	end,
}
local function countMonsters(name)
	local count = 0
	for _, monster in pairs(monsters) do
		if monster.name == name then
			count = count + 1
		end
	end
	return count
end

local function getMonster(name)
	for _, monster in pairs(monsters) do
		if monster.name == name then
			return monster
		end
	end
end
local function kill(monster)
	assert(monster)
	monster.event.onDeath(monster)
	monster:remove()
end
monsterStorage = {}
GROUP_TYPE_GAMEMASTER = 4
ACCOUNT_TYPE_GAMEMASTER = 4
GROUP_TYPE_GOD = 6
local function player()
	local p = { id = 1, guid = 7, login = 1, pos = Position(32522, 31761, 9), items = {}, mounts = {}, achievements = {}, values = {}, data = {}, voc = 4 }
	p.data.get = function(self, k)
		return rawget(self, k)
	end
	p.data.set = function(self, k, v)
		rawset(self, k, v)
	end
	p.data.remove = function(self, k)
		rawset(self, k, nil)
	end
	function p:kv()
		return {
			scoped = function()
				return self.data
			end,
		}
	end
	function p:getId()
		return self.id
	end
	function p:getGuid()
		return self.guid
	end
	function p:getLastLoginSaved()
		return self.login
	end
	function p:getStorageValue(k)
		return self.values[k] or -1
	end
	function p:setStorageValue(k, v)
		self.values[k] = v
	end
	function p:getPosition()
		return self.pos
	end
	function p:teleportTo(pos)
		self.pos = pos
		return true
	end
	function p:getItemCount(id)
		return self.items[id] or 0
	end
	function p:addItem(id, count)
		self.items[id] = self:getItemCount(id) + count
		return true
	end
	function p:removeItem(id, count)
		if self:getItemCount(id) < count then
			return false
		end
		self.items[id] = self.items[id] - count
		return true
	end
	function p:hasLearnedSpell()
		return true
	end
	function p:isPremium()
		return true
	end
	function p:isPzLocked()
		return self.locked or false
	end
	function p:getAccountType()
		return self.accountType or 1
	end
	function p:getGroup()
		return {
			getId = function()
				return self.groupId or 1
			end,
		}
	end
	function p:getLevel()
		return 650
	end
	function p:isPlayer()
		return true
	end
	function p:getVocation()
		return {
			getBaseId = function()
				return self.voc
			end,
		}
	end
	function p:getFamiliarName()
		return "Knight familiar"
	end
	function p:getSummons()
		return {}
	end
	function p:addMount(name)
		self.mounts[name] = true
	end
	function p:addOutfit() end
	function p:addOutfitAddon() end
	function p:addAchievement(name)
		self.achievements[name] = true
	end
	function p:sendCancelMessage() end
	function p:sendTextMessage() end
	function p:getParty()
		return nil
	end
	players[p.id] = p
	return p
end
local function step(pos, player)
	assert(moves[key(pos)]).onStepIn(player, nil, pos, player.pos)
end
local function use(pos, player)
	return assert(actions[key(pos)]).onUse(player, nil, pos)
end
local function item(player, id)
	return {
		getId = function()
			return id
		end,
		remove = function(_, n)
			return player:removeItem(id, n)
		end,
	}
end

dofile(base .. "lib/quests/summer_2025.lua")
dofile(base .. "monster/quests/summer_2025_encounters.lua")
dofile(scripts .. "book.lua")
dofile(scripts .. "tusks.lua")
dofile(scripts .. "encounters.lua")

local quest = SummerQuests
local p = player()
assert(not quest.start(p, "inkwing"))
p.data:set("next-inkwing", os.time() + 7200)
p.locked = true
assert(not quest.start(p, "inkwing"))
p.locked = false
p.accountType = ACCOUNT_TYPE_GAMEMASTER
assert(quest.start(p, "inkwing"))
assert(not quest.start(p, "inkwing"))
p.pos = Position(32522, 31761, 9)
events.SummerQuestEncounters.onThink()
p.accountType = 1
p.groupId = 1
quest.phillip(p, true)
assert(not quest.start(p, "inkwing"))
p.groupId = GROUP_TYPE_GOD
assert(quest.start(p, "inkwing"))
p.pos = Position(32522, 31761, 9)
events.SummerQuestEncounters.onThink()
p.groupId = 1
p.data:remove("next-inkwing")
local ink = Position(32523, 31761, 9)
step(ink, p)
assert(not getMonster("Inkwing"))
tile(ink, 50339, true)
failSpawn = true
step(ink, p)
assert(p:getStorageValue(quest.book) == 1 and not p.data:get("next-inkwing"))
failSpawn = "Vicious Ink Splash"
step(ink, p)
assert(not getMonster("Inkwing") and not p.data:get("next-inkwing"))
failSpawn = false
step(ink, p)
assert(countMonsters("Vicious Ink Splash") == 5)
local boss = assert(getMonster("Inkwing"))
kill(boss)
boss.event.onDeath(boss)
assert(p:getStorageValue(quest.book) == 2)
p.pos = Position(32522, 31761, 9)
events.SummerQuestEncounters.onThink()
assert(countMonsters("Vicious Ink Splash") == 0)
quest.phillip(p, true)
local cavernDoor = Position(33274, 31835, 9)
p.pos = Position(33273, 31835, 9)
tile(cavernDoor, 5113)
assert(use(cavernDoor, p) and p.pos == Position(33273, 31835, 9))
quest.wyrdin(p, "book")
assert(use(cavernDoor, p) and p.pos == Position(33275, 31835, 9))
assert(use(cavernDoor, p) and p.pos == Position(33273, 31835, 9))
assert(p:getStorageValue(quest.book) == 4)
local deadTree = Position(33364, 31811, 10)
local stump = Position(33382, 31834, 10)
local mushrooms = Position(33432, 31837, 10)
tile(deadTree, 3634)
tile(stump, 25762)
tile(mushrooms, 4830)
assert(use(deadTree, p) and use(stump, p) and use(mushrooms, p))
quest.wyrdin(p, "book")
assert(p:getStorageValue(quest.book) == 5 and p:getItemCount(50981) == 1)
local books = { Position(33269, 31844, 3), Position(33265, 31831, 5), Position(33185, 31794, 7) }
for i, pos in ipairs(books) do
	tile(pos, 50975 + i)
end
local place = actions[50979].onUse
place(p, item(p, 50981), nil, nil, books[3])
assert(p:getItemCount(50981) == 1)
for i, pos in ipairs(books) do
	assert(place(p, item(p, 50978 + i), nil, nil, pos))
end
assert(p:getStorageValue(quest.book) == 6)
quest.wyrdin(p, "book")
assert(p:getStorageValue(quest.book) == 6)
p:addItem(51440, 1)
quest.wyrdin(p, "book")
assert(use(books[3], p) and p:getItemCount(50975) == 1 and p:getStorageValue(quest.book) == 7)
quest.quill(p, "mission")
local parchment = Position(32541, 32520, 8)
tile(parchment, 50356, true)
local function target(id)
	return {
		isItem = function()
			return true
		end,
		getId = function()
			return id
		end,
	}
end
local pen = item(p, 51376)
pen.transform = function(_, id)
	assert(p:removeItem(51376, 1))
	p:addItem(id, 1)
end
assert(actions[51376].onUse(p, pen, nil, target(50356), parchment))
assert(actions[51377].onUse(p, item(p, 51377), nil, target(50356), parchment))
assert(p:getItemCount(51236) == 1)
local flowers = { Position(32518, 32516, 8), Position(32544, 32609, 9) }
for _, pos in ipairs(flowers) do
	tile(pos, 50611)
	assert(actions[51236].onUse(p, item(p, 51236), nil, nil, pos))
end
local hydra = {
	getName = function()
		return "Lion Hydra"
	end,
	getPosition = function()
		return Position(32545, 32607, 10)
	end,
}
for _ = 1, 30 do
	callbacks.SummerBookTrialKills.playerOnKill(p, hydra)
end
local boatBank = Position(32546, 32603, 10)
tile(boatBank, 50344, true)
assert(actions[51377].onUse(p, item(p, 51377), nil, target(50344), boatBank))
local boat = Position(32546, 32604, 10)
tile(boat, 51567)
assert(use(boat, p) and p.pos == Position(32622, 32586, 11))
local gate = Position(32630, 32560, 11)
local innerGate = Position(32667, 32555, 11)
tile(gate, 50672)
tile(innerGate, 50672)
step(gate, p)
assert(p.pos == Position(32667, 32554, 11))
assert(getMonster("Sir Leonard"):getPosition() == Position(32670, 32544, 11))
p.pos = innerGate
step(innerGate, p)
assert(p.pos == innerGate and p:getStorageValue(quest.book) == 7)
kill(getMonster("Sir Leonard"))
assert(p:getStorageValue(quest.book) == 8)
step(innerGate, p)
assert(p.pos == Position(32549, 32626, 11))
local seal = Position(32549, 32625, 11)
tile(seal, 51621)
assert(use(seal, p) and p.data:get("familiar-seal"))
quest.familiar(p)
quest.quill(p, "familiar")
assert(p:getStorageValue(quest.book) == 9 and p:getItemCount(51751) == 1)
quest.wyrdin(p, "book")
quest.wyrdin(p, "book")
assert(p:getItemCount(51749) == 1 and p.achievements["Power of Words"])

local machine = Position(32921, 31413, 1)
local machineApproach = Position(32921, 31414, 1)
local layeredDecoration = {
	getId = function()
		return 50816
	end,
}
p.pos = machineApproach
tile(machine, 50816, true)
assert(not actions[key(machine)].onUse(p, layeredDecoration, machine) and p.pos == machineApproach)
tile(machine, 842)
tiles[key(machine)].getGround = function()
	return layeredDecoration
end
assert(not actions[key(machine)].onUse(p, layeredDecoration, machineApproach) and p.pos == machineApproach)
assert(actions[key(machine)].onUse(p, layeredDecoration, machine) and p.pos == Position(32914, 31439, 6))

local blood = Storage.Quest.U8_4.BloodBrothers.VengothAccess
quest.bat(p)
assert(p:getStorageValue(quest.tusks) == -1)
p:setStorageValue(blood, 1)
quest.bat(p)
quest.anaztassja(p, Position(32915, 31445, 6), "mission")
quest.ancestor(p)
p.pos = Position(32963, 31415, 6)
quest.onTurn(p)
assert(not p.data:get("dance"))
tile(p.pos, 51655, true)
for i = 1, 50 do
	time = time + 1
	quest.onTurn(p)
	quest.onTurn(p)
end
assert(p:getStorageValue(quest.tusks) == 3 and p.data:get("dance") == 50)

local guardian = Position(32912, 31431, 7)
local sealedDoor = Position(32882, 31424, 10)
tile(guardian, 36973)
tile(sealedDoor, 51285)
p:setStorageValue(quest.tusks, 4)
p:addItem(51487, 34)
quest.anaztassja(p, Position(32915, 31445, 6), "talismans")
time = time + 300
assert(use(sealedDoor, p) and p:getStorageValue(quest.tusks) == 5)
step(guardian, p)
assert(not p.data:get("passed-guardian"))
quest.anaztassja(p, Position(32915, 31445, 6), "talismans")
step(guardian, p)
assert(p.data:get("passed-guardian") and p:getItemCount(51487) == 0)
time = time + 300
assert(use(sealedDoor, p) and p:getStorageValue(quest.tusks) == 6)

local lever = Position(32910, 31423, 12)
p:setStorageValue(quest.tusks, 7)
tile(lever, 13052)
use(lever, p)
for _ = 1, 3 do
	kill(getMonster("Norcferatu Minion"))
end
assert(p:getStorageValue(quest.tusks) == 7)
events.SummerQuestEncounters.onThink()
for _ = 1, 2 do
	kill(getMonster("Norcferatu Abomination"))
end
kill(getMonster("Norcferatu Minion"))
events.SummerQuestEncounters.onThink()
kill(getMonster("Norcferatu Monstrosity"))
assert(p:getStorageValue(quest.tusks) == 8)

local trigger = Position(32951, 31510, 14)
tile(trigger, 36973)
p.pos = trigger
step(trigger, p)
local heart = assert(getMonster("Vampiric Heart"))
assert(countMonsters("Digestive Ooze") == 13)
time = time + 601
kill(heart)
events.SummerQuestEncounters.onThink()
assert(p:getStorageValue(quest.tusks) == 8)
step(trigger, p)
kill(getMonster("Vampiric Heart"))
assert(p:getStorageValue(quest.tusks) == 9)

p.pos = Position(32950, 31463, 15)
assert(quest.start(p, "vladrukh"))
boss = assert(getMonster("Vladrukh"))
local damage = { primary = { type = COMBAT_EARTHDAMAGE, value = -500 }, secondary = { type = COMBAT_PHYSICALDAMAGE, value = -100 } }
time = time + 141
events.SummerQuestEncounters.onThink()
callbacks.SummerQuestCombat.creatureOnCombat(nil, boss, damage)
assert(damage.primary.value == 0 and damage.secondary.value == 0 and boss.hp == 1000)
for _ = 1, 4 do
	kill(getMonster("Vampiric Essence"))
end
damage.primary.value = -500
damage.secondary.value = -100
callbacks.SummerQuestCombat.creatureOnCombat(nil, boss, damage)
assert(damage.primary.value == -500 and damage.secondary.value == -100)
kill(boss)
quest.anaztassja(p, Position(32948, 31462, 15), "mission")
quest.anaztassja(p, Position(32948, 31462, 15), "mission")
assert(p:getStorageValue(quest.tusks) == 11 and p.mounts["Gloom Maw"] and p:getItemCount(51589) == 1)

local shell, horn = item(p, 51656), item(p, 51657)
p:addItem(51656, 1)
p:addItem(51657, 1)
actions[51656].onUse(p, shell)
assert(not p.achievements.Illuminator)
actions[51657].onUse(p, horn)
assert(p.achievements.Illuminator and p:getItemCount(51656) == 0 and p:getItemCount(51657) == 0)

p.pos = Position(32522, 31761, 9)
time = time + 7201
events.SummerQuestEncounters.onThink()
step(ink, p)
assert(p.data:get("arena") == "inkwing")
local firstBoss = assert(getMonster("Inkwing"))
p.login = p.login + 1
assert(events.SummerQuestArenaLogin.onLogin(p))
assert(p.pos == Position(32522, 31761, 9) and not p.data:get("arena"))
events.SummerQuestEncounters.onThink()
assert(not getMonster("Inkwing"))
firstBoss.event.onDeath(firstBoss)

local raidAttempts, raidStages = 0, {}
function Zone()
	return { addArea = noop }
end
Raid = setmetatable({ registry = {} }, {
	__call = function(self, name)
		local raid = {}
		function raid:register()
			self.registered = true
			Raid.registry[name] = self
		end
		function raid:tryStart()
			assert(self.registered)
			raidAttempts = raidAttempts + 1
			return raidAttempts > 1
		end
		function raid:addSpawnMonsters(rows)
			for _, row in ipairs(rows) do
				assert(definitions[row.name], row.name)
			end
			return {
				autoAdvance = function(_, delay)
					raidStages[#raidStages + 1] = delay
				end,
			}
		end
		function raid:addBroadcast()
			return { autoAdvance = noop }
		end
		return raid
	end,
})
dofile(base .. "monster/quests/book_world_hunters.lua")
dofile(base .. "monster/quests/summer_hunters.lua")
dofile(base .. "scripts/raids/bosses/sir_leopold.lua")
assert(Raid.registry["book-world.sir-leopold"] and #raidStages == 4 and raidStages[3] == "10m")
local calendar = {}
kv = {
	scoped = function()
		return {
			scoped = function()
				return {
					get = function(_, key)
						return calendar[key]
					end,
					setPersistent = function(_, key, value)
						calendar[key] = value
						return true
					end,
				}
			end,
		}
	end,
}
local date = "22"
os.date = function(format)
	return ({ ["*t"] = { hour = 6, min = 5 }, ["%A"] = "Wednesday", ["%d/%m"] = date .. "/07", ["%Y%m%d"] = "202607" .. date, ["%d"] = date })[format]
end
dofile(base .. "scripts/globalevents/others/raids_schedule.lua")
local scheduled = events.SpawnRaidsEvent.onThink
scheduled()
assert(raidAttempts == 0)
date = "23"
scheduled()
assert(raidAttempts == 1 and not calendar["23.06:00"])
scheduled()
scheduled()
assert(raidAttempts == 2 and calendar["23.06:00"] == "20260723")

print("Summer 2025 quest callbacks passed")
