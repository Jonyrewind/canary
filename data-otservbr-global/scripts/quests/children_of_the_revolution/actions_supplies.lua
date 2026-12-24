local supplies = Action()
local locations = {
	[10065] = { position = Position(33225, 31153, 8), key = "revolution-crate", reward = 10247 },
	[10246] = { position = Position(33227, 31154, 7), key = "revolution-fish", reward = 10218 },
}

function supplies.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local kv = player:kv()
	if not kv:get("revolution-active") then
		return false
	end
	local source = locations[item.itemid]
	if source then
		local tile = Tile(source.position)
		if fromPosition ~= source.position or not tile or not tile:getItemById(item.itemid) then
			return false
		end
		if source.reward == 10218 and not kv:get("revolution-crate") then
			player:sendCancelMessage("Collect the weapons crate first.")
			return true
		end
		if kv:get(source.key) then
			player:sendCancelMessage("You already collected these supplies.")
			return true
		end
		local collected = player:addItem(source.reward, 1, false)
		if not collected then
			player:sendCancelMessage("Make room for the supplies first.")
			return true
		end
		if source.reward == 10218 and not player:addItem(10218, 1, false) then
			collected:remove(1)
			player:sendCancelMessage("Make room for two fish first.")
			return true
		end
		kv:set(source.key, true)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, source.reward == 10218 and "You found two corned fish." or "You found a weapons crate.")
		return true
	end

	local tile = Tile(toPosition)
	if not tile or toPosition.z ~= 7 or not kv:get("revolution-fish") or kv:get("revolution-fed") then
		return false
	end
	local west = toPosition.x == 33259 and toPosition.y >= 31158 and toPosition.y <= 31161
	local south = toPosition.y == 31161 and toPosition.x >= 33260 and toPosition.x <= 33262
	if not (west and tile:getItemById(2293) or south and tile:getItemById(2294)) then
		return false
	end
	if not kv:get("revolution-greeted") then
		player:sendCancelMessage("Greet the prisoners first.")
		return true
	end
	if item:remove(1) then
		kv:remove("revolution-greeted")
		if not player:hasAchievement(4) then
			player:addAchievement(4)
		end
		kv:set("revolution-fed", true)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You pass a fish through the bars to the prisoners.")
	end
	return true
end

supplies:id(10065, 10246, 10218)
supplies:register()
