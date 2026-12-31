-- Honor existing passage unlocks when sailing back with Captain Indigo.
local unlockKey = "captain-indigo-thais-passage"
local sailPassId = 53167
local unlockCost = 5000

return function(npcHandler, destinationName, destination, decline)
	local keywordHandler = npcHandler:getKeywordHandler()
	local outbound = destinationName == "Targuna"
	local fare = outbound and 110 or 0
	local travel = { npcHandler = npcHandler, cost = fare, destination = destination }

	local function bookPassage(npc, player, message, keywords, parameters, node)
		if not npcHandler:checkInteraction(npc, player) then
			return false
		end
		if (player:kv():get("npc-exhaustion") or 0) > os.time() then
			npcHandler:say("Please wait a moment before boarding again.", npc, player)
			npcHandler:resetNpc(npc, player)
			return true
		end
		if parameters.unlockWith and not player:isPzLocked() and not player:kv():get(unlockKey) then
			if parameters.unlockWith == "pass" and not player:removeItem(sailPassId, 1) then
				npcHandler:say("You need a Sail Pass.", npc, player)
				npcHandler:resetNpc(npc, player)
				return true
			end
			if parameters.unlockWith == "gold" and not player:removeMoneyBank(unlockCost) then
				npcHandler:say(("You need %d gold or a Sail Pass to unlock passage to Thais."):format(unlockCost), npc, player)
				npcHandler:resetNpc(npc, player)
				return true
			end
			player:kv():set(unlockKey, true)
		end
		return StdModule.travel(npc, player, message, keywords, travel, node)
	end

	local function addBooking(text, unlockWith, condition)
		local offer = keywordHandler:addKeyword({ destinationName:lower() }, StdModule.say, { npcHandler = npcHandler, text = text, cost = fare }, condition)
		offer:addChildKeyword({ "%f[%a]yes%f[%A]" }, bookPassage, { npcHandler = npcHandler, unlockWith = unlockWith })
		offer:addChildKeyword({ "%f[%a]no%f[%A]" }, StdModule.say, { npcHandler = npcHandler, message = decline, reset = true })
	end

	if outbound then
		addBooking("Do you seek a passage to Targuna for |TRAVELCOST|?")
		return
	end

	addBooking("You want me to sail you to Thais?", nil, function(player)
		return player:kv():get(unlockKey)
	end)
	addBooking("May I take one Sail Pass? It covers this trip to Thais and every return trip with me.", "pass", function(player)
		return player:getItemCount(sailPassId) > 0
	end)
	addBooking(("One Sail Pass or %d gold covers this trip to Thais and every return trip with me. Shall I take the gold?"):format(unlockCost), "gold")
end
