local plants = {
	[10715] = 12229,
	[10716] = 12230,
	[10717] = 12231,
	[9886] = 12232,
	[10718] = 12233,
	[10719] = 12234,
	[10720] = 12235,
}

local function nearChartan(player)
	for _, creature in ipairs(Game.getSpectators(player:getPosition(), false, false, 3, 3, 3, 3)) do
		if creature:isNpc() and creature:getName() == "Chartan" and creature:isInteractingWithPlayer(player) then
			return true
		end
	end
	return false
end

local samples = Action()

function samples.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local kv = player:kv()
	if not kv:get("zao-collect") then
		return false
	end
	local fruit = plants[item.itemid]
	local sample = fruit or item.itemid
	local flag = 2 ^ (sample - 12229)
	local tasted = kv:get("zao-tasted") or 0
	if bit.band(tasted, flag) ~= 0 then
		player:sendCancelMessage("You already tasted this sample.")
		return true
	end
	if fruit then
		if fromPosition.z ~= 7 or fromPosition.x < 33024 or fromPosition.x >= 33280 or fromPosition.y < 30976 or fromPosition.y > 31099 then
			return false
		end
		if player:getItemCount(fruit) > 0 then
			player:sendCancelMessage("You already have this sample.")
		elseif player:addItem(fruit, 1, false) then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You gathered a sample of " .. ItemType(fruit):getName() .. ".")
		else
			player:sendCancelMessage("Make room for the sample first.")
		end
	elseif not nearChartan(player) then
		player:sendCancelMessage("Greet Chartan and taste the sample near him.")
	elseif item:remove(1) then
		kv:set("zao-tasted", tasted + flag)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, tasted + flag == 127 and "You tasted all seven samples. Tell Chartan about {collect}." or "You taste the strange sample.")
	end
	return true
end

for plant, fruit in pairs(plants) do
	samples:id(plant, fruit)
end
samples:register()
