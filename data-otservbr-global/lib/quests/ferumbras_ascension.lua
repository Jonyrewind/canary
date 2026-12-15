FerumbrasAscension = {}

local storage = Storage.Quest.U10_90.FerumbrasAscension
local fount = {
	{ driedId = 2094, filledId = 22166, pos = Position(33421, 32383, 12) },
	{ driedId = 2095, filledId = 22167, pos = Position(33422, 32383, 12) },
	{ driedId = 2096, filledId = 22168, pos = Position(33421, 32384, 12) },
	{ driedId = 2097, filledId = 22169, pos = Position(33422, 32384, 12) },
}
local statuePosition = Position(33415, 32379, 12)
local sacrifices = {
	[3661] = { storage = storage.Flower, duplicate = "You already put the grave flower on the blood well." },
	[9685] = { storage = storage.Vampire, duplicate = "You already put the vampire teeth on the blood well." },
	[22158] = { storage = storage.Bone, duplicate = "You already put the bones on the blood well." },
	[22170] = { storage = storage.Ring2, duplicate = "You already put the signet ring on the blood well." },
}

local function getDriedWell(well)
	local tile = Tile(well.pos)
	return tile and tile:getItemById(well.driedId)
end

function FerumbrasAscension.sacrifice(player, item, toPosition)
	local sacrifice = sacrifices[item:getId()]
	local count = player:getStorageValue(storage.Fount)
	if not sacrifice or count >= #fount then
		return false
	end

	local targetWell
	for _, well in ipairs(fount) do
		if toPosition == well.pos then
			targetWell = getDriedWell(well)
			break
		end
	end
	if not targetWell or targetWell:getActionId() ~= 53805 then
		return false
	end

	local statueTile = Tile(statuePosition)
	if not statueTile or statueTile:getItemById(22163) then
		return false
	end
	if player:getStorageValue(sacrifice.storage) >= 1 then
		player:say(sacrifice.duplicate, TALKTYPE_MONSTER_SAY)
		return true
	end

	if count == #fount - 1 then
		local driedWells = {}
		for index, well in ipairs(fount) do
			local driedWell = getDriedWell(well)
			if not driedWell then
				return false
			end
			driedWells[index] = driedWell
		end
		for index, driedWell in ipairs(driedWells) do
			driedWell:transform(fount[index].filledId)
			driedWell:setActionId(100)
		end
	end

	player:setStorageValue(sacrifice.storage, 1)
	player:setStorageValue(storage.Fount, math.max(0, count) + 1)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You put the " .. item:getName() .. " into the dried well.")
	toPosition:sendMagicEffect(CONST_ME_DRAWBLOOD)
	item:remove(1)
	return true
end
