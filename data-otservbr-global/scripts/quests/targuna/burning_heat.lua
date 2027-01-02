local missionKey = "targuna.burning-heat"
local fireId = 2123
local fireTiles = {}
for x = 32427, 32429 do
	for y = 32651, 32653 do
		table.insert(fireTiles, Position(x, y, 14))
	end
end

local pressed = {}
local count = 0
local function lightCrossing()
	pressed = {}
	count = 0
	for _, position in ipairs(fireTiles) do
		local tile = Tile(position)
		if tile and not tile:getItemById(fireId) then
			Game.createItem(fireId, 1, position)
		end
	end
	return true
end

local startup = GlobalEvent("TargunaBurningHeat")
startup.onStartup = lightCrossing
startup:register()
if Game.getGameState() == GAME_STATE_NORMAL then
	lightCrossing()
end

local slabs = {
	Position(32399, 32658, 14),
	Position(32414, 32621, 14),
	Position(32438, 32627, 14),
	Position(32447, 32664, 14),
}
local slab = MoveEvent()
function slab.onStepIn(creature, item, position)
	local player = creature:getPlayer()
	if not player or player:getPosition() ~= position then
		return true
	end
	local tile = Tile(position)
	if not tile or not tile:getItemById(53095) then
		return true
	end
	player:sendTextMessage(MESSAGE_POTION, "*clunk*")
	for index, source in ipairs(slabs) do
		if source == position and not pressed[index] then
			pressed[index] = true
			count = count + 1
			if count == #slabs then
				for _, fieldPosition in ipairs(fireTiles) do
					local field = Tile(fieldPosition):getItemById(fireId)
					if field then
						field:remove()
					end
				end
				addEvent(lightCrossing, 5 * 60 * 1000)
			end
			break
		end
	end
	return true
end
for _, position in ipairs(slabs) do
	slab:position(position)
end
slab:register()

local ramPosition = Position(31926, 31896, 7)
local turnips = Action()
function turnips.onUse(player, item, fromPosition, target, toPosition)
	if toPosition ~= ramPosition or player:getQuestProgress(missionKey) ~= 4 then
		return false
	end
	local tile = Tile(ramPosition)
	if not tile or not tile:getItemById(53439) or not item:remove(1) then
		return false
	end
	if not player:addMount(245) then
		player:addItem(53073, 1)
		return false
	end
	player:kv():set(missionKey, 5)
	player:updateStorage(missionKey, 5, 4, systemTime())
	player:addAchievement("A reliable Friend")
	return true
end
turnips:id(53073)
turnips:register()
