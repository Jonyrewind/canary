local quest = SummerQuests
local doorStart = Position(32909, 31429, 5)
local crate = Position(32919, 31416, 5)
local totem = Position(32928, 31418, 5)
local geysers = {
	{ Position(32925, 31416, 5), 51243 },
	{ Position(32925, 31419, 5), 51243 },
	{ Position(32927, 31418, 5), 51241 },
	{ Position(32928, 31419, 5), 51242 },
	{ Position(32929, 31416, 5), 51243 },
	{ Position(32930, 31418, 5), 51125 },
}
local name = "Blind Monstrosity"
local patrolStart = Position(32915, 31418, 5)
local guardianId
local heading = 1
local distractedUntil = 0
local baths = {}
local icon = "blood-baptism"
local bombFields = {
	[ITEM_FIREFIELD_PVP_FULL] = true,
	[ITEM_FIREFIELD_PVP_MEDIUM] = true,
	[ITEM_FIREFIELD_PVP_SMALL] = true,
	[ITEM_FIREFIELD_NOPVP] = true,
	[ITEM_ENERGYFIELD_PVP] = true,
	[ITEM_ENERGYFIELD_NOPVP] = true,
	[ITEM_POISONFIELD_PVP] = true,
	[ITEM_POISONFIELD_NOPVP] = true,
}

local function fixture(pos, monsterName)
	local tile = Tile(pos)
	if not tile then
		return
	end
	for _, creature in ipairs(tile:getCreatures() or {}) do
		if creature:isMonster() and creature:getName() == monsterName and not creature:getMaster() then
			return creature
		end
	end
	if not tile:getTopCreature() then
		return Game.createMonster(monsterName, pos, false, true)
	end
end

local function guardian()
	local monster = guardianId and Monster(guardianId)
	if monster and monster:getName() == name then
		return monster
	end
	for _, creature in ipairs(Game.getSpectators(patrolStart, false, false, 0, 4, 2, 0) or {}) do
		if creature:isMonster() and creature:getName() == name and not creature:getMaster() then
			guardianId = creature:getId()
			creature:setMoveLocked(true)
			return creature
		end
	end
	monster = Game.createMonster(name, patrolStart)
	if monster then
		monster:setMoveLocked(true)
	end
	guardianId = monster and monster:getId()
	heading = 1
	return monster
end

local function patrol(monster, now)
	local pos = monster:getPosition()
	local target = Position(pos.x, pos.y, 5)
	if now < distractedUntil then
		if pos.x < crate.x then
			target.x = pos.x + 1
		elseif pos.y > crate.y then
			target.y = pos.y - 1
		end
	elseif pos.y < patrolStart.y then
		target.y = pos.y + 1
	else
		if pos.x >= 32919 then
			heading = -1
		elseif pos.x <= patrolStart.x then
			heading = 1
		end
		target.x = pos.x + heading
	end
	if target ~= pos then
		local tile = Tile(target)
		if tile and not tile:getTopCreature() then
			monster:setMoveLocked(false)
			monster:move(tile)
			monster:setMoveLocked(true)
		end
	end
end

local function guardianBurst(monster)
	local origin = monster:getPosition()
	local radius = 5
	for dy = -radius, radius do
		local reach = radius - math.abs(dy)
		for dx = -reach, reach do
			local pos = Position(origin.x + dx, origin.y + dy, origin.z)
			local tile = Tile(pos)
			if tile and origin:isSightClear(pos, true) then
				pos:sendMagicEffect(CONST_ME_DRAWBLOOD)
				for _, creature in ipairs(tile:getCreatures() or {}) do
					if creature:isPlayer() and creature:getPosition() == pos then
						creature:sendTextMessage(MESSAGE_EVENT_ADVANCE, "It almost swallowed you!")
						quest.travel(creature, doorStart)
					end
				end
			end
		end
	end
end

local breakCrate = CreatureEvent("BloodbathCrateDeath")
function breakCrate.onDeath(creature)
	if creature:getPosition() == crate and not creature:getMaster() then
		crate:sendMagicEffect(CONST_ME_BLOCKHIT)
		distractedUntil = os.time() + 10
	end
	return true
