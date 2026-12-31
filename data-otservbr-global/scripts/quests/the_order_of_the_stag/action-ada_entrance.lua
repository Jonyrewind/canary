local routes = {
	{
		boat = Position(32393, 32513, 7),
		hull = 1755,
		destination = Position(33876, 32249, 7),
		message = "Careful not to be seen you slide into the small fishing boat and float away silenty into the fog.",
	},
	{
		boat = Position(33876, 32251, 7),
		hull = 1763,
		destination = Position(32395, 32512, 7),
	},
}

for _, route in ipairs(routes) do
	local boat = Action()

	function boat.onUse(player, item, fromPosition)
		local tile = Tile(route.boat)
		if fromPosition ~= route.boat or not tile or not tile:getItemById(route.hull) then
			return false
		end

		if not player:teleportTo(route.destination, true) then
			return false
		end

		player:getPosition():sendMagicEffect(CONST_ME_WATERSPLASH)
		if route.message then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, route.message)
		end
		return true
	end

	boat:position(route.boat)
	boat:register()
end
