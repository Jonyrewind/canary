local quest = "data-otservbr-global/scripts/quests/adventures_of_galthen/"
local actions, movements, events, jobs = {}, {}, {}, {}
local fixtures, grounds, monsters, zones = {}, {}, {}, {}
local globalEvents, callbacks = {}, {}

local function key(pos)
	return ("%d/%d/%d"):format(pos.x, pos.y, pos.z)
end

local methods = {}
function methods:getDistance(other)
	return math.max(math.abs(self.x - other.x), math.abs(self.y - other.y))
end
function methods:sendMagicEffect() end
function methods:isSightClear()
	return true
end
local positionType = {
	__index = methods,
	__eq = function(a, b)
		return key(a) == key(b)
	end,
}
function Position(x, y, z)
	return setmetatable({ x = x, y = y, z = z }, positionType)
end

local function fixture(pos, id)
	local items = fixtures[key(pos)] or {}
	local item = {}
	function item:getId()
		return id
	end
	function item:isItem()
		return true
	end
	function item:transform(replacement)
		items[id] = nil
		id = replacement
		items[id] = self
	end
	items[id] = item
	fixtures[key(pos)] = items
	return item
end

function Tile(pos)
	return {
		getItemById = function(_, id)
			return (fixtures[key(pos)] or {})[id]
		end,
		getGround = function()
			local id = grounds[key(pos)]
			return id and fixture(pos, id)
		end,
		isWalkable = function()
			for _, monster in pairs(monsters) do
				if monster:getPosition() == pos then
					return false
				end
			end
			return true
		end,
		hasFlag = function()
			return false
		end,
	}
end

function Action()
	return {
		position = function(self, pos)
			self.key = key(pos)
		end,
		id = function(self, id)
			self.key = id
		end,
		register = function(self)
			assert(not actions[self.key])
			actions[self.key] = self.onUse
		end,
	}
