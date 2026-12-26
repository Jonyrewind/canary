local quest = SummerQuests
local doorStart = Position(32909, 31429, 5)
local crate = Position(32919, 31416, 5)
local crateId = 12763
local totem = Position(32928, 31417, 5)
local totemId = 51221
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

local function fixture(pos, id)
	return quest.at(pos, id) or Game.createItem(id, 1, pos)
end

local function guardian()
	local monster = guardianId and Monster(guardianId)
	if monster and monster:getName() == name then
		return monster
	end
	for _, creature in ipairs(Game.getSpectators(patrolStart, false, false, 0, 4, 2, 0) or {}) do
		if creature:isMonster() and creature:getName() == name and not creature:getMaster() then
			guardianId = creature:getId()
			return creature
		end
	end
	monster = Game.createMonster(name, patrolStart)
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
			monster:move(tile)
		end
	end
end

local function bloodWave(monster)
	local origin = monster:getPosition()
	monster:setDirection(DIRECTION_SOUTH)
	for y = origin.y + 1, 31422 do
		for x = math.max(32910, origin.x - 1), math.min(32919, origin.x + 1) do
			local pos = Position(x, y, 5)
			pos:sendMagicEffect(CONST_ME_DRAWBLOOD)
			local tile = Tile(pos)
			for _, creature in ipairs(tile and tile:getCreatures() or {}) do
				if creature:isPlayer() and creature:getPosition() == pos then
					creature:sendTextMessage(MESSAGE_EVENT_ADVANCE, "It almost swallowed you!")
					quest.travel(creature, doorStart)
				end
			end
		end
	end
end

local breakCrate = Action()
function breakCrate.onUse(player, item, fromPosition)
	if fromPosition ~= crate or not quest.at(crate, crateId) or not quest.canEnterBloodbath(player) then
		return false
	end
	local pos = player:getPosition()
	if pos.z ~= 5 or pos.x < 32909 or pos.x > 32919 or pos.y < 31416 or pos.y > 31429 then
		return false
	end
	if not guardian() or not quest.at(crate, crateId):remove() then
		return false
	end
	crate:sendMagicEffect(CONST_ME_BLOCKHIT)
	distractedUntil = os.time() + 10
	return true
end
breakCrate:allowFarUse(true)
breakCrate:position(crate)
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
	elseif now % 2 == 0 then
		pos:sendMagicEffect(CONST_ME_DRAWBLOOD)
		local field = Tile(pos):getFieldItem()
		if not field or not bombFields[field:getId()] then
			local fear = Condition(CONDITION_FEARED)
			fear:setParameter(CONDITION_PARAM_TICKS, 2000)
			local away = Position(pos.x + pos.x - totem.x, pos.y + pos.y - totem.y, pos.z)
			local tile = Tile(away)
			if tile and tile:queryAdd(player) == RETURNVALUE_NOERROR then
				player:move(tile)
			end
			player:addCondition(fear)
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
		fixture(crate, crateId)
	end
	local players = Game.getSpectators(Position(32919, 31422, 5), false, true, 10, 11, 6, 7) or {}
	if #players == 0 then
		local monster = guardianId and Monster(guardianId)
		if monster and monster:getName() == name then
			monster:remove()
		end
		guardianId = nil
		distractedUntil = 0
		baths = {}
		return true
	end
	local monster = guardian()
	if monster then
		patrol(monster, now)
		if now >= distractedUntil and monster:getPosition().y == patrolStart.y then
			bloodWave(monster)
		end
	end
	if fixture(totem, totemId) then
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
	end
	return true
end
pulse:interval(1000)
pulse:register()
