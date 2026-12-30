-- Run from the repository root with: lua tests/lua/test_soulpit.lua
local registered = {}
local timers = {}
local now = 0
local nextMonster = 100
local spawnSlot = 0
local failSpawn = false
local monsters = {}
local occupants = {}
local staged = {}

Tile = {}
dofile("data/libs/functions/tile.lua")
local groundTile = setmetatable({
	getGround = function()
		return true
	end,
	hasProperty = function()
		return false
	end,
	getItems = function()
		return nil
	end,
}, { __index = Tile })

local positionMeta = {
	__eq = function(left, right)
		return left.x == right.x and left.y == right.y and left.z == right.z
	end,
}
function Position(x, y, z)
	return setmetatable({
		x = x,
		y = y,
		z = z,
		getDistance = function(self, other)
			return math.max(math.abs(self.x - other.x), math.abs(self.y - other.y), math.abs(self.z - other.z))
		end,
		sendMagicEffect = function() end,
	}, positionMeta)
end

local function getId(self)
	return self.id
end

local obelisk = {
	id = 47367,
	getId = getId,
	isItem = function()
		return true
	end,
	transform = function(self, id)
		self.id = id
	end,
}
local zone = {
	addArea = function() end,
	setRemoveDestination = function() end,
	blockFamiliars = function() end,
	sendTextMessage = function() end,
	isInZone = function()
		return true
	end,
	getPlayers = function()
		return occupants
	end,
	removeMonsters = function()
		monsters = {}
	end,
	removePlayers = function()
		occupants = {}
	end,
	randomPosition = function()
		spawnSlot = spawnSlot + 1
		if groundTile:isWalkable(false, false, false, false, true) then
			return Position(32363 + spawnSlot % 21, 31134 + math.floor(spawnSlot / 21) % 12, 8)
		end
	end,
}
function Zone()
	return zone
end
function Tile(position)
	return {
		getItemById = function(_, id)
			if position == SoulPit.obeliskPosition and id == obelisk.id then
				return obelisk
			end
		end,
		getCreatures = function()
			local player = staged[position.y]
			if player then
				return { { getPlayer = function() end }, player }
			end
		end,
	}
end

function Action()
	return {
		id = function(self, id)
			registered[id] = self
		end,
		allowFarUse = function(self, enabled)
			self.farUse = enabled
		end,
		register = function() end,
	}
end
function ZoneEvent()
	return {
		register = function(self)
			registered.zone = self
		end,
	}
end
function EventCallback(name)
	return {
		register = function(self)
			registered[name] = self
		end,
	}
end
function addEvent(callback, delay, runId)
	local id = #timers + 1
	timers[id] = { due = now + math.max(1, delay), callback = callback, runId = runId }
	return id
end
function stopEvent(id)
	timers[id].stopped = true
end
local function advance(amount)
	local target = now + amount
	while true do
		local nextTimer
		for _, timer in ipairs(timers) do
			if not timer.stopped and timer.due <= target and (not nextTimer or timer.due < nextTimer.due) then
				nextTimer = timer
			end
		end
		if not nextTimer then
			break
		end
		now = nextTimer.due
		nextTimer.stopped = true
		nextTimer.callback(nextTimer.runId)
	end
	now = target
end

local dragon = {
	name = function()
		return "Dragon"
	end,
	raceId = function()
		return 34
	end,
	isRewardBoss = function()
		return false
	end,
	BestiaryOccurrence = function()
		return 0
	end,
	BestiaryStars = function()
		return 3
	end,
	Bestiaryrace = function()
		return 6
	end,
}
function MonsterType(name)
	if name:lower() == "dragon" then
		return dragon
	end
end
Game = {
	getSoulCoreItems = function()
		return {
			{
				getId = function()
					return 47411
				end,
				getName = function()
					return "dragon soul core"
				end,
			},
		}
	end,
	getBestiaryList = function()
		return { "Dragon" }
	end,
	createSoulPitMonster = function(_, position, stack)
		if failSpawn then
			return nil
		end
		nextMonster = nextMonster + 1
		local monster = {
			id = nextMonster,
			stack = stack,
			getId = getId,
			getPosition = function()
				return position
			end,
		}
		monsters[monster.id] = monster
		return monster
	end,
}
logger = { error = function() end }

