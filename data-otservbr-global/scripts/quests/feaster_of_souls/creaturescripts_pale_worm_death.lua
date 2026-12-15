local quest = FeasterOfSouls
function quest.wormVictory(player)
	player:setStorageValue(quest.storage.PaleWormKilled, 1)
	quest.advance(player, 18)
	local received = Storage.Quest.U12_30.PoltergeistOutfits.Received
	if player:getStorageValue(received) < 1 then
		player:addOutfit(1271, 0)
		player:addOutfit(1270, 0)
		player:setStorageValue(received, 1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You received the Poltergeist outfit. Report to Para Norbert.")
	end
end