end
breakCrate:register()

local function reset(player)
	baths[player:getId()] = nil
	player:removeIcon(icon)
end

local function beside(pos)
	return pos.z == totem.z and pos ~= totem and pos:getDistance(totem) == 1
end

local function bath(player, now)
	local pos = player:getPosition()
	local id = player:getId()
	local run = baths[id]
	if not beside(pos) or player:getStorageValue(quest.tusks) ~= 3 or not quest.canEnterBloodbath(player) then
		if run then
			reset(player)
		end
		return
	end
	if not run or run.guid ~= player:getGuid() or run.login ~= player:getLastLoginSaved() or run.pos ~= pos then
		run = { guid = player:getGuid(), login = player:getLastLoginSaved(), pos = pos, start = now }
		baths[id] = run
	end
	local count = math.min(10, now - run.start)
	player:setIcon(icon, CreatureIconCategory_Quests, CreatureIconQuests_BloodDrop, count)
	if count == 10 then
		quest.advance(player, quest.tusks, 4)
		reset(player)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You gained the sacrament of blood!")
	end
end

local fear = Condition(CONDITION_FEARED)
fear:setParameter(CONDITION_PARAM_TICKS, 2000)
local fearCombat = Combat()
fearCombat:addCondition(fear)

local function totemBurst(monster, players)
	for x = totem.x - 3, totem.x + 3 do
		for y = totem.y - 3, totem.y + 3 do
			Position(x, y, totem.z):sendMagicEffect(CONST_ME_HITAREA_RED)
		end
	end
	for _, player in ipairs(players) do
		local pos = player:getPosition()
		if pos.z == totem.z and pos:getDistance(totem) <= 3 and player:getStorageValue(quest.tusks) == 3 and quest.canEnterBloodbath(player) then
			local field = Tile(pos):getFieldItem()
			if not field or not bombFields[field:getId()] then
				local dx = math.max(-1, math.min(1, pos.x - totem.x))
				local dy = math.max(-1, math.min(1, pos.y - totem.y))
				local tile = Tile(Position(pos.x + dx, pos.y + dy, pos.z))
				if tile and tile:queryAdd(player) == RETURNVALUE_NOERROR then
					player:move(tile)
				end
				fearCombat:execute(monster, Variant(player:getId()))
			end
		end
	end
end

local leave = MoveEvent()
function leave.onStepOut(creature, item, position)
	if creature:isPlayer() and creature:getPosition() ~= position and baths[creature:getId()] then
		reset(creature)
	end
	return true
end
leave:type("stepout")
for x = totem.x - 1, totem.x + 1 do
	for y = totem.y - 1, totem.y + 1 do
		local pos = Position(x, y, 5)
		if beside(pos) then
			leave:position(pos)
		end
	end
end
leave:register()

local pulse = GlobalEvent("Bloodbath")
function pulse.onThink()
	local now = os.time()
	if now >= distractedUntil then
		fixture(crate, "Crate")
	end
	local players = Game.getSpectators(Position(32919, 31422, 5), false, true, 10, 12, 7, 7) or {}
	if #players == 0 then
		local monster = guardianId and Monster(guardianId)
		if monster and monster:getName() == name then
			monster:remove()
		end
		guardianId = nil
		baths = {}
		return true
	end
	local monster = guardian()
	if monster then
		patrol(monster, now)
		if now >= distractedUntil and monster:getPosition().y == patrolStart.y then
			guardianBurst(monster)
		end
	end
	local bloodTotem = fixture(totem, "Blood Totem")
	if bloodTotem then
		if now % 2 == 0 then
			for _, geyser in ipairs(geysers) do
				if quest.at(geyser[1], geyser[2]) then
					geyser[1]:sendMagicEffect(CONST_ME_DRAWBLOOD)
				end
			end
		end
		for _, player in ipairs(players) do
			bath(player, now)
		end
		if now % 2 == 0 then
			totemBurst(bloodTotem, players)
		end
	end
	return true
end
pulse:interval(1000)
pulse:register()
