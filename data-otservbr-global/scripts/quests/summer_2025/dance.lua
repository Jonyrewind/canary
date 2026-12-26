local quest = SummerQuests
local center = Position(32967, 31419, 6)
local marks = {
	Position(32960, 31417, 6),
	Position(32963, 31415, 6),
	Position(32967, 31414, 6),
	Position(32971, 31415, 6),
	Position(32974, 31417, 6),
	Position(32974, 31421, 6),
	Position(32971, 31423, 6),
	Position(32970, 31419, 6),
	Position(32967, 31417, 6),
	Position(32967, 31421, 6),
	Position(32967, 31424, 6),
	Position(32964, 31419, 6),
	Position(32963, 31423, 6),
	Position(32960, 31421, 6),
}
local activeMark = 51655
local idleMark = 51292
local icon = "red-moon-dance"
local spiritName = "Angry Orc Ancestor Spirit"
local spawnTiles = { Position(32965, 31419, 6), Position(32969, 31419, 6) }
local active = {}
local seconds = 0

local function rotate()
	local candidates = {}
	for index, pos in ipairs(marks) do
		if not active[index] and (quest.at(pos, idleMark) or quest.at(pos, activeMark)) then
			table.insert(candidates, index)
		end
	end
	local nextMarks = {}
	for _ = 1, math.min(4, #candidates) do
		local index = table.remove(candidates, math.random(#candidates))
		nextMarks[index] = true
	end
	for index, pos in ipairs(marks) do
		if nextMarks[index] then
			local item = quest.at(pos, idleMark)
			if item then
				item:transform(activeMark)
			end
			pos:sendMagicEffect(CONST_ME_MAGIC_RED)
		else
			local item = quest.at(pos, activeMark)
			if item then
				item:transform(idleMark)
			end
		end
	end
	active = nextMarks
end

local function updateSpirits(required)
	local count = 0
	for _, creature in ipairs(Game.getSpectators(center, false, false, 24, 24, 24, 24) or {}) do
		if creature:isMonster() and creature:getName() == spiritName and not creature:getMaster() then
			if count < required then
				count = count + 1
			else
				creature:remove()
			end
		end
	end
	for i = count + 1, required do
		Game.createMonster(spiritName, spawnTiles[i], true)
	end
end

local function score(player)
	local pos = player:getPosition()
	local delta = -1
	for index in pairs(active) do
		if pos == marks[index] and quest.at(pos, activeMark) then
			delta = 2
			break
		end
	end
	local data = quest.data(player)
	local previous = data:get("dance") or 0
	local charges = math.max(0, math.min(50, previous + delta))
	if charges ~= previous then
		data:set("dance", charges)
	end
	if charges == 50 then
		quest.advance(player, quest.tusks, 3)
		player:removeIcon(icon)
		pos:sendMagicEffect(CONST_ME_HOLYAREA)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "YOU HAVE APPEASED THE ORCISH ANCESTORS!")
	else
		player:setIcon(icon, CreatureIconCategory_Quests, CreatureIconQuests_BloodDrop, charges)
	end
end

local dance = GlobalEvent("RedMoonDance")
function dance.onThink()
	local dancers = {}
	for _, player in ipairs(Game.getPlayers()) do
		local pos = player:getPosition()
		local dancing = player:getStorageValue(quest.tusks) == 2
		if dancing and pos.z == center.z and math.abs(pos.x - center.x) <= 7 and math.abs(pos.y - center.y) <= 5 then
			table.insert(dancers, player)
		elseif player:getIcon(icon) then
			if dancing and (quest.data(player):get("dance") or 0) > 1 then
				score(player)
			else
				player:removeIcon(icon)
				quest.data(player):set("dance", 0)
			end
		end
	end

	updateSpirits(#dancers > 0 and 2 or 0)
	if not next(active) then
		rotate()
		seconds = 0
		return true
	end
	for _, player in ipairs(dancers) do
		score(player)
	end
	seconds = seconds + 1
	if seconds == 5 then
		rotate()
		seconds = 0
	end
	return true
end

dance:interval(1000)
dance:register()
