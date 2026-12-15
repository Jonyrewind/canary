local D = Tibiadrome

local function ranking(player)
	local current = D.rotation(os.time())
	local lines = { "Tibiadrome standings", "Your starting level is " .. D.value(player, D.keys.start) .. "." }
	local run = D.run
	if run then
		local fighting = run.phase == "fight"
		local remaining = math.max(0, (fighting and run.deadline or run.due) - os.time())
		lines[#lines + 1] = string.format("Wave %d - %s (%d seconds)", run.wave, fighting and "in combat" or "waiting", remaining)
		for _, member in ipairs(D.zone:getPlayers()) do
			if D.isFighting(member) then
				lines[#lines + 1] = member:getName() .. " (level " .. member:getLevel() .. ")"
			end
		end
	else
		lines[#lines + 1] = "The arena is free."
	end
	local wait = D.value(player, D.keys.cooldown) - os.time()
	if wait > 0 then
		lines[#lines + 1] = string.format("Next entry in %d minutes.", math.ceil(wait / 60))
	end
	for _, rotation in ipairs({ current, current - 1 }) do
		lines[#lines + 1] = rotation == current and "\nCurrent rotation" or "\nPrevious rotation"
		local entries = D.ranking(rotation, 20)
		if #entries == 0 then
			lines[#lines + 1] = "No completed waves."
		end
		for i, entry in ipairs(entries) do
			lines[#lines + 1] = string.format("%d. %s - %d", i, entry.name, entry.best)
		end
	end
	return table.concat(lines, "\n")
end

local function rules()
	return [[Tibiadrome rules

Gather up to five premium players of level 50 or higher on the grey tiles downstairs. Your levels must be within shared experience range. The first player pulls the lever.

The lowest starting level sets the first challenge. You have eight seconds to prepare and two minutes to clear each wave. Defeat costs no experience, skills or equipment. You may retreat through the northern portal. Your teammates can keep fighting.

After leaving, wait one hour before re-entering. Your starting level drops by five. Lorenzo can lower it further.

Every two weeks your best completed wave earns ten Drome Points per level. Ties favour the character with less experience at the time of the clear. Visit Lorenzo to spend your points.]]
end

local boards = {
	{ pos = Position(32291, 32203, 11), id = 36828, read = ranking },
	{ pos = Position(32285, 32208, 11), id = 36829, read = rules },
	{
		pos = Position(32285, 32207, 11),
		id = 36830,
		read = function()
			return "Active combat modifiers\n\n" .. D.modifierText(D.rotation(os.time()))
		end,
	},
}

for _, board in ipairs(boards) do
	local action = Action()
	function action.onUse(player, item, fromPosition, target, toPosition)
		if toPosition ~= board.pos or not D.object(board.pos, board.id) then
			return false
		end
		player:showTextDialog(board.id, board.read(player))
		return true
	end
	action:position(board.pos)
	action:register()
end

local cube = Action()
function cube.onUse(player, item)
	if item:getId() ~= 36827 then
		return false
	end
	if item:transform(D.randomPotion(), 1) then
		player:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
	end
	return true
end
cube:id(36827)
cube:register()
