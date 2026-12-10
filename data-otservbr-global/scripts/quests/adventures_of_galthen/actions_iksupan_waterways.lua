local quest = IksupanPartTwo
local hubLanding = Position(34074, 31540, 9)

quest.registerAction(Position(34077, 31580, 10), 33017, function(player)
	if not quest.requireStarted(player) then
		return true
	end
	if not quest.travel(player, hubLanding) then
		return false
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Choose a branch at its hub lever, then repair the pipe at the far end. Use the central console to collect the restored seal.")
	return true
end)

quest.registerAction(Position(34072, 31539, 9), 33017, function(player)
	-- Retail allows this sphere to return to the lower floor at any time.
	return quest.travel(player, Position(34078, 31580, 10))
end)

quest.registerAction(Position(34007, 31617, 10), 6104, function(player)
	local progress = quest.progress(player)
	if not quest.hasAllPipes(progress) then
		player:sendCancelMessage("The ornate case is sealed until all four water pipes are repaired.")
		return true
	end
	if quest.hasKey(player, "west") then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You already have the Mitmah West Key.")
		return true
	end
	if quest.giveKey(player, "west") then
		progress:set("seal-west", true)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You find the Mitmah West Key inside the ornate case.")
	else
		player:sendCancelMessage("Make room in your inventory to receive the Mitmah West Key.")
	end
	return true
end)

local branches = {
	{
		name = "north",
		selector = Position(34072, 31537, 9),
		door = Position(34072, 31532, 9),
		closed = 8363,
		hub = Position(34072, 31533, 9),
		passage = Position(34072, 31531, 9),
		repair = Position(34071, 31479, 9),
	},
	{
		name = "east",
		selector = Position(34074, 31539, 9),
		door = Position(34079, 31539, 9),
		closed = 8361,
		hub = Position(34078, 31539, 9),
		passage = Position(34080, 31539, 9),
		repair = Position(34083, 31496, 9),
	},
	{
		name = "south",
		selector = Position(34072, 31541, 9),
		door = Position(34072, 31545, 9),
		closed = 8363,
		hub = Position(34072, 31544, 9),
		passage = Position(34072, 31546, 9),
		repair = Position(34072, 31597, 9),
	},
	{
		name = "west",
		selector = Position(34070, 31539, 9),
		door = Position(34064, 31539, 9),
		closed = 8361,
		hub = Position(34065, 31539, 9),
		passage = Position(34063, 31539, 9),
		repair = Position(34014, 31538, 9),
	},
}

for _, branch in ipairs(branches) do
	local function doorExists()
		return quest.fixture(branch.door, branch.closed) or quest.fixture(branch.door, branch.closed + 1)
	end

	local function isOutside(position)
		if branch.hub.x == branch.passage.x then
			return (position.y - branch.door.y) * (branch.passage.y - branch.door.y) > 0
		end
		return (position.x - branch.door.x) * (branch.passage.x - branch.door.x) > 0
	end

	local function hasPermission(player)
		if quest.progress(player):get("waterworks-branch") == branch.name then
			return true
		end
		player:sendCancelMessage("Select the " .. branch.name .. " branch at its hub lever first.")
		return false
	end

	quest.registerAction(branch.selector, 2772, function(player)
		if quest.requireStarted(player) then
			quest.progress(player):set("waterworks-branch", branch.name)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The " .. branch.name .. " passage is ready.")
		end
		return true
	end)

	quest.registerAction(branch.repair, 33017, function(player)
		if not quest.requireStarted(player) or not hasPermission(player) then
			return true
		end
		local progress = quest.progress(player)
		local key = "pipe-" .. branch.name
		if progress:get(key) then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "This pipe is already repaired.")
			return true
		end
		progress:set(key, true)
		local message = quest.hasAllPipes(progress) and "All pipes are repaired. Use the central teleporter, then search the ornate case for the West Key." or "You repair the " .. branch.name .. " pipe."
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, message)
		return true
	end)

	local door = Action()
	function door.onUse(player)
		if not doorExists() then
			return false
		end
		if isOutside(player:getPosition()) then
			return quest.travel(player, branch.hub)
		end
		if not hasPermission(player) then
			return true
		end
		return quest.travel(player, branch.passage)
	end
	door:position(branch.door)
	door:register()

	local threshold = MoveEvent()
	function threshold.onStepIn(creature, _, _, fromPosition)
		local player = creature:getPlayer()
		if player and doorExists() and not isOutside(fromPosition) and not hasPermission(player) then
			quest.travel(player, branch.hub)
		end
		return true
	end
	threshold:type("stepin")
	threshold:position(branch.door)
	threshold:register()
end
