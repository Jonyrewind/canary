if FeasterOfSouls and FeasterOfSouls.reset then
	FeasterOfSouls.reset()
end
FeasterOfSouls = {}
local quest = FeasterOfSouls
local storage = Storage.Quest.U12_30.FeasterOfSouls
quest.storage = storage
quest.zarganash = 17
quest.cubeStages = {
	["Brain Grounds"] = 2,
	["Brain Head"] = 6,
	["Irgix the Flimsy"] = 9,
	["Unaz the Mean"] = 9,
	["Vok the Freakish"] = 9,
	["Barren Drift"] = 13,
	["The Unwelcome"] = 17,
	["The Fear Feaster"] = 17,
	["The Dread Maiden"] = 17,
	["The Pale Worm"] = 17,
}
quest.bosses = {
	["The Unwelcome"] = storage.UnwelcomeKilled,
	["The Dread Maiden"] = storage.DreadMaidenKilled,
	["The Fear Feaster"] = storage.FearFeasterKilled,
}

function quest.stage(player)
	return player:getStorageValue(storage.Questline)
end

function quest.advance(player, stage)
	if quest.stage(player) < stage then
		if stage == 8 or stage == 12 then
			player:setStorageValue(storage.Bells, 0)
		end
		player:setStorageValue(storage.Questline, stage)
	end
end

function quest.missingBosses(player)
	local missing = {}
	for name, key in pairs(quest.bosses) do
		if player:getStorageValue(key) < 1 then
			table.insert(missing, name)
		end
	end
	table.sort(missing)
	return missing
end

function quest.access(player, stage)
	if player:getLevel() < 250 or not player:isPremium() then
		player:sendCancelMessage("You need premium status and level 250 to enter.")
		return false
	end
	if quest.stage(player) < stage then
		player:sendCancelMessage("Follow the Feaster of Souls quest from Para Norbert before entering.")
		return false
	end
	return true
end

function quest.finalAccess(player)
	if not quest.access(player, quest.zarganash) then
		return false
	end
	local missing = quest.missingBosses(player)
	if #missing > 0 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You still need to defeat " .. table.concat(missing, ", ") .. ".")
		return false
	end
	return true
end

function quest.onStep(positions, callback)
	local move = MoveEvent()
	move.onStepIn = callback
	move:type("stepin")
	for _, position in ipairs(positions) do
		move:position(position)
	end
	move:register()
end

-- Each room owns its timers and monsters until victory, abandonment or timeout.
local runs = {}
local generation = 0
local Run = {}
Run.__index = Run

function quest.run(name, monster)
	local run = runs[name]
	if run and (not monster or run:owns(monster)) then
		return run
	end
end

function Run:owns(monster)
	return self.monsters[monster:getId()] == monster:getName() and monster:getStorageValue("feaster-run") == self.generation
end

function Run:spawn(name, position)
	local monster = Game.createMonster(name, position, true, true)
	if monster then
		monster:setStorageValue("feaster-run", self.generation)
		self.monsters[monster:getId()] = monster:getName()
	end
	return monster
end

function Run:monster(id)
	local monster = id and Monster(id)
	if monster and self:owns(monster) and monster:getHealth() > 0 then
		return monster
	end
end

function Run:remove(id)
	local monster = self:monster(id)
	self.monsters[id] = nil
	local values = monsterStorage and monsterStorage[id]
	if values and values["feaster-run"] == self.generation then
		values["feaster-run"] = nil
		if not next(values) then
			monsterStorage[id] = nil
		end
	end
	if monster then
		monster:remove()
	end
end

function Run:after(delay, callback, ...)
	local name, token = self.name, self.generation
	local event
	event = addEvent(function(...)
		local active = runs[name]
		if active and active.generation == token and active.events[event] then
			active.events[event] = nil
			callback(active, ...)
		end
	end, delay, ...)
	self.events[event] = true
end

function Run:participant(player)
	local entry = self.players[player:getId()]
	return entry and entry.guid == player:getGuid() and entry.session == player:getLastLoginSaved()
end

function Run:eachPlayer(callback)
	for _, player in ipairs(self.zone:getPlayers()) do
		if self:participant(player) and player:getHealth() > 0 then
			callback(player)
		end
	end
end

function Run:finish()
	if runs[self.name] ~= self then
		return
	end
	runs[self.name] = nil
	for event in pairs(self.events) do
		stopEvent(event)
	end
	if self.cleanup then
		self:cleanup()
	end
	for id in pairs(self.monsters) do
		self:remove(id)
	end
end

function Run:abort()
	if runs[self.name] ~= self then
		return
	end
	self:finish()
	self.zone:removePlayers()
end

function quest.reset()
	for _, run in pairs(runs) do
		run:abort()
	end
end

local function checkAbandoned(run)
	if run.zone:countPlayers() == 0 then
		run:finish()
	end
end

function quest.registerLever(config, position, mechanics)
	local name = config.boss.name
	local lever
	config.leverItemId = 8911
	config.timeToFightAgain = 20 * 60 * 60
	config.onUseExtra = mechanics.access or function(player)
		return quest.access(player, quest.zarganash)
	end
	config.onTimeout = function()
		local run = runs[name]
		if run then
			run:finish()
		end
	end
	config.boss.createFunction = function()
		config.onTimeout()
		generation = generation + 1
		local run = setmetatable({
			name = name,
			generation = generation,
			zone = lever:getZone(),
			events = {},
			players = {},
			monsters = {},
			cleanup = mechanics.cleanup,
			victory = mechanics.victory,
		}, Run)
		runs[name] = run
		for _, player in ipairs(lever.lever:getPlayers()) do
			run.players[player:getId()] = { guid = player:getGuid(), session = player:getLastLoginSaved() }
		end
		local boss = run:spawn(name, config.boss.position)
		if not boss then
			run:finish()
			return false
		end
		run.boss = boss:getId()
		if not mechanics.start(run, boss) then
			run:finish()
			return false
		end
		return true
	end
	lever = BossLever(config)
	lever:position(position)
	lever:register()
	local zone = lever:getZone()
	if mechanics.extra then
		zone:addArea(mechanics.extra.from, mechanics.extra.to)
	end
	local event = ZoneEvent(zone)
	function event.afterLeave(_, creature)
		local run = runs[name]
		if run and creature:isPlayer() and run:participant(creature) then
			if mechanics.leave then
				mechanics.leave(creature)
			end
			run:after(100, checkAbandoned)
		end
	end
	event:register()
end
