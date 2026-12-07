local dataRoot = "data-otservbr-global/"
local questRoot = dataRoot .. "scripts/quests/grave_danger_quest/"
dofile(dataRoot .. "lib/core/storages.lua")
dofile(dataRoot .. "lib/quests/grave_danger.lua")

COMBAT_HEALING = 1
COMBAT_FIREDAMAGE = 2
COMBAT_ICEDAMAGE = 3
COMBAT_LIFEDRAIN = 4
COMBAT_DROWNDAMAGE = 5
COMBAT_DEATHDAMAGE = 6
COMBAT_EARTHDAMAGE = 7

local storage = Storage.Quest.U12_20.GraveDanger
local registered = {}
local lastAction, lastMovement
local scriptObject = {
	register = function() end,
	setParameter = function() end,
	setArea = function() end,
	setCallback = function() end,
	name = function() end,
	words = function() end,
	id = function() end,
	aid = function() end,
	position = function() end,
	needDirection = function() end,
	needTarget = function() end,
	needLearn = function() end,
	isAggressive = function() end,
}
function CreatureEvent(name)
	local event = setmetatable({}, { __index = scriptObject })
	registered[name] = event
	return event
end
function MoveEvent()
	lastMovement = setmetatable({}, { __index = scriptObject })
	return lastMovement
end
function Action()
	lastAction = setmetatable({}, { __index = scriptObject })
	return lastAction
end
Spell, Combat = MoveEvent, MoveEvent
function createCombatArea() end

local posMethods = {
	sendMagicEffect = function() end,
	getDistance = function(self, other)
		return math.max(math.abs(self.x - other.x), math.abs(self.y - other.y), math.abs(self.z - other.z))
	end,
}
local posMeta = {
	__index = posMethods,
	__eq = function(a, b)
		return a.x == b.x and a.y == b.y and a.z == b.z
	end,
}
function Position(x, y, z)
	return setmetatable({ x = x, y = y, z = z }, posMeta)
end
local tiles = {}
local floorItems = {}
local function key(position) return position.x .. "/" .. position.y .. "/" .. position.z end
function Tile(position)
	return {
		isWalkable = function() return true end,
		getItemById = function(_, id)
			return floorItems[key(position)] and floorItems[key(position)].id == id and floorItems[key(position)] or tiles[key(position)] == id and { itemid = id } or nil
		end,
		getItems = function()
			local item = floorItems[key(position)]
			return item and { item } or nil
		end,
	}
end

local player = { data = {}, location = Position(33443, 31541, 13) }
function player:getId() return 1 end
function player:getGuid() return 100 end
function player:isPlayer() return true end
function player:removeCondition() self.condition = nil end
function player:getCondition() return self.condition end
function player:addCondition(condition) self.condition = condition return true end
function player:unregisterEvent() end
function player:sendTextMessage() end
function player:getPlayer() return self end
function player:getPosition() return self.location end
function player:getStorageValue(key) return self.data[key] or -1 end
function player:setStorageValue(key, value) self.data[key] = value end

local zones = {}
BossLever = {}
for _, name in ipairs({ "king zelos", "sir nictros", "earl osam", "lord azaram", "scarlett etzel" }) do
	local zone = {
		getPlayers = function() return { player } end,
		isInZone = function() return true end,
		sendTextMessage = function() end,
		removePlayers = function(self) self.evacuated = true end,
	}
	zones[name] = zone
	BossLever[name] = {
		name = name,
		timeAfterKill = 60,
		getZone = function() return zone end,
		scheduleExit = function(self, delay) self.exitDelay = delay end,
	}
end

local time = 0
local nextEvent = 0
local queued = {}
os.time = function() return math.floor(time / 1000) end
function addEvent(callback, delay, ...)
	nextEvent = nextEvent + 1
	queued[nextEvent] = { at = time + delay, callback = callback, args = { ... } }
	return nextEvent
end
function stopEvent(id) queued[id] = nil end
local function advance(ms)
	local limit = time + ms
	while true do
		local first, event
		for id, candidate in pairs(queued) do
			if candidate.at <= limit and (not event or candidate.at < event.at or (candidate.at == event.at and id < first)) then
				first, event = id, candidate
			end
		end
		if not event then
			time = limit
			return
		end
		queued[first] = nil
		time = event.at
		event.callback(unpack(event.args))
	end
end

