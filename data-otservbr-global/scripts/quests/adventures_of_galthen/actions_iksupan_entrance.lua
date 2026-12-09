local inscriptionPosition = Position(32728, 32878, 7)
local destination = Position(34015, 31890, 8)

local entrance = Action()
function entrance.onUse(player)
	local tile = Tile(inscriptionPosition)
	if not tile or not tile:getItemById(39815) then
		return false
	end
	if player:getLevel() < 150 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You need at least level 150 to enter.")
		return true
	end
	player:teleportTo(destination)
	player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
	return true
end

entrance:position(inscriptionPosition)
entrance:register()
