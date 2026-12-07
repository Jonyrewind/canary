local zelosTeleport = MoveEvent()

function zelosTeleport.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	local tile = Tile(position)
	if not tile or not tile:getItemById(22761) then
		return true
	end

	local run = GraveDanger.room("king zelos")
	if run and run:monster(run.king) then
		player:teleportTo(Position(33443, 31536, 13))
	else
		player:teleportTo(fromPosition)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The four lich-knights are still protecting the ritual.")
	end
	return true
end

zelosTeleport:aid(14579)
zelosTeleport:register()