local created = {}
local blocked
local nextId = 100
local monsterMethods = {
	isMonster = function() return true end,
	getStorageValue = function(self, key) return self.storage[key] end,
	setStorageValue = function(self, key, value) self.storage[key] = value end,
	getId = function(self) return self.id end,
	getHealth = function(self) return self.health end,
	getMaxHealth = function(self) return self.maxHealth or 100000 end,
	setMaxHealth = function(self, health) self.maxHealth = health end,
	getPosition = function(self) return self.position end,
	teleportTo = function(self, position) self.position = position end,
	setType = function(self, name, restore)
		self.name = name
		if restore then self.health = name == "Azaram's Soul" and 1 or self:getMaxHealth() end
	end,
	setMoveLocked = function(self, locked) self.locked = locked end,
	getDeath = function(self) return self.event end,
	setHealth = function(self, health) self.health = health end,
	remove = function(self) created[self.id] = nil end,
	say = function() end,
}
function monsterMethods:registerEvent(event)
	if registered[event] and registered[event].onDeath then
		self.event = event
	end
	return true
end
local function kill(monster, event)
	monster.health = 0
	local handler = assert(registered[event or monster:getDeath()])
	handler.onDeath(monster)
	created[monster.id] = nil
	return handler
end
function monsterMethods:addHealth(amount)
	self.health = math.min(self:getMaxHealth(), self.health + amount)
	if self.health <= 0 then
		kill(self)
	end
end
function Monster(id) return created[id] end
Game = {
	createItem = function(id, _, position)
		local item = { id = id, data = {} }
		function item:getId() return self.id end
		function item:setCustomAttribute(attribute, value) self.data[attribute] = value end
		function item:getCustomAttribute(attribute) return self.data[attribute] end
		function item:remove() floorItems[key(position)] = nil return true end
		floorItems[key(position)] = item
		return item
	end,
	createMonster = function(name, position)
		if blocked == name then
			return nil
		end
		nextId = nextId + 1
		local monster = setmetatable({ id = nextId, name = name, position = position, storage = {}, health = 100000 }, { __index = monsterMethods })
		created[nextId] = monster
		return monster
	end,
}
function onDeathForDamagingPlayers(creature, callback) callback(creature, player) end
function doTargetCombatHealth(_, target, _, amount)
	if target:isMonster() then
		target:addHealth(amount)
	end
end
function player:isMonster() return false end

CONDITION_GREATERHEX = 7
CONDITION_LESSERHEX = 8
CONDITION_PARAM_STAT_MAXHITPOINTSPERCENT = 9
CONDITION_PARAM_SUBID = 10
CONDITION_PARAM_TICKS = 11
function Condition()
	return { setParameter = function(self, parameter, value) self[parameter] = value end }
end

dofile(questRoot .. "creaturescripts_king_zelos.lua")
local cleanse = lastMovement
dofile(questRoot .. "spell_grave_danger_lesser_hex.lua")
dofile(questRoot .. "actions_grave_sanctify.lua")
local sanctify, visit = lastAction, lastMovement
dofile(questRoot .. "creaturescripts_earl_osam.lua")
dofile(questRoot .. "creaturescripts_lord_azaram.lua")
dofile(questRoot .. "cobra_bastion/creaturescripts_scarlett.lua")
dofile(questRoot .. "creaturescripts_sir_baeloc_health.lua")

-- Existing flags count before a migration and repeated visits do not increment twice.
player:setStorageValue(storage.Graves.Edron, 1)
GraveDanger.startQuest(player)
assert(GraveDanger.countGraves(player) == 1)
assert(GraveDanger.completeGrave(player, storage.Graves.Ghostlands))
assert(not GraveDanger.completeGrave(player, storage.Graves.Ghostlands))
assert(player:getStorageValue(storage.Graves.Progress) == 2)
local cathedral = Position(32644, 32394, 8)
local decoration = { itemid = 777 }
assert(sanctify.onUse(player, nil, nil, decoration, cathedral))
assert(player:getStorageValue(storage.Graves.DarkCathedral) == 0)
tiles[key(cathedral)] = 31112
assert(sanctify.onUse(player, nil, nil, decoration, cathedral))
assert(player:getStorageValue(storage.Graves.DarkCathedral) == 1)
local folda = Position(32012, 31558, 7)
tiles[key(folda)] = 31116
assert(visit.onStepIn(player, nil, Position(32012, 31564, 7)))
assert(player:getStorageValue(storage.Graves.IceIslands) == 1)

local hexHealing = registered.GraveDangerLesserHexHealing
player.condition = {}
local healingPrimary, _, healingSecondary = hexHealing.onHealthChange(player, nil, 90, COMBAT_HEALING, 46, COMBAT_HEALING)
assert(healingPrimary == 45 and healingSecondary == 23)
player.condition = nil
healingPrimary = hexHealing.onHealthChange(player, nil, 90, COMBAT_HEALING, 0, COMBAT_HEALING)
assert(healingPrimary == 90)

