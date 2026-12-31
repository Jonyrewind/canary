-- Run from the repository root with LuaJIT. Exercise registered callbacks with a small world.
local base = "data-otservbr-global/"
local scripts = base .. "scripts/quests/winter_2025/"
local actions, moves, events, callbacks, monsters, npcs = {}, {}, {}, {}, {}, {}
local players, live, tiles, serial, now = {}, {}, {}, 1000, 100000
local failed, night
monsterStorage = {}
CORE_DIRECTORY = "data"
DATA_DIRECTORY = "data-otservbr-global"
package.path = "./?.lua;" .. package.path
configManager = {
	getNumber = function()
		return 1
	end,
}
configKeys = { MONK_QUEST_TOTAL_SHRINES = 1, RATE_LOOT = 2 }
dofile(base .. "lib/core/storages.lua")
local catalog = dofile(base .. "lib/core/quests/catalog/init.lua")
assert(catalog[54].startStorageId == 49151 and catalog[55].startStorageId == 49152)
os.time = function()
	return now
end
local function noop() end
local function yes()
	return true
end
function table.contains(list, value)
	for _, entry in ipairs(list) do
		if entry == value then
			return true
		end
	end
	return false
end

-- Keep enum values distinct without a running Canary process.
setmetatable(_G, {
	__index = function(_, k)
		if k:match("^[A-Z][A-Z_0-9]+$") then
			return k
		end
	end,
})
local function key(p)
	return p.x .. "," .. p.y .. "," .. p.z
end
local meta = {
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
		getDistance = function(p, q)
			return math.max(math.abs(p.x - q.x), math.abs(p.y - q.y))
		end,
	}, meta)
end

local function item(id, owner)
	return {
		itemid = id,
		getId = function(self)
			return self.itemid
		end,
		getTopParent = function()
			return owner
		end,
		getActionId = function(self)
			return self.actionid
		end,
		setActionId = function(self, n)
			self.actionid = n
		end,
		transform = function(self, n)
			self.itemid = n
			return true
		end,
		decay = noop,
		remove = function(self)
			return owner:removeItem(self.itemid, 1)
		end,
	}
end

function Tile(p)
	local k = key(p)
	if not tiles[k] then
		tiles[k] = {
			getTopCreature = function(self)
				return self.occupant
			end,
			hasFlag = function(self)
				return self.protected
			end,
			getGround = function(self)
				return self.ground
			end,
			getItemById = function(self, id)
				return self.object and self.object.itemid == id and self.object
			end,
			getTopDownItem = function(self)
				return self.object
			end,
		}
	end
	return tiles[k]
end

local function registration(registry)
	local keys = {}
	return {
		position = function(_, p)
			table.insert(keys, key(p))
		end,
		type = noop,
		id = function(_, ...)
			for _, id in ipairs({ ... }) do
				table.insert(keys, id)
			end
		end,
		register = function(self)
			for _, k in ipairs(keys) do
				assert(not registry[k], "duplicate registration " .. k)
				registry[k] = self
			end
		end,
	}
end
function Action()
	return registration(actions)
end
function MoveEvent()
	return registration(moves)
end
function CreatureEvent(name)
	local event = { register = noop, interval = noop }
	events[name] = event
	return event
end
GlobalEvent = CreatureEvent
EventCallback = CreatureEvent
Game = {
	getSpectators = function()
		return {}
	end,
}
function Game.createMonsterType(name)
	assert(not monsters[name], name)
	return {
		register = function(_, spec)
			monsters[name] = spec
		end,
	}
end
function Game.createNpcType(name)
	assert(not npcs[name], name)
	local npc = {
		register = function(self, spec)
			self.spec = spec
		end,
	}
	npcs[name] = npc
	return npc
end
KeywordHandler = { new = noop }
FocusModule = { new = noop }
NpcHandler = {
	new = function()
		return {
			setMessage = noop,
			setCallback = function(self, _, f)
				self.callback = f
			end,
			addModule = function(self, _, name)
				callbacks[name] = self.callback
			end,
			checkInteraction = yes,
			say = noop,
		}
	end,
}
function Monster(id)
	return live[id]
