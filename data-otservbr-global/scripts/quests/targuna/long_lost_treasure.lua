local missionKey = "targuna.treasure"
local function advanceObjective(player, key, limit)
	local count = player:kv():get(key) or 0
	if count >= limit then
		return false
	end
	player:kv():set(key, count + 1)
	player:refreshTrackedMissions()
	return true
end

local pirateDeath = CreatureEvent("TargunaPirateDeath")
function pirateDeath.onDeath(creature)
	if not creature:getMaster() and creature:getPosition():isInRange(Position(33476, 32684, 7), Position(33555, 32753, 8)) then
		onDeathForDamagingPlayers(creature, function(_, player)
			if player:getQuestProgress(missionKey) == 2 then
				advanceObjective(player, "targuna.pirates", 20)
			end
		end)
	end
	return true
end
pirateDeath:register()

local eggs = {
	Position(33518, 32690, 7),
	Position(33520, 32696, 7),
	Position(33507, 32703, 7),
	Position(33495, 32709, 7),
	Position(33512, 32709, 7),
	Position(33513, 32710, 7),
	Position(33534, 32710, 7),
	Position(33510, 32716, 7),
	Position(33494, 32717, 7),
	Position(33527, 32718, 7),
	Position(33534, 32718, 7),
	Position(33489, 32721, 7),
	Position(33516, 32721, 7),
	Position(33495, 32727, 7),
	Position(33482, 32729, 7),
	Position(33481, 32732, 7),
	Position(33530, 32732, 7),
	Position(33512, 32734, 7),
	Position(33534, 32737, 7),
	Position(33521, 32741, 7),
	Position(33515, 32691, 8),
	Position(33490, 32692, 8),
	Position(33485, 32695, 8),
	Position(33508, 32695, 8),
	Position(33522, 32695, 8),
	Position(33481, 32704, 8),
	Position(33520, 32707, 8),
	Position(33528, 32707, 8),
	Position(33511, 32710, 8),
	Position(33482, 32711, 8),
	Position(33494, 32711, 8),
	Position(33532, 32719, 8),
	Position(33496, 32722, 8),
	Position(33493, 32726, 8),
	Position(33527, 32727, 8),
	Position(33533, 32732, 8),
	Position(33532, 32735, 8),
}

local castles = {
	Position(33533, 32705, 7),
	Position(33534, 32714, 7),
	Position(33527, 32725, 7),
	Position(33497, 32735, 7),
	Position(33514, 32736, 7),
	Position(33525, 32736, 7),
	Position(33486, 32739, 7),
	Position(33507, 32740, 7),
	Position(33517, 32748, 7),
}

local function restoreEgg(position)
	local tile = Tile(position)
	if tile and not tile:getItemById(53140) then
		Game.createItem(53140, 1, position)
	end
end

local egg = Action()
function egg.onUse(player, item, fromPosition)
	local tile = Tile(fromPosition)
	if not tile or player:getQuestProgress(missionKey) < 2 then
		return false
	end
	local nest = tile:getItemById(53140)
	if not nest then
		return false
	end
	if player:getQuestProgress("targuna.eggs") >= 10 then
		player:sendTextMessage(MESSAGE_POTION, "You have already secured all the necessary eggs.")
		fromPosition:sendMagicEffect(CONST_ME_BLOW_WHITE)
		return true
	end
	if player:getQuestProgress(missionKey) ~= 2 or not nest:remove() then
		return false
	end
	addEvent(restoreEgg, 120000, Position(fromPosition))
	advanceObjective(player, "targuna.eggs", 10)
	fromPosition:sendMagicEffect(CONST_ME_MAGIC_BLUE)
	player:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
	return true
end
for _, position in ipairs(eggs) do
	egg:position(position)
end
egg:register()

local function rebuildCastle(position)
	local tile = Tile(position)
	local ruins = tile and tile:getItemById(53072)
	if ruins and not tile:getItemById(53071) then
		ruins:transform(53071)
	end
end

local castle = MoveEvent()
function castle.onStepIn(creature, item, position)
	local player = creature:getPlayer()
	if not player or player:getPosition() ~= position then
		return true
	end
	local tile = Tile(position)
	local intact = tile and tile:getItemById(53071)
	if intact and intact:transform(53072) then
		addEvent(rebuildCastle, 120000, Position(position))
		position:sendMagicEffect(CONST_ME_WHITE_SMOKES)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "That is not very friendly of you.")
		player:addAchievementProgress("Castle Crasher", 10)
	end
	return true
end
for _, position in ipairs(castles) do
	castle:position(position)
end
castle:register()

local chestPosition = Position(31944, 31924, 8)
local chest = Action()
function chest.onUse(player, item, fromPosition)
	local tile = Tile(chestPosition)
	if fromPosition ~= chestPosition or not tile or not tile:getItemById(53160) or player:getQuestProgress(missionKey) ~= 4 then
		return false
	end
	if not player:addItem(53074, 1, false) then
		player:sendCancelMessage(RETURNVALUE_NOTENOUGHROOM)
		return true
	end
	player:kv():set(missionKey, 5)
	player:updateStorage(missionKey, 5, 4, systemTime())
	return true
end
chest:position(chestPosition)
chest:register()
