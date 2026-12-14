function Teleport.isTeleport(self)
	return true
end

--- Registers an onStepIn teleport by default.
---@param from Position|{ x: integer, y: integer, z: integer }
---@param destination Position|{ x: integer, y: integer, z: integer }
---@param condition? function Receives the event arguments with the player first.
---@param disableEffect? boolean
---@param useItemId? integer Registers onUse and requires this item on the source tile.
---@return MoveEvent|Action
function SimpleTeleport(from, destination, condition, disableEffect, useItemId)
	local function teleportPlayer(player, ...)
		if condition and not condition(player, ...) then
			return false
		end
		if not player:teleportTo(destination) then
			return false
		end
		if not disableEffect then
			player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		end
		return true
	end

	local teleport
	if useItemId then
		teleport = Action()
		function teleport.onUse(player, item, fromPosition, target, toPosition, isHotkey)
			local tile = Tile(fromPosition)
			if not tile or not tile:getItemById(useItemId) then
				return false
			end
			return teleportPlayer(player, item, fromPosition, target, toPosition, isHotkey)
		end
	else
		teleport = MoveEvent()
		function teleport.onStepIn(creature, item, position, fromPosition)
			local player = creature:getPlayer()
			if not player then
				return false
			end
			return teleportPlayer(player, item, position, fromPosition)
		end
	end

	teleport:position(from)
	teleport:register()
	return teleport
end