end
function Player(id)
	return type(id) == "table" and id or players[id]
end
function getTibiaTimerDayOrNight()
	return night and "night" or "day"
end
function Condition()
	return { setParameter = noop, setFormula = noop }
end
function Game.createMonster(name, pos)
	if failed == name then
		return nil
	end
	local spec = monsters[name] or (name:match("^Falcon ") and { health = 100 })
	assert(spec, name)
	serial = serial + 1
	local id = serial
	local m = {
		getName = function()
			return name
		end,
		getId = function()
			return id
		end,
		getPosition = function()
			return pos
		end,
		isMonster = yes,
		getHealth = function(self)
			return self.health
		end,
		health = spec.health,
		getMaxHealth = function()
			return spec.health
		end,
		addHealth = noop,
		teleportTo = noop,
		setOutfit = noop,
		getStorageValue = function(_, k)
			return monsterStorage[id] and monsterStorage[id][k]
		end,
		setStorageValue = function(_, k, v)
			monsterStorage[id] = { [k] = v }
		end,
		registerEvent = function(self, k)
			self.event = assert(events[k])
			self.eventName = k
			return true
		end,
		getEvents = function(self)
			return { self.eventName }
		end,
		remove = function()
			live[id] = nil
		end,
	}
	live[id] = m
	return m
end
function doTargetCombatHealth() end
local function find(name)
	for _, m in pairs(live) do
		if m:getName() == name then
			return m
		end
	end
end
local function kill(name)
	local m = assert(find(name), name)
	m.health = 0
	live[m:getId()] = nil
	assert(m.event.onDeath(m))
	return m
end

local function adventurer(id)
	local store, inv, kv, cooldowns = {}, {}, {}, {}
	local p = {
		inv = inv,
		store = store,
		cooldowns = cooldowns,
		pos = Position(0, 0, 0),
		getName = function()
			return "Tester"
		end,
		getId = function()
			return id
		end,
		getGuid = function()
			return id + 100
		end,
		getHealth = function()
			return 5000
		end,
		getLastLoginSaved = function()
			return 123
		end,
		getLevel = function()
			return 500
		end,
		getBosstiaryKills = function()
			return 1
		end,
		getPosition = function(self)
			return self.pos
		end,
		teleportTo = function(self, pos)
			self.pos = pos
			return true
		end,
		sendCancelMessage = noop,
		sendTextMessage = noop,
		addAchievementProgress = noop,
		addAchievement = noop,
		addOutfit = noop,
		addOutfitAddon = noop,
		addCondition = noop,
		addMana = noop,
		getCharmMonsterType = noop,
		getStorageValue = function(_, k)
			return store[k] or -1
		end,
		setStorageValue = function(_, k, v)
			store[k] = v
		end,
		kv = function()
			return {
				scoped = function()
					return {
						get = function(_, k)
							return kv[k]
						end,
						set = function(_, k, v)
							kv[k] = v
						end,
						remove = function(_, k)
							kv[k] = nil
						end,
					}
				end,
			}
		end,
		isPlayer = yes,
		isMonster = function()
			return false
		end,
		isPremium = yes,
		isPzLocked = function()
			return false
		end,
		canFightBoss = function(_, name)
			return (cooldowns[name] or 0) <= now
		end,
		setBossCooldown = function(_, name, t)
			cooldowns[name] = t
			return true
		end,
		getItemCount = function(_, k)
			return inv[k] or 0
		end,
		addItem = function(self, k, n)
			if not self.full then
				inv[k] = (inv[k] or 0) + n
				return item(k, self)
			end
		end,
		removeItem = function(_, k, n)
			if (inv[k] or 0) < n then
				return false
			end
			inv[k] = inv[k] - n
			return true
		end,
	}
	players[id] = p
	return p
end
dofile(base .. "lib/quests/winter_2025.lua")
local q = WinterQuests
local expected = {}
for _, k in ipairs({ "fixed", "step" }) do
	local original = q[k]
	q[k] = function(p, id, f, create)
		table.insert(expected, { key(p), id, create and "create" or k })
		return original(p, id, f, create)
	end
