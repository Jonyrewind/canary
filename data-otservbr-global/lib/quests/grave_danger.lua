local storage = Storage.Quest.U12_20.GraveDanger
local graves = {
	storage.Graves.Edron,
	storage.Graves.DarkCathedral,
	storage.Graves.Ghostlands,
	storage.Graves.Cormaya,
	storage.Graves.FemorHills,
	storage.Graves.Ankrahmun,
	storage.Graves.Kilmaresh,
	storage.Graves.Vengoth,
	storage.Graves.Darashia,
	storage.Graves.Thais,
	storage.Graves.Orclands,
	storage.Graves.IceIslands,
}

if GraveDanger and GraveDanger.resetRooms then
	GraveDanger.resetRooms()
end
GraveDanger = {}

function GraveDanger.countGraves(player)
	local count = 0
	for _, key in ipairs(graves) do
		if player:getStorageValue(key) >= 1 then
			count = count + 1
		end
	end
	return count
end

function GraveDanger.completeGrave(player, key)
	if player:getStorageValue(storage.Questline) < 1 or player:getStorageValue(key) >= 1 then
		return false
	end

	player:setStorageValue(key, 1)
	player:setStorageValue(storage.Graves.Progress, GraveDanger.countGraves(player))
	return true
end

function GraveDanger.startQuest(player)
	for _, key in ipairs(graves) do
		if player:getStorageValue(key) < 0 then
			player:setStorageValue(key, 0)
		end
	end
	player:setStorageValue(storage.Graves.Progress, GraveDanger.countGraves(player))
	player:setStorageValue(storage.Stage, 0)
	player:setStorageValue(storage.Questline, 1)
end

function GraveDanger.hitDamage(primary, primaryType, secondary, secondaryType)
	local primaryDamage = primaryType ~= COMBAT_HEALING and math.max(0, -primary) or 0
	local secondaryDamage = secondaryType ~= COMBAT_HEALING and math.max(0, -secondary) or 0
	return primaryDamage + secondaryDamage
end

function GraveDanger.awardBoss(run, creature, boss, grave)
	onDeathForDamagingPlayers(creature, function(_, player)
		if not run.zone:isInZone(player:getPosition()) then
			return
		end
		if grave then
			GraveDanger.completeGrave(player, storage.Graves[grave])
		end
		if boss == "Scarlett" then
			if player:getStorageValue(storage.ScarlettKilled) < 1 then
				player:setStorageValue(storage.ScarlettKilled, 1)
				player:setStorageValue(storage.Cobra, 2)
				player:addAchievement("A Study in Scarlett")
			end
		else
			player:setStorageValue(storage.Bosses[boss].Killed, 1)
		end
	end)
end

function GraveDanger.lesserHex(player)
	local hex = Condition(CONDITION_LESSERHEX)
	hex:setParameter(CONDITION_PARAM_TICKS, 12000)
	if player:addCondition(hex) then
		player:registerEvent("GraveDangerLesserHexHealing")
	end
end

local rooms = {}
local damageImmune = {}
local runNumber = 0
local runStorage = "grave-danger-run"
local Room = {}
Room.__index = Room

function GraveDanger.room(bossName, creature)
	local run = rooms[bossName]
	if run and (not creature or run:owns(creature)) then
		return run
	end
end

function GraveDanger.startRoom(bossName, onEnd)
	local previous = rooms[bossName]
	if previous then
		previous:finish()
	end
	runNumber = runNumber + 1
	local run = setmetatable({
		name = bossName,
		number = runNumber,
		started = os.time(),
		zone = BossLever[bossName]:getZone(),
		creatures = {},
		events = {},
		onEnd = onEnd,
	}, Room)
	rooms[bossName] = run
	return run
end

function GraveDanger.endRoom(bossName)
	local run = rooms[bossName]
	if run then
		run:finish()
	end
end

function GraveDanger.resetRooms()
	for _, run in pairs(rooms) do
		run:abort()
	end
end

function Room:owns(creature)
	return creature:isMonster() and self.creatures[creature:getId()] and creature:getStorageValue(runStorage) == self.number
end

function Room:monster(id)
	local creature = id and Monster(id)
	if creature and self:owns(creature) and creature:getHealth() > 0 then
		return creature
	end
end

function Room:spawn(name, position, extended, force)
	local monster = Game.createMonster(name, position, extended == true, force == true)
	if monster then
		monster:setStorageValue(runStorage, self.number)
		self.creatures[monster:getId()] = true
	end
	return monster
end

function GraveDanger.isDamageImmune(creature)
	if not creature:isMonster() then
		return false
	end
	local run = damageImmune[creature:getId()]
	return run ~= nil and rooms[run.name] == run and run:owns(creature)
end

function Room:setDamageImmune(creature, immune)
	local id = creature:getId()
	if immune then
		damageImmune[id] = self
	elseif damageImmune[id] == self then
		damageImmune[id] = nil
	end
end

function Room:forget(id)
	self.creatures[id] = nil
	if damageImmune[id] == self then
		damageImmune[id] = nil
	end
	local values = monsterStorage and monsterStorage[id]
	if values and values[runStorage] == self.number then
		values[runStorage] = nil
		if not next(values) then
			monsterStorage[id] = nil
		end
	end
end

function Room:remove(id)
	local monster = self:monster(id)
	self:forget(id)
	if monster then
		monster:remove()
	end
end

function Room:after(delay, callback, ...)
	local eventId
	eventId = addEvent(function(...)
		if rooms[self.name] == self then
			self.events[eventId] = nil
			callback(self, ...)
		end
	end, delay, ...)
	self.events[eventId] = true
end

function Room:finish()
	if rooms[self.name] ~= self then
		return
	end
	rooms[self.name] = nil
	for eventId in pairs(self.events) do
		stopEvent(eventId)
	end
	if self.onEnd then
		self.onEnd(self)
	end
	for id in pairs(self.creatures) do
		self:remove(id)
	end
end

function Room:abort()
	self:finish()
	self.zone:removePlayers()
end

function GraveDanger.finishRoom(run, message)
	local lever = BossLever[run.name]
	run:finish()
	run.zone:sendTextMessage(MESSAGE_EVENT_ADVANCE, message .. " You have " .. lever.timeAfterKill .. " seconds to leave the room.")
	lever:scheduleExit(lever.timeAfterKill)
end

function GraveDanger.watchRoom(lever, onLeave)
	local event = ZoneEvent(lever:getZone())
	function event.afterLeave(_, creature)
		if not creature:isPlayer() then
			return
		end
		if onLeave then
			onLeave(creature)
		end
		local run = rooms[lever.name]
		if run then
			run:after(1, function(active)
				if active.zone:countPlayers() == 0 then
					active:finish()
				end
			end)
		end
	end
	event:register()
end
