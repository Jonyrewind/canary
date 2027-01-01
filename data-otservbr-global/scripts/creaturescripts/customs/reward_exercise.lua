local winReward = CreatureEvent("WinReward")

function winReward.onLogin(player)
	if configManager.getBoolean(configKeys.TOGGLE_RECEIVE_REWARD) and player:getTown():getId() >= TOWNS_LIST.AB_DENDRIEL then
		if (player:kv():get("exercise-weapon-reward-ready-at") or 0) <= os.time() then
			player:sendTextMessage(MESSAGE_LOGIN, "You can receive an exercise weapon using command !reward")
		end
	end
	return true
end

if configManager.getBoolean(configKeys.TOGGLE_RECEIVE_REWARD) then
	winReward:register()
end