end
function MoveEvent()
	local event = Action()
	local positions = {}
	function event:position(position)
		positions[#positions + 1] = key(position)
	end
	function event:type() end
	function event:register()
		for _, position in ipairs(positions) do
			assert(not movements[position])
			movements[position] = self.onStepIn
		end
	end
	return event
end
function CreatureEvent(name)
	return {
		register = function(self)
			assert(not events[name])
			events[name] = self
		end,
	}
end
function GlobalEvent(name)
	return {
		interval = function() end,
		register = function(self)
			globalEvents[name] = self
		end,
	}
end
function EventCallback(name)
	return {
		register = function(self)
			callbacks[name] = self
		end,
	}
end
function Condition()
	return { setParameter = function() end }
end
function addEvent(callback, _, ...)
	jobs[#jobs + 1] = { callback = callback, args = { ... } }
	return #jobs
end
function stopEvent(id)
	jobs[id].stopped = true
end

local nextId, failSpawn, hits, now = 0, nil, {}, 0
COMBAT_HEALING, COMBAT_ENERGYDAMAGE, COMBAT_PHYSICALDAMAGE, COMBAT_NONE = 1, 2, 3, 0
os.time = function()
	return now
end
math.random = function()
	return 1
end
Game = {}
GlobalStorage = { IksupanSouthKeyChest = 65043 }
local globalStorage = {}
function Game.getStorageValue(id)
	return globalStorage[id]
end
function Game.setStorageValue(id, value)
	globalStorage[id] = value
end
GlobalBosses = {}
local monsterDefinitions = {}
function Game.createMonsterType(name)
	return {
		register = function(_, definition)
			monsterDefinitions[name] = definition
		end,
	}
end
function Game.createMonster(name, pos)
	if name == failSpawn then
		return nil
	end
	nextId = nextId + 1
	local id = nextId
	local spawn = pos
	local definition = monsterDefinitions[name]
	local monster = { events = {}, health = definition and definition.health or 1 }
	function monster:getId()
		return id
	end
	function monster:getName()
		return name
	end
	function monster:getPosition()
		return pos
	end
	function monster:getSpawnPosition()
		return spawn
	end
	function monster:getPlayer() end
	function monster:getMaster() end
	function monster:isRemoved()
		return not monsters[id]
	end
	function monster:setDropLoot(enabled)
		self.dropLoot = enabled
	end
	function monster:teleportTo(destination)
		pos = destination
	end
	function monster:registerEvent(event)
		self.events[event] = true
	end
	function monster:getHealth()
		return self.health
	end
	function monster:getMaxHealth()
		return definition and definition.maxHealth or 9000
	end
	function monster:addHealth(amount)
		self.health = self.health + amount
	end
	function monster:setReward(enabled)
		GlobalBosses[id] = enabled or nil
	end
	function monster:remove()
		monsters[id] = nil
	end
	function monster:say() end
	monsters[id] = monster
	if name == "Mitmah Vanguard" or (definition and definition.flags.rewardBoss) then
		monster:setReward(true)
	end
	for _, event in ipairs(definition and definition.events or {}) do
		monster:registerEvent(event)
	end
	return monster
end
function Monster(id)
	return monsters[id]
end
function Game.createItem(id, _, position)
	return fixture(position, id)
end
function doTargetCombatHealth(_, target)
	hits[#hits + 1] = target
end

local player = { data = {}, location = Position(34038, 31725, 10), idols = 0, addons = {}, level = 150 }
local visitor
function Game.getSpectators(pos, _, _, minX, maxX, minY, maxY)
	local p = player.location
	if p.z == pos.z and p.x >= pos.x - minX and p.x <= pos.x + maxX and p.y >= pos.y - minY and p.y <= pos.y + maxY then
		return { player, visitor }
	end
	return {}
end
function player:getPlayer()
	return self
end
function player:isPlayer()
	return true
end
function player:getMaster() end
function player:getGuid()
	return 1
end
function player:getLevel()
	return self.level
end
function player:getPosition()
	return self.location
end
function player:teleportTo(pos)
	self.location = pos
	return true
end
function player:kv()
	return {
		scoped = function()
			return {
				set = function(_, name, value)
					self.data[name] = value
				end,
				get = function(_, name)
					return self.data[name]
				end,
			}
		end,
	}
end
function player:getBosstiaryKills()
	return 0
end
function player:getSex()
	return 1
end
function player:hasOutfit(_, addon)
	return addon == 1 and self.hasFirstAddon
end
player.inventory = {}
function player:getItemCount(id)
	return self.inventory[id] or 0
end
function player:addItem(id, amount)
	self.inventory[id] = self:getItemCount(id) + (amount or 1)
	if id == 40578 then
		self.idols = self.inventory[id]
	end
	return true
end
function player:addOutfitAddon(lookType, addon)
	self.addons[lookType] = addon
end
function player:addAchievement(name)
	self.achievement = name
end
function player:addCondition()
	self.rooted = true
end
function player:sendCancelMessage() end
function player:sendTextMessage() end

local talk
function Game.createNpcType()
	return { register = function() end }
end
function Player(creature)
	return creature
end
function MsgContains(message, keyword)
	return message == keyword
end
KeywordHandler = { new = function() end }
FocusModule = { new = function() end }
NpcHandler = {
	new = function()
		return {
			setCallback = function(_, _, callback)
				talk = callback
			end,
			checkInteraction = function()
				return true
			end,
			say = function() end,
			addModule = function() end,
			setMessage = function() end,
		}
	end,
}

function Zone(name)
	if zones[name] then
		return zones[name]
	end
	local zone = {}
	zones[name] = zone
	function zone:addArea(from, to)
		self.from, self.to = from, to
	end
	function zone:blockFamiliars() end
	function zone:setRemoveDestination() end
	function zone:isInZone(pos)
		local from, to = self.from, self.to
		return pos.z == from.z and pos.x >= from.x and pos.x <= to.x and pos.y >= from.y and pos.y <= to.y
	end
	function zone:getPlayers()
		return self:isInZone(player.location) and { player } or {}
	end
	function zone:getMonsters()
		local result = {}
		for _, monster in pairs(monsters) do
			if self:isInZone(monster:getPosition()) then
				result[#result + 1] = monster
			end
		end
		return result
	end
	function zone:removeMonsters()
		for _, monster in ipairs(self:getMonsters()) do
			monster:remove()
		end
	end
	return zone
end

Teleport = {}
configManager = {
	getNumber = function()
		return 60
	end,
}
configKeys = {}
function toKey(name)
	return name:lower():gsub(" ", "-")
end
dofile("data/libs/functions/boss_lever.lua")
dofile("data/libs/functions/teleport.lua")

function BossLever:onUse()
	if self.onUseExtra(player) == false then
		return
	end
	self.lever = {
		getPlayers = function()
			return { player }
		end,
	}
	if self.createBoss() then
		player:teleportTo(self.playerPositions[1].teleport)
	end
end

local function count(name)
	local n, last = 0, nil
	for _, monster in pairs(monsters) do
		if monster:getName() == name then
			n, last = n + 1, monster
		end
	end
	return n, last
end

local function death(monster, event)
	assert(monster.events[event])
	events[event].onDeath(monster)
	monster:remove()
end

dofile("data-otservbr-global/lib/quests/iksupan_part_two.lua")
dofile("data-otservbr-global/npc/archivists_echo.lua")
dofile(quest .. "actions_iksupan_entrance.lua")
dofile(quest .. "actions_iksupan_undercity.lua")
dofile(quest .. "actions_iksupan_waterways.lua")
dofile(quest .. "actions_iksupan_reservoir.lua")
dofile(quest .. "actions_iksupan_sanctuary.lua")
dofile(quest .. "movements_iksupan_last_stand.lua")
dofile(quest .. "actions_ahau.lua")
dofile(quest .. "actions_mitmah_vanguard.lua")
dofile(quest .. "creaturescripts_crossed_spears.lua")
dofile("data-otservbr-global/monster/bosses/atab.lua")

local entrance = Position(32728, 32878, 7)
assert(not actions[key(entrance)](player))
fixture(entrance, 39815)
player.level = 149
assert(actions[key(entrance)](player))
assert(player.location == Position(34038, 31725, 10))
player.level = 150
assert(actions[key(entrance)](player))
assert(player.location == Position(34015, 31890, 8))

local flame = Position(34036, 31728, 10)
fixture(flame, 1959)
assert(movements[key(flame)](player, nil, flame) and player.location == Position(33998, 31724, 9))
assert(talk(nil, player, nil, "yes") and not player.data["part-two-started"])

local lever = Position(34038, 31714, 10)
local amphora = Position(34000, 31693, 10)
local urn = fixture(amphora, 30927)
fixture(Position(34011, 31694, 10), 30927)
fixture(Position(34017, 31704, 10), 30927)
assert(actions[key(lever)]() == false)
fixture(lever, 33017)
local decoration = fixture(lever, 15487)
failSpawn = "Cursed Ape"
actions[key(lever)](player, decoration)
assert(count("Ahau") == 0 and not next(GlobalBosses))
failSpawn = nil
actions[key(lever)](player, decoration)
assert(count("Cursed Ape") == 2)
local _, ahau = count("Ahau")
local revival = "IksupanAhauRevival"
assert(ahau.events[revival])
local prepareDeath = events[revival].onPrepareDeath
local charges = 2
local chisel = {
	remove = function()
		charges = charges - 1
		return true
	end,
}
assert(actions[40522](player, chisel, nil, urn, amphora))
assert(not actions[40522](player, chisel, nil, urn, amphora) and charges == 1)
for _ = 1, 2 do
	ahau.health = 1
	assert(not prepareDeath(ahau) and ahau:getHealth() == 9000)
end
assert(prepareDeath(ahau) and #hits == 2)
local completion = "IksupanAhauDefeated"
death(ahau, completion)
events[completion].onDeath(ahau)
assert(count("Cursed Ape") == 0 and urn:getId() == 30927 and player.idols == 1)
assert(movements[key(flame)](player, nil, flame) and player.location == Position(33998, 31724, 9))
assert(talk(nil, player, nil, "yes") and player.data["part-two-started"])
local start = Position(34073, 31673, 9)
player:teleportTo(start)
assert(movements[key(start)](player, nil, start, flame) and player.data["trap-steps"] == 3)
local trap = Position(34072, 31663, 9)
assert(movements[key(trap)](player, nil, trap) and player.data["trap-steps"] == 3)
fixture(trap, 44530)
player:teleportTo(trap)
assert(movements[key(trap)](player, nil, trap) and player.data["trap-steps"] == 2)
assert(movements[key(trap)](player, nil, trap) and player.data["trap-steps"] == 1)
assert(movements[key(trap)](player, nil, trap) and player.location == Position(34073, 31673, 9) and player.data["trap-steps"] == 3)
local passage = Position(34073, 31671, 9)
assert(not movements[key(passage)](player, nil, passage))
fixture(passage, 44530)
assert(movements[key(passage)](player, nil, passage) and player.location == Position(34038, 31725, 10))

local waterwaysEntrance = Position(34077, 31580, 10)
local waterwaysReturn = Position(34072, 31539, 9)
local undercityLanding = Position(34078, 31580, 10)
local waterwaysLanding = Position(34074, 31540, 9)
player:teleportTo(undercityLanding)
assert(actions[key(waterwaysEntrance)](player) == false and player.location == undercityLanding)
local stonework = fixture(waterwaysEntrance, 23140)
fixture(waterwaysEntrance, 33017)
assert(actions[key(waterwaysEntrance)](player, stonework) and player.location == waterwaysLanding)
assert(actions[key(waterwaysReturn)](player) == false and player.location == waterwaysLanding)
fixture(waterwaysReturn, 33017)
assert(actions[key(waterwaysReturn)](player) and player.location == undercityLanding)

actions[key(lever)]()
local _, secondAhau = count("Ahau")
assert(prepareDeath(ahau))
for _ = 1, 3 do
	assert(not prepareDeath(secondAhau))
end
assert(prepareDeath(secondAhau))
death(secondAhau, completion)
assert(player.idols == 1)

local atab = "Atab"
local vaultDeath = events.IksupanAtabDefeated.onDeath
local vaultHit = events.IksupanAtabCharge.onHealthChange
local vaultThink = events.IksupanAtabCombat.onThink
local keeperCamp = Position(34008, 31591, 10)
local publicKeeper = Game.createMonster(atab, keeperCamp)
assert(publicKeeper.events.IksupanAtabDefeated and publicKeeper.events.IksupanAtabCharge and publicKeeper.events.IksupanAtabCombat)
player:teleportTo(keeperCamp)
local beforeBurst = #hits
local primary, primaryType, secondary, secondaryType = vaultHit(publicKeeper, player, -999, COMBAT_PHYSICALDAMAGE, -350, COMBAT_ENERGYDAMAGE)
assert(primary == -999 and primaryType == COMBAT_PHYSICALDAMAGE and secondary == -350 and secondaryType == COMBAT_ENERGYDAMAGE)
vaultHit(publicKeeper, player, -400, COMBAT_ENERGYDAMAGE, -40, COMBAT_PHYSICALDAMAGE)
vaultHit(publicKeeper, player, 5000, COMBAT_HEALING, 0, COMBAT_NONE)
assert(vaultThink(publicKeeper))
now = 4
assert(vaultThink(publicKeeper) and #hits == beforeBurst)
vaultHit(publicKeeper, player, -200, COMBAT_ENERGYDAMAGE, -250, COMBAT_ENERGYDAMAGE)
assert(vaultThink(publicKeeper))
now = 6
assert(vaultThink(publicKeeper) and #hits == beforeBurst)
player:teleportTo(Position(34013, 31591, 10))
now = 7
assert(vaultThink(publicKeeper) and #hits == beforeBurst)
player:teleportTo(keeperCamp)
vaultHit(publicKeeper, player, 0, COMBAT_NONE, -1200, COMBAT_ENERGYDAMAGE)
assert(vaultThink(publicKeeper))
publicKeeper:teleportTo(Position(34013, 31591, 10))
now = 10
assert(vaultThink(publicKeeper) and #hits == beforeBurst + 1 and hits[#hits] == player)
publicKeeper:teleportTo(Position(34021, 31591, 10))
assert(vaultThink(publicKeeper) and publicKeeper:isRemoved() and player:getItemCount(44673) == 0)
assert(not GlobalBosses[publicKeeper:getId()])
assert(vaultThink(publicKeeper) and #hits == beforeBurst + 1)

local trialDoor = Position(34035, 31567, 10)
local vaultDoor = Position(34043, 31567, 10)
local vaultCrate = Position(34039, 31562, 10)
fixture(trialDoor, 40458)
fixture(vaultDoor, 40458)
grounds[key(vaultCrate)] = 44578
assert(globalEvents.IksupanVaultFixtures.onStartup())
assert(actions[key(vaultDoor)](player) and player:getItemCount(44673) == 0)
player.hasFirstAddon = true
assert(IksupanPartTwo.resetTrapCounter(player) == 99)
publicKeeper = Game.createMonster(atab, keeperCamp)
publicKeeper.health = publicKeeper:getMaxHealth() / 2
player:teleportTo(keeperCamp)
visitor = {}
vaultHit(publicKeeper, player, -150, COMBAT_PHYSICALDAMAGE, 0, COMBAT_NONE)
assert(vaultThink(publicKeeper) and not publicKeeper:isRemoved() and player.location == keeperCamp)
visitor = nil
failSpawn = atab
vaultHit(publicKeeper, player, -150, COMBAT_PHYSICALDAMAGE, 0, COMBAT_NONE)
assert(vaultThink(publicKeeper) and not publicKeeper:isRemoved() and player.location == keeperCamp)
failSpawn = nil
vaultHit(publicKeeper, player, -150, COMBAT_PHYSICALDAMAGE, 0, COMBAT_NONE)
assert(vaultThink(publicKeeper) and publicKeeper:isRemoved() and player.location == Position(34042, 31564, 10))
assert(count(atab) == 1 and player:getItemCount(44673) == 0 and not GlobalBosses[publicKeeper:getId()])
local _, expiredKeeper = count(atab)
assert(expiredKeeper:getHealth() == 8100 and GlobalBosses[expiredKeeper:getId()])
now = 310
assert(globalEvents.IksupanVaultTrialTimeout.onThink() and count(atab) == 0 and not GlobalBosses[expiredKeeper:getId()])
assert(vaultDeath(expiredKeeper, nil, nil, player) and player:getItemCount(44673) == 0)
assert(actions[key(trialDoor)](player) and count(atab) == 1)
local _, keeper = count(atab)
assert(keeper.dropLoot ~= false and vaultDeath(keeper, nil, nil, player) and player:getItemCount(44673) == 1)
keeper:remove()
player.inventory[44673] = nil
player:teleportTo(keeperCamp)
local untrackedAtab = Game.createMonster(atab, Position(34009, 31591, 10))
assert(vaultDeath(untrackedAtab, nil, nil, player) and player:getItemCount(44673) == 0)
untrackedAtab:setReward(false)
untrackedAtab:remove()
publicKeeper = Game.createMonster(atab, keeperCamp)
assert(vaultDeath(publicKeeper, nil, nil, player) and player:getItemCount(44673) == 1)
publicKeeper:remove()
now = 600
assert(actions[key(vaultCrate)](player) and player:getItemCount(44674) == 0)
Game.setStorageValue(GlobalStorage.IksupanSouthKeyChest, 3)
assert(actions[key(vaultCrate)](player) and player:getItemCount(44674) == 1)
assert(actions[key(vaultCrate)](player) and player:getItemCount(44674) == 1)

local branches = {
	{ "north", Position(34072, 31537, 9), Position(34072, 31532, 9), 8363, Position(34072, 31533, 9), Position(34072, 31531, 9), Position(34071, 31479, 9) },
	{ "east", Position(34074, 31539, 9), Position(34079, 31539, 9), 8361, Position(34078, 31539, 9), Position(34080, 31539, 9), Position(34083, 31496, 9) },
	{ "south", Position(34072, 31541, 9), Position(34072, 31545, 9), 8363, Position(34072, 31544, 9), Position(34072, 31546, 9), Position(34072, 31597, 9) },
	{ "west", Position(34070, 31539, 9), Position(34064, 31539, 9), 8361, Position(34065, 31539, 9), Position(34063, 31539, 9), Position(34014, 31538, 9) },
}
assert(actions[key(waterwaysEntrance)](player))
for i, branch in ipairs(branches) do
	local name, selector, door, id, hub, passage, repair = unpack(branch)
	fixture(selector, 2772)
	fixture(door, i % 2 == 0 and id + 1 or id)
	fixture(repair, 33017)
	player:teleportTo(hub)
	assert(actions[key(door)](player) and player.location == hub)
	assert(actions[key(repair)](player) and not player.data["pipe-" .. name])
	assert(actions[key(selector)](player))
	assert(actions[key(door)](player) and player.location == passage)
	assert(actions[key(repair)](player) and player.data["pipe-" .. name])
	assert(actions[key(repair)](player) and player.data["pipe-" .. name])
	assert(actions[key(door)](player) and player.location == hub)
end
assert(not player.data["seal-west"])
assert(actions[key(waterwaysReturn)](player) and player:getItemCount(44675) == 0)
local ornateCase = Position(34007, 31617, 10)
fixture(ornateCase, 6104)
assert(actions[key(ornateCase)](player) and player:getItemCount(44675) == 1)
assert(actions[key(ornateCase)](player) and player:getItemCount(44675) == 1)

local gate = Position(34070, 31445, 11)
local southLanding = Position(34070, 31446, 11)
fixture(gate, 44700)
player:teleportTo(southLanding)
assert(actions[key(gate)](player) and player.location == southLanding)

local intake = Position(34071, 31551, 11)
local leftBasin = Position(34069, 31527, 11)
local rightBasin = Position(34074, 31527, 11)
local receivingTile = Position(34069, 31528, 11)
local pigment = Position(34068, 31526, 11)
local bridge = Position(34070, 31523, 11)
local southBank = Position(34070, 31524, 11)
fixture(bridge, 15059)
player:teleportTo(bridge)
assert(movements[key(bridge)](player, nil, bridge, southBank) and player.location == southBank)
grounds[key(intake)] = 38068
grounds[key(leftBasin)] = 38067
grounds[key(rightBasin)] = 38069
grounds[key(pigment)] = 38069
assert(globalEvents.IksupanReservoirFixtures.onStartup())
local bucket = Tile(intake):getItemById(7142)
assert(bucket)
local chalices = 2
local chalice = {
	remove = function()
		chalices = chalices - 1
		return true
	end,
}
player:teleportTo(intake)
failSpawn = "Ancient Ugly Monster"
assert(not actions[44432](player, chalice, nil, bucket, intake))
assert(chalices == 2 and count("Ritualwater") == 0)
failSpawn = nil
assert(actions[44432](player, chalice, nil, bucket, intake) and chalices == 1)
local _, staleWisp = count("Ritualwater")
now = 900
assert(globalEvents.IksupanReservoirWatchdog.onThink() and count("Ritualwater") == 0)
assert(movements[key(receivingTile)](staleWisp, nil, receivingTile) and not player.data["reservoir-cleared"])
assert(actions[44432](player, chalice, nil, bucket, intake) and chalices == 0)
local _, wisp = count("Ritualwater")
local push = callbacks.IksupanReservoirPush.playerOnMoveCreature
assert(not push(player, wisp, wisp:getPosition(), southLanding))
assert(push(player, wisp, wisp:getPosition(), receivingTile))
player:teleportTo(receivingTile)
wisp:teleportTo(receivingTile)
assert(movements[key(receivingTile)](wisp, nil, receivingTile))
assert(player.data["reservoir-cleared"] and count("Cursed Ape") == 3 and count("Ritualwater") == 0)
player:teleportTo(bridge)
assert(movements[key(bridge)](player, nil, bridge, southBank) and player.location == bridge)
assert(actions[key(pigment)](player) and player:getItemCount(44434) == 1)

local brushCount = 1
local brush = {
	remove = function()
		brushCount = brushCount - 1
		return true
	end,
}
local northPanel = Position(34025, 31474, 11)
fixture(northPanel, 4024)
assert(actions[key(northPanel)](player) and not player.data["seal-north"])
for _, door in ipairs({
	{ Position(34008, 31611, 10), 8363 },
	{ Position(34002, 31618, 10), 8362 },
	{ Position(34007, 31622, 10), 8364 },
}) do
	local target = fixture(door[1], door[2])
	assert(actions[44433](player, brush, nil, target, door[1]))
	assert(actions[44433](player, brush, nil, target, door[1]))
end
assert(brushCount == 0 and not player.data["seal-north"])
assert(actions[key(northPanel)](player) and player:getItemCount(44672) == 1)
player:teleportTo(southLanding)
player.inventory[44673] = nil
assert(actions[key(gate)](player) and player.location == southLanding)
player.inventory[44673] = 1
assert(actions[key(gate)](player) and player.location == Position(34071, 31440, 11))

now = 0
local vanguardLever = Position(34047, 31431, 11)
local vanguard = "Mitmah Vanguard"
fixture(vanguardLever, 33017)
failSpawn = "Mitmah Seer"
actions[key(vanguardLever)]()
assert(count(vanguard) == 0 and count("Mitmah Scout") == 0)
failSpawn = nil
actions[key(vanguardLever)]()
local _, boss = count(vanguard)
assert(count("Mitmah Scout") == 2 and count("Mitmah Seer") == 1 and count("Iks Yapunac") == 1)
local pulse = "IksupanVanguardPulse"
assert(boss.events[pulse])
now = 16
assert(events[pulse].onThink(boss) and player.rooted)
player:teleportTo(Position(34061, 31408, 11))
local beforePulse = #hits
now = 18
assert(events[pulse].onThink(boss) and #hits == beforePulse + 1)
BossLever[vanguard:lower()].onTimeout()
assert(count(vanguard) == 0 and not GlobalBosses[boss:getId()] and not player.achievement)
actions[key(vanguardLever)]()
local _, nextBoss = count(vanguard)
events.IksupanVanguardDefeated.onDeath(boss)
assert(not player.achievement)
death(nextBoss, "IksupanVanguardDefeated")
assert(player.achievement == "Museum Goer" and player.addons[1597] == 2 and player.addons[1598] == 2)

local fire = Position(33977, 31843, 8)
local killed = {
	getPosition = function()
		return fire
	end,
}
local trigger = events.IksupanCrossedSpearsKill.onDeath
local wave, rare = "Iks Churrascan", "Iks Ahpututu"
assert(trigger(killed, nil, player) and count(wave) == 0)
for _, id in ipairs({ 10965, 10966, 1997 }) do
	fixture(fire, id)
end
now = 90
assert(trigger(killed, nil, player) and count(wave) == 0)
now = 0
failSpawn = wave
assert(trigger(killed, nil, player) and count(wave) == 0)
failSpawn = nil
assert(trigger(killed, nil, player) and count(wave) == 5)
local firstTimeout = jobs[#jobs]
local _, first = count(wave)
death(first, "IksupanCrossedSpearsWave")
firstTimeout.callback(unpack(firstTimeout.args))
assert(count(wave) == 0 and count(rare) == 0)
assert(trigger(killed, nil, player) and count(wave) == 5)
firstTimeout.callback(unpack(firstTimeout.args))
assert(count(wave) == 5)
local nextTimeout = jobs[#jobs]
for _ = 1, 5 do
	local _, monster = count(wave)
	death(monster, "IksupanCrossedSpearsWave")
end
assert(count(rare) == 1 and nextTimeout.stopped)
nextTimeout.callback(unpack(nextTimeout.args))
assert(trigger(killed, nil, player) and count(wave) == 0)
local _, spawnedRare = count(rare)
death(spawnedRare, "IksupanCrossedSpearsRare")
assert(trigger(killed, nil, player) and count(wave) == 5)
local _, lateKill = count(wave)
now = 15
death(lateKill, "IksupanCrossedSpearsWave")
assert(count(wave) == 0 and count(rare) == 0)
