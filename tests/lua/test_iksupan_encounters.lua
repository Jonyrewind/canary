local quest = "data-otservbr-global/scripts/quests/adventures_of_galthen/"
local actions, movements, events, jobs = {}, {}, {}, {}
local fixtures, monsters, zones = {}, {}, {}

local function key(pos)
	return ("%d/%d/%d"):format(pos.x, pos.y, pos.z)
end

local methods = {}
function methods:getDistance(other)
	return math.max(math.abs(self.x - other.x), math.abs(self.y - other.y))
end
function methods:sendMagicEffect() end
local positionType = { __index = methods, __eq = function(a, b)
	return key(a) == key(b)
end }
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
	function event:register()
		assert(not movements[self.key])
		movements[self.key] = self.onStepIn
	end
	return event
end
function CreatureEvent(name)
	return { register = function(self)
		assert(not events[name])
		events[name] = self
	end }
end
function GlobalEvent()
	return { interval = function() end, register = function() end }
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
os.time = function()
	return now
end
math.random = function()
	return 1
end
Game = {}
GlobalBosses = {}
function Game.createMonster(name, pos)
	if name == failSpawn then
		return nil
	end
	nextId = nextId + 1
	local id = nextId
	local monster = { events = {}, health = 1 }
	function monster:getId()
		return id
	end
	function monster:getName()
		return name
	end
	function monster:getPosition()
		return pos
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
		return 9000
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
	if name == "Mitmah Vanguard" then
		monster:setReward(true)
	end
	return monster
end
function Monster(id)
	return monsters[id]
end
function doTargetCombatHealth(_, target)
	hits[#hits + 1] = target
end

local player = { data = {}, location = Position(34038, 31725, 10), idols = 0, addons = {}, level = 150 }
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
end
function player:kv()
	return { scoped = function()
		return { set = function(_, name, value)
			self.data[name] = value
		end, get = function(_, name)
			return self.data[name]
		end }
	end }
end
function player:getBosstiaryKills()
	return 0
end
function player:getSex()
	return 1
end
function player:hasOutfit()
	return false
end
function player:getItemCount()
	return self.idols
end
function player:addItem(id)
	assert(id == 40578)
	self.idols = self.idols + 1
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
configManager = { getNumber = function()
	return 60
end }
configKeys = {}
function toKey(name)
	return name:lower():gsub(" ", "-")
end
dofile("data/libs/functions/boss_lever.lua")
dofile("data/libs/functions/teleport.lua")

function BossLever:onUse()
	self.lever = { getPlayers = function()
		return { player }
	end }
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

dofile(quest .. "actions_iksupan_entrance.lua")
dofile(quest .. "movements_iksupan_last_stand.lua")
dofile(quest .. "actions_ahau.lua")
dofile(quest .. "actions_mitmah_vanguard.lua")
dofile(quest .. "creaturescripts_crossed_spears.lua")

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
assert(not movements[key(flame)](player, nil, flame))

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
local chisel = { remove = function()
	charges = charges - 1
	return true
end }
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
assert(movements[key(flame)](player, nil, flame) and player.location == Position(34073, 31673, 9))
local passage = Position(34073, 31671, 9)
assert(not movements[key(passage)](player, nil, passage))
fixture(passage, 44530)
assert(movements[key(passage)](player, nil, passage) and player.location == Position(34038, 31725, 10))

actions[key(lever)]()
local _, secondAhau = count("Ahau")
assert(prepareDeath(ahau))
for _ = 1, 3 do
	assert(not prepareDeath(secondAhau))
end
assert(prepareDeath(secondAhau))
death(secondAhau, completion)
assert(player.idols == 1)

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
local killed = { getPosition = function()
	return fire
end }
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
