local config = {
	items = {
		{ id = 35284, charges = 64400 },
		{ id = 35279, charges = 64400 },
		{ id = 35281, charges = 64400 },
		{ id = 35283, charges = 64400 },
		{ id = 35282, charges = 64400 },
		{ id = 35280, charges = 64400 },
		{ id = 44066, charges = 64400 },
		{ id = 50294, charges = 64400 },
	},
	cooldownSeconds = 24 * 60 * 60,
}

local function rewardReady(player)
	local readyAt = player:kv():get("exercise-weapon-reward-ready-at") or 0
	local remaining = readyAt - os.time()
	if remaining > 0 then
		local hours = math.ceil(remaining / 3600)
		player:sendTextMessage(MESSAGE_LOOK, string.format("You already received your exercise weapon reward. Come back in %d %s.", hours, hours == 1 and "hour" or "hours"))
		return false
	end
	return true
end

local function sendExerciseRewardModal(player)
	local window = ModalWindow({
		title = "Exercise Reward",
		message = "choose a item",
	})
	for _, it in pairs(config.items) do
		local iType = ItemType(it.id)
		if iType then
			window:addChoice(iType:getName(), function(player, button, choice)
				if button.name ~= "Select" or not rewardReady(player) then
					return true
				end

				local inbox = player:getStoreInbox()
				if inbox and inbox:getSize() < inbox:getMaxCapacity() and player:getFreeCapacity() >= iType:getWeight() then
					local item = inbox:addItem(it.id, it.charges)
					if item then
						item:setActionId(IMMOVABLE_ACTION_ID)
						item:setAttribute(ITEM_ATTRIBUTE_STORE, systemTime())
						item:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, string.format("You won this exercise weapon as a reward to be a %s player. Use it in a dummy!\nHave a nice game..", configManager.getString(configKeys.SERVER_NAME)))
					else
						player:sendTextMessage(MESSAGE_LOOK, "You need to have capacity and empty slots to receive.")
						return
					end
					player:sendTextMessage(MESSAGE_LOOK, string.format("Congratulations, you received a %s with %i charges in your store inbox.", iType:getName(), it.charges))
					player:kv():set("exercise-weapon-reward-ready-at", os.time() + config.cooldownSeconds)
				else
					player:sendTextMessage(MESSAGE_LOOK, "You need to have capacity and empty slots to receive.")
				end
			end)
		end
	end
	window:addButton("Select")
	window:addButton("Close")
	window:setDefaultEnterButton(0)
	window:setDefaultEscapeButton(1)
	window:sendToPlayer(player)
end

local exerciseRewardModal = TalkAction("!reward")
function exerciseRewardModal.onSay(player, words, param)
	if not configManager.getBoolean(configKeys.TOGGLE_RECEIVE_REWARD) or player:getTown():getId() < TOWNS_LIST.AB_DENDRIEL then
		return true
	end
	if rewardReady(player) then
		sendExerciseRewardModal(player)
	end
	return true
end

exerciseRewardModal:separator(" ")
exerciseRewardModal:groupType("normal")
exerciseRewardModal:register()
