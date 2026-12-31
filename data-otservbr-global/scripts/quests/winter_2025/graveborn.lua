local quest = WinterQuests
local stage = quest.roost

local function credit(player, key, amount)
	local data = quest.data(player)
	local total = (data:get(key) or 0) + amount
	data:set(key, total)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, key .. " entries remaining: " .. total)
end

local function portal(x, y, z, id, destination, consumes)
	quest.step(Position(x, y, z), id, function(player, previous)
		local freeAccess = configManager.getBoolean(configKeys.TOGGLE_FREE_QUEST)
		if not freeAccess and (player:getStorageValue(stage) < 9 or not player:isPremium()) then
			player:sendCancelMessage("Finish the four hoards and report to S'Zallar.")
		elseif not freeAccess and consumes and (quest.data(player):get(consumes) or 0) < 1 then
			player:sendCancelMessage(consumes == "Forsaken" and "Use a fetid heart to obtain five entries." or "Use a cryptic fossil to obtain two entries.")
		elseif quest.travel(player, destination) then
			if not freeAccess and consumes then
				credit(player, consumes, -1)
			end
			return
		end
		player:teleportTo(previous, true)
	end)
end

portal(32821, 31533, 10, 11553, Position(32881, 31599, 11))
portal(32823, 31533, 10, 11553, Position(32936, 31546, 13), "Unhallowed")
portal(32881, 31594, 11, 35498, Position(32874, 31629, 11), "Forsaken")
for _, entry in ipairs({
	{ Position(32881, 31598, 11), 11553, Position(32821, 31534, 10) },
	{ Position(32936, 31545, 13), 11553, Position(32823, 31534, 10) },
	{ Position(32874, 31628, 11), 35498, Position(32881, 31595, 11) },
}) do
	quest.step(entry[1], entry[2], function(player)
		quest.travel(player, entry[3])
	end)
end

local access = Action()
function access.onUse(player, item)
	if item:getTopParent() ~= player or player:getStorageValue(stage) < 9 then
		return false
	end
	local fossil = item:getId() == 52709
	if item:remove(1) then
		credit(player, fossil and "Unhallowed" or "Forsaken", fossil and 2 or 5)
	end
	return true
end
access:id(52708, 52709)
access:register()

local head = Action()
function head.onUse(player, item)
	if item:getTopParent() ~= player then
		return false
	end
	local current = player:getStorageValue(stage)
	local pos = player:getPosition()
	if current == 1 and pos.z == 7 and pos.x >= 32776 and pos.x <= 32830 and pos.y >= 31532 and pos.y <= 31616 then
		quest.advance(player, stage, 2)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Investigate the cemetery to the north.")
	elseif current >= 4 and current <= 7 and quest.data(player):get("attuned") == current then
		quest.advance(player, stage, current + 1)
		quest.data(player):remove("attuned")
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The spirit acknowledges your discovery. Check your journal for your next destination.")
	elseif current >= 11 and item:getId() ~= 52873 and (quest.data(player):get("charge") or 0) <= os.time() then
		if item:transform(52873) then
			item:decay()
			quest.data(player):set("charge", os.time() + 14 * 86400)
			credit(player, "Forsaken", 1)
			credit(player, "Unhallowed", 1)
		end
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The guardian is silent. Check your quest log.")
	end
	return true
end
head:id(51976, 52873, 52874)
head:register()

local resets = {
	[52710] = "Fatal Bug",
	[52711] = "Eldritch Dragon Lord",
	[52712] = "The Gravedigger",
	[52714] = "Bone Overlord",
	[52727] = "Ice Horror",
	[52746] = "Court Warlock",
}
local reset = Action()
function reset.onUse(player, item, fromPosition, target)
	local name = resets[item:getId()]
	if target ~= player or item:getTopParent() ~= player or player:canFightBoss(name) then
		return false
	end
	if item:remove(1) then
		player:setBossCooldown(name, 0)
		player:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
	end
	return true
end
for id in pairs(resets) do
	reset:id(id)
end
reset:register()
