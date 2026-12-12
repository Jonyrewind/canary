if SoulPit.reset then
	SoulPit.reset()
end

local function isParticipant(run, player)
	local participant = run.players[player:getId()]
	return participant ~= nil and participant.guid == player:getGuid() and participant.session == player:getLastLoginSaved()
end

local function setObelisk(fromId, toId)
	local tile = Tile(SoulPit.obeliskPosition)
	local obelisk = tile and tile:getItemById(fromId)
	if obelisk then
		obelisk:transform(toId)
	end
	return tile and tile:getItemById(toId) ~= nil
end

function SoulPit.reset()
	local run = SoulPit.run
	if not run then
		return
	end

	SoulPit.run = nil
	for _, eventId in ipairs(run.events) do
		stopEvent(eventId)
	end
	SoulPit.zone:removeMonsters()
	SoulPit.zone:removePlayers()
	setObelisk(SoulPit.obeliskActive, SoulPit.obeliskInactive)
end

local function schedule(run, callback, delay)
	local eventId = addEvent(function(runId)
		local activeRun = SoulPit.run
		if activeRun and activeRun.id == runId then
			callback(activeRun)
		end
	end, delay, run.id)
	table.insert(run.events, eventId)
end

local function completeRun(run)
	if run.completed then
		return
	end
	run.completed = true

	-- The engine is still processing the boss's death here.
	schedule(run, SoulPit.reset, 0)
	for _, player in pairs(SoulPit.zone:getPlayers()) do
		if isParticipant(run, player) and player:getHealth() > 0 then
			SoulPit.rewardVictory(player, run.monsterName)
		end
	end
end

local function positionKey(position)
	return position.x * 65536 + position.y
end

local function planWave(wave)
	local positions = { [positionKey(SoulPit.bossPosition)] = true }
	local spawns = {}
	for stack, amount in pairs(SoulPit.waves[wave].stacks) do
		for _ = 1, amount do
			local position = SoulPit.bossPosition
			if stack ~= 40 then
				position = nil
				for _ = 1, 20 do
					local candidate = SoulPit.zone:randomPosition()
					if candidate and not positions[positionKey(candidate)] then
						position = candidate
						positions[positionKey(candidate)] = true
						break
					end
				end
				if not position then
					return nil
				end
			end
			table.insert(spawns, { position = position, stack = stack })
		end
	end
	return spawns
end

local function abortSpawn(run)
	SoulPit.zone:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The Soulpit encounter could not continue.")
	logger.error("[SoulPit] Could not spawn {} in wave {}.", run.monsterName, run.wave)
	SoulPit.reset()
end

local function showSpawnEffects(run)
	for _, spawn in ipairs(run.spawns) do
		spawn.position:sendMagicEffect(SoulPit.effects[spawn.stack])
	end
end

local function spawnWave(run)
	for _, spawn in ipairs(run.spawns) do
		local monster = Game.createSoulPitMonster(run.monsterName, spawn.position, spawn.stack)
		if not monster then
			abortSpawn(run)
			return
		end
		if not SoulPit.zone:isInZone(monster:getPosition()) then
			monster:remove()
			abortSpawn(run)
			return
		end

		run.monsters[monster:getId()] = true
		if spawn.stack == 40 then
			run.bossId = monster:getId()
			SoulPit.bossAbilities[run.ability].apply(monster)
		end
	end
end

local function startWave(run)
	run.wave = run.wave + 1
	run.spawns = run.wave == 1 and run.spawns or planWave(run.wave)
	if not run.spawns then
		abortSpawn(run)
		return
	end

	for delay = 1000, SoulPit.timeToSpawnMonsters, 1000 do
		schedule(run, showSpawnEffects, delay)
	end
	schedule(run, spawnWave, SoulPit.timeToSpawnMonsters)
end

local deathCallback = EventCallback("SoulPitMonsterDeath")
function deathCallback.monsterOnSoulPitDeath(monster)
	local run = SoulPit.run
	local monsterId = monster:getId()
	if not run or run.completed or not run.monsters[monsterId] then
		return
	end

	run.monsters[monsterId] = nil
	if monsterId == run.bossId then
		completeRun(run)
	elseif run.wave < #SoulPit.waves and next(run.monsters) == nil then
		schedule(run, startWave, SoulPit.waveAdvanceDelay)
	end
end
deathCallback:register()

local titleCallback = EventCallback("SoulPitPlayerLogin")
function titleCallback.playerOnLoginComplete(player)
	SoulPit.refreshTitle(player)
end
titleCallback:register()

SoulPit.zone:blockFamiliars()
local zoneEvent = ZoneEvent(SoulPit.zone)
function zoneEvent.beforeEnter(_, creature)
	local player = creature:getPlayer()
	local run = SoulPit.run
	return not run or not player or isParticipant(run, player)
end

function zoneEvent.afterLeave(zone, creature)
	if creature:isPlayer() and SoulPit.run and SoulPit.run.started and next(zone:getPlayers()) == nil then
		SoulPit.reset()
	end
end
zoneEvent:register()

local function stagingSlot(player)
	local position = player:getPosition()
	for _, slot in ipairs(SoulPit.playerPositions) do
		if slot.pos == position then
			return slot
		end
	end