assert(GraveDanger.hitDamage(-48, COMBAT_ICEDAMAGE, -17, COMBAT_FIREDAMAGE) == 65)
assert(GraveDanger.hitDamage(0, COMBAT_ICEDAMAGE, -17, COMBAT_FIREDAMAGE) == 17)
assert(GraveDanger.hitDamage(50, COMBAT_HEALING, 0, COMBAT_FIREDAMAGE) == 0)

blocked = "Magnor Mournbringer"
assert(not GraveDanger.startZelos())
assert(not GraveDanger.room("king zelos"))
assert(not next(created))
blocked = nil

assert(GraveDanger.startZelos())
local failedAttempt = GraveDanger.room("king zelos")
kill(Monster(failedAttempt.liches.nargol))
advance(1)
local expiredMass = failedAttempt.mass
assert(expiredMass and Monster(expiredMass))
local staleCallback
for _, event in pairs(queued) do
	if event.args[1] == expiredMass then
		staleCallback = event
		break
	end
end
assert(staleCallback)
advance(30000)
assert(Monster(failedAttempt.liches.nargol) and not failedAttempt.cleared.nargol)
GraveDanger.endRoom("king zelos")
assert(not next(created))

assert(GraveDanger.startZelos())
local ritual = GraveDanger.room("king zelos")
staleCallback.callback(unpack(staleCallback.args))
assert(ritual.liches.nargol and not ritual.cleared.nargol)

local fetters = {}
for id, add in pairs(ritual.adds) do
	if add.name == "Fetter" then table.insert(fetters, id) end
end
local rewar = Monster(ritual.liches.rewar)
local primary, _, secondary = registered.rewar_the_bloody.onHealthChange(rewar, player, -50, COMBAT_FIREDAMAGE, -31, COMBAT_ICEDAMAGE)
assert(primary == 0 and secondary == 0)
for _, id in ipairs(fetters) do kill(Monster(id)) end
primary, _, secondary = registered.rewar_the_bloody.onHealthChange(rewar, player, -50, COMBAT_FIREDAMAGE, -31, COMBAT_ICEDAMAGE)
assert(primary == -50 and secondary == -31)
kill(rewar)
kill(Monster(ritual.liches.red))
kill(Monster(ritual.liches.nargol))
advance(1)
local mass = Monster(ritual.mass)
local massDeath = kill(mass)
massDeath.onDeath(mass)
assert(not ritual.king)
kill(Monster(ritual.liches.magnor))
advance(1)
local firstShard = Monster(next(ritual.shards))
local shardHealth = registered.GraveDangerMagnorDamage
shardHealth.onHealthChange(firstShard, player, 0, COMBAT_ICEDAMAGE, -750, COMBAT_FIREDAMAGE)
for id in pairs(ritual.shards) do
	if id ~= firstShard.id then assert(Monster(id).health == 99250) end
end
advance(360000)
shardHealth.onHealthChange(firstShard, player, -65000, COMBAT_ICEDAMAGE, -35000, COMBAT_FIREDAMAGE)
kill(firstShard)
advance(1)
local king = Monster(ritual.king)
assert(king and ritual.damageMultiplier == 0.5)
primary, _, secondary = registered.zelos_damage.onHealthChange(king, player, -50, COMBAT_FIREDAMAGE, -30, COMBAT_ICEDAMAGE)
assert(primary == -25 and secondary == -15)
onZelosHexHit(king, player)
assert(player.condition[CONDITION_PARAM_STAT_MAXHITPOINTSPERCENT] == 40)
local vortex = Position(33443, 31539, 13)
cleanse.onStepIn(player, nil, vortex)
assert(player.condition)
tiles[key(vortex)] = 32415
cleanse.onStepIn(player, nil, vortex)
assert(not player.condition)
local unleashed = 0
for id in pairs(ritual.creatures) do
	if Monster(id).name == "Unleashed Hex" then unleashed = unleashed + 1 end
end
assert(unleashed == 1)
assert(player:getStorageValue(storage.Bosses.KingZelos.Killed) < 1)
kill(king, "GraveDangerZelosDeath")
assert(player:getStorageValue(storage.Bosses.KingZelos.Killed) == 1)
assert(not next(created) and not GraveDanger.room("king zelos"))

