local upperFlame = Position(34036, 31728, 10)
local upperLanding = Position(34038, 31725, 10)
local lowerPassage = Position(34073, 31671, 9)
local lowerLanding = Position(34073, 31673, 9)

SimpleTeleport(upperFlame, lowerLanding, function(player, _, position)
	local tile = Tile(position)
	if not tile or not tile:getItemById(1959) then
		return false
	end
	if not IksupanPartTwo.hasDefeatedAhau(player) then
		player:sendCancelMessage("Defeat Ahau to open the passage to the undercity.")
		return false
	end
	if not IksupanPartTwo.requireStarted(player) then
		return false
	end
	local wards = IksupanPartTwo.resetTrapCounter(player)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, ("You enter Last Stand with %d spike-trap wards."):format(wards))
	return true
end)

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