end
dofile(base .. "monster/quests/winter_2025.lua")
dofile(base .. "npc/winter_2025.lua")
dofile(base .. "scripts/actions/tools/skinning.lua")
dofile(base .. "scripts/actions/tools/grinder.lua")
dofile(base .. "scripts/actions/mounts/mounts.lua")
KeyDoorTable, keysID = {}, { 2969 }
dofile("data/scripts/actions/doors/key_door.lua")
for _, script in ipairs({ "isle_of_ada", "stag_items", "graveborn", "encounters", "ada_wildlife" }) do
	dofile(scripts .. script .. ".lua")
end
if arg[1] == "--positions" then
	for _, entry in ipairs(expected) do
		print(table.concat(entry, ","))
	end
	return
end
local function use(p, pos, id)
	Tile(pos).object = item(id)
	return assert(actions[key(pos)], key(pos)).onUse(p, item(999), pos)
end
local function step(p, pos, id)
	Tile(pos).object = item(id)
	local previous = p.pos
	p.pos = pos
	return assert(moves[key(pos)], key(pos)).onStepIn(p, item(id), pos, previous)
end
local function say(p, name, word)
	assert(callbacks[name](nil, p, nil, word))
end
local function lever(p, x, y, id)
	local pos = Position(x, y, x > 33000 and 3 or 15)
	p.pos = Position(x, y + 1, pos.z)
	Tile(p.pos).occupant = p
	assert(use(p, pos, id or 8911))
end
local function tick()
	now = now + 1
	assert(events.WinterArenaClock.onThink())
end
local function hit(m, kind)
	local damage = { origin = ORIGIN_NONE, primary = { type = kind, value = -300 }, secondary = { type = COMBAT_NEUTRALDAMAGE, value = -7 } }
	events.WinterCombat.creatureOnCombat(nil, m, damage)
	return damage.primary.value, damage.secondary.value
end
local function read(path)
	local file = assert(io.open(path, "rb"))
	local contents = file:read("*a")
	file:close()
	return contents
end
local world = base .. "world/otservbr-"
local npcXml = read(world .. "npc.xml")
for name in pairs(npcs) do
	assert(npcXml:find('name="' .. name .. '"', 1, true), name)
end
local monsterXml = read(world .. "monster.xml")
for name, spec in pairs(monsters) do
	local recurring = spec.Bestiary and name ~= "Night Harpy" and name ~= "Imperial" or spec.bosstiary and spec.bosstiary.bossRace == RARITY_BANE or name == "Tamed Frazzlemaw"
	assert((monsterXml:find('name="' .. name .. '"', 1, true) ~= nil) == recurring, name)
end
local p = adventurer(1)
local data = q.data(p)
local stag, roost = q.stag, q.roost
do
	local freeAccess = false
	configKeys.TOGGLE_FREE_QUEST = 3
	configManager.getBoolean = function(key)
		assert(key == configKeys.TOGGLE_FREE_QUEST)
		return freeAccess
	end
	local visitor = adventurer(3)
	visitor.isPremium = function()
		return false
	end
	local before = visitor:getStorageValue(roost)
	local entries = q.data(visitor)
	for _, route in ipairs({
		{ Position(32821, 31533, 10), 11553, Position(32881, 31599, 11), Position(32881, 31598, 11), Position(32821, 31534, 10) },
		{ Position(32823, 31533, 10), 11553, Position(32936, 31546, 13), Position(32936, 31545, 13), Position(32823, 31534, 10) },
		{ Position(32881, 31594, 11), 35498, Position(32874, 31629, 11), Position(32874, 31628, 11), Position(32881, 31595, 11) },
	}) do
		local previous = visitor.pos
		freeAccess = false
		step(visitor, route[1], route[2])
		assert(visitor.pos == previous)
		freeAccess = true
		step(visitor, route[1], route[2])
		assert(visitor.pos == route[3])
		step(visitor, route[4], route[2])
		assert(visitor.pos == route[5])
	end
	assert(visitor:getStorageValue(roost) == before)
	assert(not entries:get("Unhallowed") and not entries:get("Forsaken"))
	entries:set("Unhallowed", 2)
	step(visitor, Position(32823, 31533, 10), 11553)
	assert(entries:get("Unhallowed") == 2)
	freeAccess = false