assert(GraveDanger.startBrothers())
local brothers = GraveDanger.room("sir nictros")
local nictros, baeloc = Monster(brothers.nictros), Monster(brothers.baeloc)
local brotherHealth = registered.GraveDangerBrothersHealth
primary = brotherHealth.onHealthChange(baeloc, player, -1000, COMBAT_ICEDAMAGE, 0, COMBAT_FIREDAMAGE)
assert(primary == 0)
advance(6000)
primary, _, secondary = brotherHealth.onHealthChange(nictros, player, -52000, COMBAT_FIREDAMAGE, -8000, COMBAT_ICEDAMAGE)
assert(primary + secondary <= 0 and primary + secondary >= -40000 and brothers.phase == "baeloc")
primary = brotherHealth.onHealthChange(baeloc, player, -50000, COMBAT_FIREDAMAGE, 0, COMBAT_ICEDAMAGE)
assert(primary == -40000 and brothers.phase == "both")
kill(baeloc)
assert(player:getStorageValue(storage.Graves.Darashia) < 1)
kill(nictros)
assert(player:getStorageValue(storage.Graves.Darashia) == 1)
assert(BossLever["sir nictros"].exitDelay == 60)

assert(GraveDanger.startOsam())
local osamRun = GraveDanger.room("earl osam")
local osam = Monster(osamRun.boss)
advance(30000)
assert(osamRun.channeling and osam.locked)
primary, _, secondary = registered.earl_osam_transform.onHealthChange(osam, player, 0, COMBAT_FIREDAMAGE, -10, COMBAT_ICEDAMAGE)
assert(primary == 0 and secondary == 0)
local sphereIds = {}
for id in pairs(osamRun.spheres) do table.insert(sphereIds, id) end
assert(#sphereIds == 4)
for index = 2, 4 do kill(Monster(sphereIds[index]), "sphere_death") end
osam.health = 1000
advance(16000)
assert(osam.health == 81000 and not osamRun.channeling and not osam.locked)
GraveDanger.endRoom("earl osam")

assert(GraveDanger.startAzaram())
local azaramRun = GraveDanger.room("lord azaram")
local azaram = Monster(azaramRun.boss)
azaram.health = 85000
advance(30000)
assert(azaramRun.phase == "soul" and azaram.name == "Azaram's Soul")
primary, _, secondary = registered.soul_heal.onHealthChange(azaram, player, -100, COMBAT_FIREDAMAGE, -500, COMBAT_DEATHDAMAGE)
assert(primary == 0 and secondary == 0)
GraveDanger.cleanseAzaram(azaram, { getCustomAttribute = function() return -1 end })
assert(azaramRun.cleansed == 0)
for _ = 1, 3 do
	local splinter = Monster(next(azaramRun.splinters))
	kill(splinter)
	GraveDanger.cleanseAzaram(azaram, floorItems[key(splinter:getPosition())])
end
assert(azaramRun.phase == "body" and azaram.health == 85000)
assert(not next(floorItems))
kill(azaram, "GraveDangerAzaramDeath")
assert(player:getStorageValue(storage.Bosses.LordAzaram.Killed) == 1)

COMBAT_AGONYDAMAGE = 8
local scarlettRoom = GraveDanger.startRoom("scarlett etzel")
local scarlett = scarlettRoom:spawn("Scarlett Etzel", Position(33392, 32644, 6))
scarlettRoom.boss = scarlett:getId()
scarlett.health = 70000
local scarlettHealth = registered.scarlettHealth
primary, _, secondary = scarlettHealth.onHealthChange(scarlett, player, -900, COMBAT_FIREDAMAGE, -20, COMBAT_ICEDAMAGE)
assert(primary == 0 and secondary == 0 and scarlett.health == 75000)
scarlettRoom.vulnerable = true
primary, _, secondary = scarlettHealth.onHealthChange(scarlett, player, -900, COMBAT_FIREDAMAGE, -20, COMBAT_ICEDAMAGE)
assert(primary == -900 and secondary == -20)
for _, mirror in ipairs({
	{ 33390, 32642, 31474 },
	{ 33394, 32642, 31475 },
	{ 33390, 32646, 31477 },
	{ 33394, 32646, 31476 },
}) do
	local position = Position(mirror[1], mirror[2], 6)
	local item = Game.createItem(mirror[3], 1, position)
	function item:transform(id) self.id = id end
	function item:getPosition() return position end
end
local mirrorDamageType
primary, mirrorDamageType, secondary = scarlettHealth.onHealthChange(scarlett, player, -900, COMBAT_FIREDAMAGE, -20, COMBAT_ICEDAMAGE)
assert(primary == -7500 and mirrorDamageType == COMBAT_AGONYDAMAGE and secondary == 0 and not scarlettRoom.vulnerable)
GraveDanger.endRoom("scarlett etzel")

print("Grave Danger encounter tests passed")