dofile("data-otservbr-global/lib/others/soulpit.lua")
dofile("data-otservbr-global/scripts/quests/soulpit/soulpit_fight.lua")
SoulPit.possibleAbilities = { "overpowerSoulPit" }
SoulPit.bossAbilities.overpowerSoulPit.apply = function() end

local function makePlayer(id, slot)
	local player = {
		id = id,
		getId = getId,
		progress = {},
		position = SoulPit.playerPositions[slot].pos,
	}
	function player:getGuid()
		return self.id
	end
	function player:getLastLoginSaved()
		return 100
	end
	function player:getPlayer()
		return self
	end
	function player:isPlayer()
		return true
	end
	function player:getHealth()
		return 100
	end
	function player:sendTextMessage(_, message)
		self.lastMessage = message
	end
	function player:getPosition()
		return self.position
	end
	function player:teleportTo(destination)
		assert(registered.zone.beforeEnter(zone, self))
		self.position = destination
		occupants[self.id] = self
		return true
	end
	function player:hasAnimusMastery(name)
		return self.mastered == name
	end
	function player:addAnimusMastery(name)
		self.mastered = name
	end
	function player:hasAchievement()
		return self.achievement == true
	end
	function player:addAchievement()
		self.achievement = true
	end
	function player:setTitleUnlocked(id, unlocked)
		assert(id == SoulPit.titleId)
		self.title = unlocked
	end
	function player:kv()
		return {
			scoped = function()
				return {
					get = function(_, key)
						return self.progress[key]
					end,
					set = function(_, key, value)
						self.progress[key] = value
					end,
				}
			end,
		}
	end
	staged[player.position.y] = player
	return player
end

local payer, teammate = makePlayer(1, 1), makePlayer(2, 2)
for slot = 3, 4 do
	makePlayer(slot, slot)
end
local farthest = makePlayer(5, 5)
local core = {
	id = 47411,
	getId = getId,
	consumed = 0,
	isItem = function()
		return true
	end,
	isPlayer = function()
		return false
	end,
	remove = function(self, amount)
		self.consumed = self.consumed + amount
		return true
	end,
}
local obeliskBorder = {
	id = 17469,
	getId = getId,
	isItem = function()
		return true
	end,
}
local opens = 0
Taskboard = {
	openSoulpitWindow = function(player)
		assert(player == payer)
		opens = opens + 1
		return true
	end,
}
assert(registered[47367].onUse(payer, obelisk, SoulPit.obeliskPosition, payer))
assert(opens == 1)
assert(registered[47367].onUse(payer, obelisk, SoulPit.obeliskPosition, core))
assert(payer.lastMessage:find("use the obelisk on yourself", 1, true))
assert(opens == 1)
assert(registered[47411].farUse)
assert(not registered[47411].onUse(farthest, core, farthest.position, core, payer.position))
assert(registered[47411].onUse(farthest, core, farthest.position, obeliskBorder, SoulPit.obeliskPosition))
assert(core.consumed == 1)
for slot = 1, 5 do
	assert(occupants[slot])
end
assert(not SoulPit.startSoloFight(payer, "Dragon"))
assert(registered[47411].onUse(teammate, core, teammate.position, nil, SoulPit.obeliskPosition))
assert(core.consumed == 1)

local function kill(monster)
	registered.SoulPitMonsterDeath.monsterOnSoulPitDeath(monster)
	monsters[monster.id] = nil
end
for wave = 1, 3 do
	advance(SoulPit.timeToSpawnMonsters)
	local count = 0
	for _, monster in pairs(monsters) do
		count = count + 1
		kill(monster)
	end
	assert(count == 7 and SoulPit.run.wave == wave)
	advance(SoulPit.waveAdvanceDelay)
end
advance(SoulPit.timeToSpawnMonsters)
local boss
for _, monster in pairs(monsters) do
	if monster.stack == 40 then
		boss = monster
	end
end
occupants[2] = nil
registered.zone.afterLeave(zone, teammate)
assert(boss)
kill(boss)
kill(boss)
assert(next(monsters) and payer.mastered == "Dragon" and payer.progress.wins == 1 and payer.achievement and payer.title)
assert(not teammate.mastered)
advance(1)
assert(obelisk.id == 47367 and not SoulPit.run and not next(monsters) and not next(occupants))

