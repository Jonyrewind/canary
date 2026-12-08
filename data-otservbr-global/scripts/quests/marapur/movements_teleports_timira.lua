local positions = {
	{ from = Position(33803, 32700, 7), destination = Position(33806, 32700, 8) }, -- Outside to lever room
	{ from = Position(33802, 32700, 8), destination = Position(33804, 32702, 7) }, -- Lever room to outside

	{ from = Position(33790, 32678, 10), destination = Position(33810, 32699, 8) }, -- First stage to lever room
	{ from = Position(33787, 32699, 10), destination = Position(33790, 32706, 9) }, -- First stage to second stage

	{ from = Position(33788, 32708, 9), destination = Position(33810, 32699, 8) }, -- Second stage to lever room
	{ from = Position(33804, 32704, 9), destination = Position(33810, 32705, 9) }, -- Second stage to third stage

	{ from = Position(33816, 32710, 9), destination = Position(33804, 32702, 7) }, -- Boss room exit
}

local activePortalId = 35500
local timiraTeleport = MoveEvent()

function timiraTeleport.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return false
	end

	local tile = Tile(position)
	if not tile or not tile:getItemById(activePortalId) then
		return true
	end

	for _, route in ipairs(positions) do
		if position == route.from then
			if not player:teleportTo(route.destination) then
				return false
			end
			position:sendMagicEffect(CONST_ME_TELEPORT)
			route.destination:sendMagicEffect(CONST_ME_TELEPORT)
			return true
		end
	end
	return true
end

for _, route in ipairs(positions) do
	timiraTeleport:position(route.from)
end
timiraTeleport:register()
