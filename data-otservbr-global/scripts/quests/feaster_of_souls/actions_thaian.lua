local quest = FeasterOfSouls
local mineCount = "feaster.crystals"
local crystal = 32567
local leverPosition = Position(33892, 31873, 8)
local exit = Position(33233, 31703, 7)
local deposit = Position(33850, 31812, 8)
local veins = {
	Position(33876, 31886, 8),
	Position(33877, 31887, 8),
	Position(33886, 31787, 8),
	Position(33849, 31821, 8),
	Position(33847, 31821, 8),
	Position(33820, 31791, 9),
	Position(33843, 31791, 9),
	Position(33829, 31806, 9),
	Position(33855, 31803, 9),
	Position(33889, 31791, 9),
	Position(33878, 31807, 9),
}
local byPosition = {}
for _, pos in ipairs(veins) do
	byPosition[pos:toString()] = pos
end
local depleted = {}
local function place(pos, id)
	local tile = Tile(pos)
	if tile and not tile:getItemById(id) then
		Game.createItem(id, 1, pos)
	end
end

local setup = GlobalEvent("FeasterDrift")
function setup.onStartup()
	place(leverPosition, 8911)
	place(Position(33892, 31871, 8), 1949)
	place(Position(33899, 31889, 8), 1949)
	-- Both openings must stay closed between the waiting room and the mine.
	place(Position(33894, 31876, 8), 25798)
	place(Position(33895, 31876, 8), 25798)
	for _, pos in ipairs(veins) do
		place(pos, 32537)
	end
	return true
end
setup:register()

local regen = GlobalEvent("FeasterCrystals")
function regen.onThink()
	for key, when in pairs(depleted) do
		if os.time() >= when then
			place(byPosition[key], 32537)
			depleted[key] = nil
		end
	end
	return true
end
regen:interval(1000)
regen:register()

function quest.resetMining(player)
	player:kv():remove(mineCount)
end

function quest.mine(player, pos)
	if not pos or (pos.z ~= 8 and pos.z ~= 9) then
		return false
	end
	local key = pos:toString()
	if not byPosition[key] then
		return false
	end
	local vein = Tile(pos):getItemById(32537)
	if not vein or not quest.access(player, 13) then
		return true
	end
	local stage = quest.stage(player)
	local roll = math.random(10)
	local count = roll == 10 and 10 or roll >= 7 and 5 or 1
	local progress = player:kv():get(mineCount) or 0
	if not player:addItem(crystal, count, false) then
		player:sendCancelMessage("Make space for the crystals.")
		return true
	end
	vein:remove()
	depleted[key] = os.time() + 5
	pos:sendMagicEffect(CONST_ME_BLOCKHIT)
	if math.random(10) == 1 and #Game.getSpectators(pos, false, false, 5, 5, 5, 5) < 10 then
		Game.createMonster("Evil Prospector", pos, true)
	end
	if stage == 14 or (stage == 15 and player:getItemCount(32632) == 0) then
		if progress >= 50 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Give the Thaian another fifty crystals.")
		elseif math.random(5) == 1 then
			player:teleportTo(Position(33850, 31813, 8))
			quest.resetMining(player)
		else
			player:kv():set(mineCount, progress + count)
		end
	end
	return true
end

local fuse = Action()
function fuse.onUse(player, item, from)
	if from ~= deposit or not Tile(deposit):getItemById(32634) or not quest.access(player, 14) then
		return false
	end
	if player:getItemCount(32632) == 0 and not player:addItem(32632, 1, false) then
		player:sendCancelMessage("Make space for the eye.")
		return true
	end
	quest.advance(player, 15)
	player:teleportTo(Position(33849, 31821, 8))
	Game.createMonster("Cursed Prospector", Position(33847, 31821, 8), true)
	Game.createMonster("Evil Prospector", Position(33849, 31822, 8), true)
	return true
end
fuse:position(deposit)
fuse:register()

local boundary = {}
for x = 33214, 33243 do
	table.insert(boundary, Position(x, 31707, 7))
end
quest.onStep(boundary, function(player)
	if player:isPlayer() and quest.stage(player) >= 13 and quest.stage(player) <= 15 then
		local count = player:getItemCount(crystal)
		if count > 0 and player:removeItem(crystal, count) then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The crystals dissolve as you leave the tavern grounds.")
			quest.resetMining(player)
		end
	end
	return true
end)

local config = {
	boss = { name = "Thaian", position = Position(33899, 31884, 8) },
	requiredLevel = 250,
	timeToDefeat = 600,
	exit = exit,
	playerPositions = {},
	specPos = { from = Position(33892, 31877, 8), to = Position(33904, 31891, 8) },
}
for _, pos in ipairs({ Position(33893, 31873, 8), Position(33893, 31874, 8), Position(33894, 31874, 8), Position(33895, 31874, 8), Position(33893, 31875, 8) }) do
	table.insert(config.playerPositions, { pos = pos, teleport = Position(33899, 31887, 8), effect = CONST_ME_TELEPORT })
end

quest.onStep({ Position(33892, 31871, 8), Position(33899, 31889, 8) }, function(player)
	if player:isPlayer() then
		player:teleportTo(exit, true)
	end
	return true
end)

local function wave(run, ghost)
	local enemies = { "Evil Prospector", "Cursed Prospector" }
	if ghost then
		table.insert(enemies, "Thaian's Ghost")
	end
	run.wave = {}
	for index, kind in ipairs(enemies) do
		local pos = Position(33896 + index, 31882, 8)
		pos:sendMagicEffect(ghost and CONST_ME_MORTAREA or CONST_ME_MAGIC_BLUE)
		local add = run:spawn(kind, pos)
		if not add then
			return false
		end
		add:registerEvent("FeasterProspectorDeath")
		run.wave[add:getId()] = kind
	end
	return true
end

local function nextWave(run, ghost)
	if not wave(run, ghost) then
		run:abort()
	end
end
local event = CreatureEvent("FeasterProspectorDeath")
function event.onDeath(creature, corpse, killer)
	local run = quest.run("Thaian", creature)
	local id = creature:getId()
	if not run or not run.wave[id] then
		return true
	end
	local isGhost = run.wave[id] == "Thaian's Ghost"
	run.wave[id] = nil
	local boss = run:monster(run.boss)
	if isGhost and boss then
		doTargetCombatHealth(killer or 0, boss, COMBAT_DROWNDAMAGE, -5000, -5000, CONST_ME_LOSEENERGY)
	end
	if not next(run.wave) and quest.run("Thaian") == run and run:monster(run.boss) then
		run:after(1000, nextWave, true)
	end
	return true
end
event:register()

quest.registerLever(config, leverPosition, {
	access = function(player)
		return quest.access(player, 15) and (quest.stage(player) > 15 or player:getItemCount(32632) > 0)
	end,
	start = function(run)
		return wave(run, false)
	end,
	victory = function(player)
		if quest.stage(player) == 15 then
			player:removeItem(32632, 1)
			quest.advance(player, 16)
		end
		player:addAchievement("Prospectre")
	end,
})