payer.position = SoulPit.playerPositions[1].pos
teammate.position = SoulPit.playerPositions[2].pos
assert(SoulPit.startSoloFight(payer, "Dragon") and occupants[1] and not occupants[2])
local oldTimer = timers[#timers]
advance(SoulPit.timeToKick)
assert(not SoulPit.run and not next(monsters) and payer.progress.wins == 1)

payer.position = SoulPit.playerPositions[1].pos
assert(SoulPit.startSoloFight(payer, "Dragon"))
oldTimer.callback(oldTimer.runId)
assert(not next(monsters))
failSpawn = true
advance(SoulPit.timeToSpawnMonsters)
assert(not SoulPit.run and obelisk.id == 47367 and payer.progress.wins == 1)

payer.position = SoulPit.playerPositions[1].pos
assert(SoulPit.startSoloFight(payer, "Dragon"))
dofile("data-otservbr-global/scripts/quests/soulpit/soulpit_fight.lua")
assert(not SoulPit.run and obelisk.id == 47367 and not next(occupants))

local randomPosition = zone.randomPosition
zone.randomPosition = function() end
payer.position = SoulPit.playerPositions[1].pos
obelisk.id = obeliskBorder.id
assert(not registered[47411].onUse(payer, core, payer.position, obeliskBorder, SoulPit.obeliskPosition))
assert(core.consumed == 1 and not SoulPit.run)
obelisk.id = 47367
assert(not registered[47411].onUse(payer, core, payer.position, obelisk, payer.position))
assert(registered[47411].onUse(payer, core, payer.position, obelisk, SoulPit.obeliskPosition))
assert(payer.lastMessage == "The Soulpit encounter could not be started.")
assert(core.consumed == 1 and not SoulPit.run and obelisk.id == 47367)
zone.randomPosition = randomPosition

payer.mastered = nil
registered.SoulPitPlayerLogin.playerOnLoginComplete(payer)
assert(payer.title == false)

function CreatureEvent(name)
	return EventCallback(name)
end
COMBAT_HEALING = 1
dofile("data-otservbr-global/scripts/quests/soulpit/soulpit_creatureevents.lua")
local enragedBoss = {
	isMonster = function()
		return true
	end,
	getMaster = function() end,
	getHealth = function()
		return 10
	end,
	getMaxHealth = function()
		return 100
	end,
}
local healthChange = registered.enrageSoulPit.onHealthChange
local summon = {
	isMonster = function()
		return true
	end,
	getMaster = function()
		return payer
	end,
}
local nonMonster = {
	isMonster = function()
		return false
	end,
}
for _, target in ipairs({ nonMonster, summon }) do
	local first, firstType, second, secondType = healthChange(target, payer, 100, 2, 50, 3)
	assert(first == 100 and firstType == 2 and second == 50 and secondType == 3)
end
local primary, primaryType, secondary, secondaryType = healthChange(enragedBoss, payer, 100, 2, 50, 3)
assert(primary == 40 and primaryType == 2 and secondary == 20 and secondaryType == 3)
primary, primaryType, secondary, secondaryType = healthChange(enragedBoss, payer, 30, COMBAT_HEALING, 50, 3)
assert(primary == 30 and primaryType == COMBAT_HEALING and secondary == 20 and secondaryType == 3)

CONST_PROP_BLOCKPROJECTILE = 2
ITEM_TYPE_MAGICFIELD = 11
local blockingItem = {
	getId = function()
		return 1234
	end,
	hasProperty = function(_, property)
		return property == CONST_PROP_BLOCKPROJECTILE
	end,
}
local itemCategory = ITEM_TYPE_MAGICFIELD
function ItemType(id)
	assert(id == blockingItem:getId(), "ItemType requires the item ID")
	return {
		getType = function()
			return itemCategory
		end,
		isMovable = function()
			return false
		end,
	}
end
groundTile.getItems = function()
	return { blockingItem }
end
assert(groundTile:isWalkable(false, false, false, false, true))
itemCategory = 0
assert(not groundTile:isWalkable(false, false, false, false, true))
print("Soulpit arena lifecycle checks passed")