end
local boat = Position(32397, 32512, 7)
assert(not actions[key(boat)].onUse(p, item(10830), boat))
assert(use(p, boat, 10830) and p.pos.x == 0)
night = true
say(p, "Kesar the Younger", "help")
assert(not p.store[stag])
night = false
say(p, "Kesar the Younger", "help")
assert(p.store[stag] == 1)
local ground = Position(32402, 32467, 4)
Tile(ground).ground = item(516)
assert(q.at(ground, 516))
local vault = Position(32401, 32469, 5)
p.full = true
use(p, vault, 28905)
assert(p.store[stag] == 1)
p.full = false
use(p, vault, 28905)
say(p, "Kesar the Younger", "news")
use(p, boat, 10830)
assert(p.pos == Position(33873, 32242, 7))
say(p, "Second in Command Demeron", "mission")
step(p, Position(33871, 32192, 6), 291)
say(p, "Lieutenant Harlan", "mission")
local kitchen = events.AdaKitchenLoot.monsterOnDropLoot
local cook = Game.createMonster("Raubritter Skirmisher", Position(33863, 32111, 3))
local kitchenTile = Tile(cook:getPosition())
local fish = 0
local bag = {
	getCorpseOwner = function()
		return 1
	end,
	addItem = function(_, id)
		assert(id == 52638)
		fish = fish + 1
	end,
}
getLootRandom = function()
	return 1
end
p.canReceiveLoot = yes
kitchen(cook, bag)
assert(fish == 0)
kitchenTile.ground = item(423)
kitchen(cook, bag)
assert(fish == 1)
cook:remove()
local pet = Game.createMonster("Tamed Frazzlemaw", p.pos)
local sturgeon = p:addItem(52638, 1)
sturgeon.uid = 111
function Item(id)
	if id == 111 then
		return sturgeon
	end
end
function Npc() end
Creature = Monster
pet.uid = pet:getId()
pet.getMaster = noop
p.hasMount = function()
	return false
end
p.say = noop
p.addMount = function(_, id)
	p.mount = id
end
local roll = math.random
math.random = function()
	return 1
end
p.isPremium = function()
	return false
end
assert(not actions[52638].onUse(p, sturgeon, p.pos, pet, p.pos))
assert(p.inv[52638] == 1 and not p.mount)
p.isPremium = yes
assert(actions[52638].onUse(p, sturgeon, p.pos, pet, p.pos))
assert(p.mount == 237 and p.inv[52638] == 0 and not find("Tamed Frazzlemaw"))
math.random = roll
local guard = "Guard Captain Hartford"
say(p, guard, "mission")
p.inv[52632] = 20
say(p, guard, "news")
assert(p.store[stag] == 6)
local random = math.random
math.random = function()
	return 1
end
for i = 1, 20 do
	local corpse = item(52680)
	Tile(p.pos).object = corpse
	assert(actions[5908].onUse(p, item(5908), p.pos, corpse, p.pos))
	assert(corpse.itemid == 52679 and data:get("beaks") == i)
end
math.random = random
say(p, guard, "news")
assert(p.store[stag] == 7 and p.inv[52632] == 40)
local anvil = Position(33870, 32103, 5)
local shield = item(52357, p)
local plan = p:addItem(52781, 1)
p.getItemById = function(_, id)
	if id == 52357 then
		return shield
	end
	return plan
