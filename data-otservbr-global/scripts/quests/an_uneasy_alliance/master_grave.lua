local grave = MoveEvent()
grave:type("stepin")

function grave.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player or player:getPosition() ~= position then
		return true
	end

	local kv = player:kv()
	if kv:get("curos-task") ~= 3 or kv:get("curos-complete") then
		return true
	end

	local monument = Tile(Position(33009, 31275, 7))
	if monument and monument:getItemById(1979) then
		kv:set("curos-complete", true)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You meditate in silence and honour the fallen warrior. Return to Curos.")
	end
	return true
end

grave:position(Position(33009, 31276, 7))
grave:register()
