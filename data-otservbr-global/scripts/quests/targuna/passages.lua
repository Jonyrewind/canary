local forcefields = {
	{ from = Position(32424, 32652, 14), to = Position(32432, 32656, 15) },
	{ from = Position(32432, 32652, 15), to = Position(32425, 32651, 14) },
	{ from = Position(32489, 32656, 15), to = Position(32432, 32656, 15) },
	{ from = Position(31941, 31928, 9), to = Position(31935, 31861, 7) },
}

-- Native forcefields move their occupants before Lua step-in events run.
local function configureForcefields()
	for _, route in ipairs(forcefields) do
		local tile = Tile(route.from)
		local portal = tile and tile:getItemById(1949)
		if portal then
			portal:setDestination(route.to)
		else
			logger.warn("[Targuna] Missing forcefield at ({}, {}, {}).", route.from.x, route.from.y, route.from.z)
		end
	end
	return true
end

local startup = GlobalEvent("TargunaPassages")
startup.onStartup = configureForcefields
startup:register()
if Game.getGameState() == GAME_STATE_NORMAL then
	configureForcefields()
end

local inPassage = {}
local energyPortal = Position(31962, 31897, 5)
local function addPassage(source, destination, turtle)
	local passage = MoveEvent()
	function passage.onStepIn(creature, _, position)
		local player = creature:getPlayer()
		if not player or player:getPosition() ~= position then
			return true
		end

		if source == energyPortal and player:getQuestProgress("targuna.burning-heat") < 1 then
			return true
		end
		local key = "targuna.treasure"
		if turtle and source.z == 7 and player:getQuestProgress(key) < 1 then
			return true
		end

		-- Returning from the Crimson Court lands on the Targuna entrance itself.
		local id = player:getId()
		if inPassage[id] then
			return true
		end
		inPassage[id] = true
		local moved = player:teleportTo(destination)
		inPassage[id] = nil
		if moved then
			if turtle and player:getQuestProgress(key) == 1 and player:getPosition() == destination then
				player:kv():set(key, 2)
				player:updateStorage(key, 2, 1, systemTime())
			end
			destination:sendMagicEffect(CONST_ME_TELEPORT)
		end
		return moved
	end
	passage:position(source)
	passage:register()
end

addPassage(energyPortal, Position(32414, 32690, 12))
addPassage(Position(32414, 32691, 12), energyPortal)

addPassage(Position(31924, 31904, 7), Position(33479, 32734, 7), true)
addPassage(Position(33478, 32729, 7), Position(31925, 31907, 7))