end
assert(not actions[52357].onUse(p, shield, nil, nil, anvil))
Tile(anvil).object = item(35185)
assert(actions[52357].onUse(p, shield, nil, nil, anvil))
assert(shield.itemid == 52357 and p.inv[52781] == 1)
data:set("lock-7772", true)
assert(actions[52357].onUse(p, shield, nil, nil, anvil))
assert(shield.itemid == 52649 and p.inv[52781] == 0)
local lock = q.locks[7770]
local silver = item(2969)
silver:setActionId(7770)
assert(not q.useKey(p, silver, lock.pos))
Tile(lock.pos).object = item(lock.id)
assert(actions[2969].onUse(p, silver, nil, item(1000), lock.pos) and data:get("lock-7770"))
say(p, "Eldoran the Ambitious", "news")
for _, pos in ipairs({ Position(33858, 32117, 5), Position(33870, 32113, 5), Position(33869, 32134, 5) }) do
	use(p, pos, 52741)
end
assert(p.store[stag] == 9)
say(p, "Eldoran the Ambitious", "news")
lever(p, 33842, 32141)
assert(not next(live))
say(p, "Captain Marie-Denise Banner", "wall")
lever(p, 33842, 32141)
for i = 1, 3 do
	local names = {}
	for _, m in pairs(live) do
		table.insert(names, m:getName())
	end
	assert(#names == 4)
	for _, name in ipairs(names) do
		kill(name)
	end
	tick()
end
kill("Court Warlock")
assert(p.store[stag] == 11)
now = now + 11
tick()
say(p, "Eldoran the Ambitious", "news")
say(p, "Kesar the Younger", "news")
assert(p.store[stag] == 13 and p.inv[52824] == 1 and p.inv[52828] == 1)

local zallar = "S'Zallar M'Andar"
say(p, zallar, "unrest")
p.pos = Position(32785, 31606, 7)
local function report()
	assert(actions[51976].onUse(p, item(51976, p)))
end
report()
say(p, "Dragon Ancestor Spirit", "spirit")
say(p, zallar, "mission")
assert(p.store[roost] == 4)
failed = "Fiona Firstdream"
lever(p, 32744, 31532)
assert(not next(live) and not p.cooldowns["Fatal Bug"])
failed = nil
local teammate = adventurer(2)
Tile(Position(32744, 31534, 15)).occupant = teammate
lever(p, 32744, 31532)
assert(not next(live))
Tile(Position(32744, 31534, 15)).occupant = nil
lever(p, 32744, 31532)
local escape = Position(32751, 31555, 15)
local entry = p.pos
step(p, escape, 36973)
assert(p.pos == entry)
local stale = assert(find("Yorik Youngbook"))
WinterArenaReset()
assert(not next(live) and not data:get("relic-4"))
local function reset(name, id)
	local token = p:addItem(id, 1)
	assert(actions[id].onUse(p, token, nil, p))
	assert(p:canFightBoss(name))
end
reset("Fatal Bug", 52710)
lever(p, 32744, 31532)
local staleId = stale.getId
local current = find("Yorik Youngbook")
stale.getId = current.getId
stale.event.onDeath(stale)
stale.getId = staleId
for _, name in ipairs({ "Yorik Youngbook", "Percy Peacetinker", "Grendel Greenlunch", "Fiona Firstdream", "Nigel Neverguess" }) do
	assert(not find("Fatal Bug"))
	kill(name)
end
tick()
local bug = kill("Fatal Bug")
assert(data:get("relic-4"))
local function collect(stage, x, y, rx, ry, id)
	step(p, Position(x, y, 15), 36973)
	assert(p.pos == Position(rx, ry + 1, 15))
	use(p, Position(rx, ry, 15), id)
	assert(p.store[roost] == stage)
	report()
	assert(p.store[roost] == stage + 1)
	tick()
end
collect(4, 32751, 31555, 32716, 31553, 52339)
bug.event.onDeath(bug)
assert(not data:get("relic-4"))
lever(p, 32810, 31600)
local dragon = find("Eldritch Dragon Lord")
local a, b = hit(dragon, COMBAT_FIREDAMAGE)
assert(a == 0 and b == -7)
now = now + 901
tick()
assert(not next(live) and not data:get("relic-5"))
reset("Eldritch Dragon Lord", 52711)
lever(p, 32810, 31600)
kill("Eldritch Dragon Lord")
collect(5, 32787, 31609, 32747, 31606, 52340)
lever(p, 32845, 31532, 52343)
local ice = assert(find("Ice Horror"))
a, b = hit(ice, COMBAT_NEUTRALDAMAGE)
assert(a == 0 and b == 0)
assert(hit(ice, COMBAT_HEALING) == -300)
kill("Ice Blockade")
kill("Ice Blockade")
ice.health = ice:getMaxHealth() / 2
a, b = hit(ice, COMBAT_NEUTRALDAMAGE)
assert(a == -300 and b == -7)
kill("Ice Horror")
collect(6, 32850, 31519, 32848, 31450, 52341)
lever(p, 32790, 31534)
kill("The Gravedigger")
collect(7, 32782, 31580, 32825, 31568, 52342)
say(p, zallar, "mission")
assert(p.store[roost] == 9)
assert(p.inv[52708] == 4 and p.inv[52709] == 4)
local crypt = Position(32823, 31533, 10)
local previous = p.pos
step(p, crypt, 11553)
assert(p.pos == previous)
assert(actions[52709].onUse(p, p:addItem(52709, 1)))
step(p, crypt, 11553)
assert(p.pos == Position(32936, 31546, 13) and data:get("Unhallowed") == 1)
lever(p, 32866, 31573)
local restoreRandom = math.random
math.random = function()
	return 1
end
for i = 1, 12 do
	tick()
end
math.random = restoreRandom
assert(p.pos == Position(32840, 31638, 15))
kill("Bone Barrier")
step(p, Position(32840, 31632, 15), 37001)
assert(p.pos == Position(32852, 31618, 15))
assert(hit(find("Elyrax's Spirit"), COMBAT_NEUTRALDAMAGE) == 0)
a, b = hit(find("Elyrax's Soulcage"), COMBAT_HOLYDAMAGE)
assert(a == -300 and b == 0)
for _, name in ipairs({ "Elyrax", "Scarith", "Myzareth", "Zharvorin" }) do
	assert(not find("Bone Overlord"))
	kill(name .. "'s Soulcage")
end
tick()
kill("Bone Overlord")
assert(p.store[roost] == 10)
step(p, Position(32858, 31622, 15), 36973)
tick()
say(p, zallar, "reward")
assert(p.store[roost] == 11)
assert(catalog[55].missions[2].description(p):find("1 to the Unhallowed Crypt", 1, true))
for id = 52657, 52661 do
	p.inv[id] = 1
end
p.full = true
say(p, "Dragon Ancestor Spirit", "trade")
assert(p.inv[52657] == 1)
p.full = false
say(p, "Dragon Ancestor Spirit", "trade")
for id = 52657, 52661 do
	assert(p.inv[id] == 0)
end
assert(not next(live))
night = true
math.random = function()
	return 1
end
local wildlife = events.AdaWildlife
failed = "Night Harpy"
wildlife.onThink()
assert(find("Imperial") and not find("Night Harpy"))
failed = nil
now = now + 60
wildlife.onThink()
assert(find("Night Harpy"))
kill("Night Harpy")
night = false
now = now + 601
wildlife.onThink()
assert(not next(live))
dofile(scripts .. "ada_wildlife.lua")
night = true
now = now + 30000
wildlife.onThink()
assert(not next(live))
math.random = random
-- Exercise the existing token exchange with both sides of the balance boundary.
KeywordHandler.new = function()
	return { addKeyword = noop }
end
StdModule = { say = noop }
function MsgContains(message, word)
	return message == word
end
local handler = NpcHandler:new()
function handler:getTopic()
	return self.topic or 0
end
function handler:setTopic(_, topic)
	self.topic = topic
end
NpcHandler.new = function()
	return handler
end
dofile(base .. "npc/ruprecht.lua")
local function buySanta(balance)
	p.inv[6526] = balance
	callbacks.Ruprecht(nil, p, nil, "ancient bonelord santa")
	callbacks.Ruprecht(nil, p, nil, "yes")
end
buySanta(249)
assert(p.inv[6526] == 249 and not p.inv[52725])
buySanta(250)
assert(p.inv[6526] == 0 and p.inv[52725] == 1)
print("Winter 2025 registered callbacks passed")