end

local function arenaAvailable()
	if SoulPit.run or next(SoulPit.zone:getPlayers()) ~= nil then
		return false
	end
	local tile = Tile(SoulPit.obeliskPosition)
	return tile and tile:getItemById(SoulPit.obeliskInactive) ~= nil
end

local function startFight(monsterType, players, core)
	if not monsterType or not arenaAvailable() then
		return false
	end
	local spawns = planWave(1)
	if not spawns then
		logger.error("[SoulPit] Could not find enough spawn tiles for the first wave.")
		return false
	end

	SoulPit.nextRunId = SoulPit.nextRunId + 1
	local run = {
		id = SoulPit.nextRunId,
		monsterName = monsterType:name(),
		ability = SoulPit.possibleAbilities[math.random(#SoulPit.possibleAbilities)],
		solo = core == nil,
		players = {},
		monsters = {},
		events = {},
		wave = 0,
		spawns = spawns,
	}
	for _, entry in ipairs(players) do
		local player = entry.player
		run.players[player:getId()] = { guid = player:getGuid(), session = player:getLastLoginSaved() }
	end

	SoulPit.run = run
	if not setObelisk(SoulPit.obeliskInactive, SoulPit.obeliskActive) then
		SoulPit.reset()
		return false
	end

	for _, entry in ipairs(players) do
		if not entry.player:teleportTo(entry.slot.teleport) then
			SoulPit.reset()
			return false
		end
	end
	if core and not core:remove(1) then
		SoulPit.reset()
		return false
	end

	run.started = true
	for _, entry in ipairs(players) do
		entry.slot.teleport:sendMagicEffect(entry.slot.effect)
	end
	SoulPit.zone:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("The final foe has the %s ability.", SoulPit.bossAbilities[run.ability].name))
	schedule(run, SoulPit.reset, SoulPit.timeToKick)
	startWave(run)
	return true
end

function SoulPit.canOpenWindow(player)
	return stagingSlot(player) ~= nil and arenaAvailable() == true
end

function SoulPit.startSoloFight(player, monsterName)
	local slot = stagingSlot(player)
	local monsterType = MonsterType(monsterName)
	if not slot or not monsterType or not SoulPit.isSoloEligible(monsterType) then
		return false
	end
	return startFight(monsterType, { { player = player, slot = slot } })
end

function SoulPit.abortSoloFight(player)
	local run = SoulPit.run
	if run and run.solo and isParticipant(run, player) and not run.completed then
		SoulPit.reset()
	end
end

local obeliskAction = Action()
function obeliskAction.onUse(player, item, fromPosition, target)
	if fromPosition ~= SoulPit.obeliskPosition then
		return false
	end
	if not target or not target:isPlayer() or target:getId() ~= player:getId() then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Use a Soul Core here, or use the obelisk on yourself.")
		return true
	end
	if SoulPit.canOpenWindow(player) and Taskboard and Taskboard.openSoulpitWindow then
		return Taskboard.openSoulpitWindow(player)
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Stand on a Soulpit staging tile while the arena is available.")
	return true
end
obeliskAction:id(SoulPit.obeliskInactive)
obeliskAction:register()

local soulPitAction = Action()
function soulPitAction.onUse(player, item, fromPosition, target, toPosition)
	if toPosition ~= SoulPit.obeliskPosition then
		-- Keep Soul Core fusion at its normal interaction distance.
		if not target or not target:isItem() then
			return false
		end
		if toPosition.x ~= 0xFFFF and player:getPosition():getDistance(toPosition) > 1 then
			return false
		end
		return SoulPit.onFuseSoulCores(player, item, target)
	end

	-- The obelisk shares its tile with ground borders that clients may select.
	local tile = Tile(toPosition)
	if not tile or not (tile:getItemById(SoulPit.obeliskInactive) or tile:getItemById(SoulPit.obeliskActive)) then
		return false
	end
	if not arenaAvailable() then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Someone is fighting in the Soulpit.")
		return true
	end
	local playerSlot = stagingSlot(player)
	if not playerSlot then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Stand on a Soulpit staging tile to enter the arena.")
		return true
	end

	local monsterType = SoulPit.getMonsterForCore(item:getId())
	if not monsterType then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "This Soul Core cannot start an encounter.")
		return true
	end

	local players = { { player = player, slot = playerSlot } }
	for _, slot in ipairs(SoulPit.playerPositions) do
		if slot ~= playerSlot then
			local tile = Tile(slot.pos)
			for _, creature in ipairs(tile and tile:getCreatures() or {}) do
				local participant = creature:getPlayer()
				if participant then
					table.insert(players, { player = participant, slot = slot })
					break
				end
			end
		end
	end
	if not startFight(monsterType, players, item) then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The Soulpit encounter could not be started.")
	end
	return true
end

-- The farthest staging tile is five squares from the obelisk.
soulPitAction:allowFarUse(true)
for _, itemType in pairs(SoulPit.getSoulCores()) do
	if itemType:getId() ~= SoulPit.soulPrismId then
		soulPitAction:id(itemType:getId())
	end
end
soulPitAction:register()
