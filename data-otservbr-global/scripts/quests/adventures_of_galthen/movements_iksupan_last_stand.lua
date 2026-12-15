local upperFlame = Position(34036, 31728, 10)
local upperGlobe = Position(34038, 31726, 10)
local mitmahHallLanding = Position(33998, 31724, 9)
local mitmahHallExit = Position(34000, 31732, 9)
local flameRoomLanding = Position(34035, 31726, 10)
local upperLanding = Position(34038, 31725, 10)
local lowerPassage = Position(34073, 31671, 9)
local lastStandStart = Position(34073, 31673, 9)

-- Retail's third mystic flame connects the Ahau flame room to the Mitmah hall.
SimpleTeleport(upperFlame, mitmahHallLanding, function(_, _, position)
	local tile = Tile(position)
	return tile and tile:getItemById(1959) ~= nil
end)
SimpleTeleport(mitmahHallExit, flameRoomLanding, nil, false, 33017)
SimpleTeleport(upperGlobe, mitmahHallLanding, nil, false, 33017)

local entry = MoveEvent()
function entry.onStepIn(creature, _, position, fromPosition)
	local player = creature:getPlayer()
	if player and fromPosition.z ~= position.z and IksupanPartTwo.requireStarted(player) then
		local wards = IksupanPartTwo.resetTrapCounter(player)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, ("You enter Last Stand with %d spike-trap wards."):format(wards))
	end
	return true
end
entry:type("stepin")
entry:position(lastStandStart)
entry:register()

local traps = MoveEvent()
function traps.onStepIn(creature, _, position)
	local player = creature:getPlayer()
	if player and IksupanPartTwo.fixture(position, 44530) then
		IksupanPartTwo.triggerTrap(player)
	end
	return true
end
traps:type("stepin")
traps:position(Position(34072, 31663, 9))
traps:position(Position(34074, 31663, 9))
traps:position(Position(34073, 31664, 9))
traps:position(Position(34075, 31664, 9))
traps:position(Position(34072, 31665, 9))
traps:position(Position(34074, 31665, 9))
traps:position(Position(34073, 31666, 9))
traps:position(Position(34075, 31666, 9))
traps:register()

SimpleTeleport(lowerPassage, upperLanding, function(_, _, position)
	local tile = Tile(position)
	return tile and tile:getItemById(44530) ~= nil
end)
