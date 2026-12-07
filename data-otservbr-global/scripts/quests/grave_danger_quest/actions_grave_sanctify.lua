local storage = Storage.Quest.U12_20.GraveDanger
local graves = {
	{ position = Position(32644, 32394, 8), itemId = 31112, storage = storage.Graves.DarkCathedral },
	{ position = Position(32542, 31846, 6), itemId = 31104, storage = storage.Graves.FemorHills, defiled = true },
	{ position = Position(33376, 32806, 8), itemId = 31112, storage = storage.Graves.Ankrahmun },
	{ position = Position(32959, 31534, 7), itemId = 31100, storage = storage.Graves.Vengoth, defiled = true, entry = Position(32959, 31540, 7) },
	{ position = Position(32776, 31817, 8), itemId = 31116, storage = storage.Graves.Orclands, defiled = true, entry = Position(32773, 31822, 8) },
	{ position = Position(32012, 31558, 7), itemId = 31116, storage = storage.Graves.IceIslands, defiled = true, entry = Position(32012, 31564, 7) },
	{ position = Position(33813, 31624, 9), itemId = 31104, storage = storage.Graves.Kilmaresh },
}
local defiledMessage = "This grave is already defiled and the lich knight has left! There is nothing you can do here."

local function visitGrave(player, grave)
	local tile = Tile(grave.position)
	if not tile or not tile:getItemById(grave.itemId) then
		return false
	end
	return GraveDanger.completeGrave(player, grave.storage)
end

local sanctify = Action()
function sanctify.onUse(player, item, fromPosition, target, toPosition)
	for _, grave in ipairs(graves) do
		if toPosition == grave.position then
			if grave.storage == storage.Graves.Ankrahmun and player:getStorageValue(storage.GaffirKilled) < 1 and player:getStorageValue(grave.storage) < 1 then
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Defeat Gaffir to gain access to this grave.")
				return true
			end
			if visitGrave(player, grave) then
				grave.position:sendMagicEffect(CONST_ME_HOLYAREA)
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, grave.defiled and defiledMessage or "This grave has been sanctified.")
			end
			return true
		end
	end
	return false
end
sanctify:id(31612)
sanctify:register()

local visit = MoveEvent()
function visit.onStepIn(creature, item, position)
	local player = creature:getPlayer()
	if not player then
		return true
	end
	for _, grave in ipairs(graves) do
		if grave.entry == position and visitGrave(player, grave) then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, defiledMessage)
			break
		end
	end
	return true
end
for _, grave in ipairs(graves) do
	if grave.entry then
		visit:position(grave.entry)
	end
end
visit:register()
