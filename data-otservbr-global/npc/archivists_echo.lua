local name = "Archivist's Echo"
local npcType = Game.createNpcType(name)
local npcConfig = {
	name = name,
	description = name,
	health = 100,
	maxHealth = 100,
	walkInterval = 0,
	walkRadius = 0,
	outfit = { lookType = 48 },
	flags = { floorchange = false, profession = "normal" },
	speechBubble = SPEECHBUBBLE_NORMAL,
}

local npcHandler = NpcHandler:new(KeywordHandler:new())
npcType.onThink = function(npc, interval)
	npcHandler:onThink(npc, interval)
end
npcType.onAppear = function(npc, creature)
	npcHandler:onAppear(npc, creature)
end
npcType.onDisappear = function(npc, creature)
	npcHandler:onDisappear(npc, creature)
end
npcType.onMove = function(npc, creature, fromPosition, toPosition)
	npcHandler:onMove(npc, creature, fromPosition, toPosition)
end
npcType.onSay = function(npc, creature, messageType, message)
	npcHandler:onSay(npc, creature, messageType, message)
end
npcType.onCloseChannel = function(npc, creature)
	npcHandler:onCloseChannel(npc, creature)
end

npcHandler:setMessage(MESSAGE_GREET, "The archive below the city is sealed, |PLAYERNAME|. If Ahau has fallen, say {yes} and I can show you the way.")
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, function(npc, creature, _, message)
	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end
	local player = Player(creature)
	local quest = IksupanPartTwo
	if MsgContains(message, "yes") then
		if not quest.hasDefeatedAhau(player) then
			npcHandler:say("My memory is bound here while Ahau endures. Come back after defeating him.", npc, creature)
			return true
		end
		quest.progress(player):set("part-two-started", true)
		npcHandler:say("Take the southern blue flame to Last Stand. Follow the marked stones north and take the stairs. Ask me about the {keys} if you lose your way.", npc, creature)
	elseif MsgContains(message, "seals") then
		npcHandler:say("{Atab} guards the East Key. Ask about the {caches} for the South Key. Repair the {pipes} and search the ornate case for the West Key. Restore the {reservoir}, consecrate three doors, and search the bones for the North Key. An Aucar can also ask about {regalia}.", npc, creature)
	elseif MsgContains(message, "keys") then
		npcHandler:say("{Atab} guards the East Key. Ask about the {caches} for the South Key. Repair the {pipes} and search the ornate case for the West Key. Restore the {reservoir}, consecrate three doors, and search the bones for the North Key.", npc, creature)
	elseif MsgContains(message, "caches") then
		npcHandler:say("Check the chest near the Undercity entrance, the crate in the southeast room, and the crate in the sealed vault. The South Key is transferred among these caches.", npc, creature)
	elseif MsgContains(message, "atab") then
		npcHandler:say("Find Atab at (34008, 31591, 10). Energy attacks charge his blast. Back away when he warns you. An Aucar with the first adornment may be drawn into the vault while fighting him alone.", npc, creature)
	elseif MsgContains(message, "pipes") then
		npcHandler:say("Look for the basin control at (34077, 31580, 10). Select a direction in the hub, then repair that branch at the far end. The central console checks all four repairs.", npc, creature)
	elseif MsgContains(message, "reservoir") then
		npcHandler:say("Take an Ancient Iks Ritual Chalice down the stairs near (34072, 31553, 10). Use it on the bucket beside the stairs and push the Ritualwater into one of the basins to the north.", npc, creature)
	elseif MsgContains(message, "regalia") then
		local lookType = player:getSex() == PLAYERSEX_FEMALE and 1598 or 1597
		if not quest.hasDefeatedAhau(player) or not player:hasOutfit(lookType) then
			npcHandler:say("Return after defeating Ahau and claiming the Ancient Aucar outfit.", npc, creature)
		elseif quest.hasAucarAddon(player) then
			npcHandler:say("Your first adornment is already bound to the outfit.", npc, creature)
		elseif player:getItemCount(40531) > 0 and player:getItemCount(40532) > 0 and player:getItemCount(40535) > 0 then
			player:addOutfitAddon(1597, 1)
			player:addOutfitAddon(1598, 1)
			npcHandler:say("Your faulds, headpiece, and spear bear the old marks. I have bound the first adornment to your Ancient Aucar outfit.", npc, creature)
		else
			npcHandler:say("Show me a pair of broken Iks faulds, a broken Iks headpiece, and a broken Iks spear so I can read their marks.", npc, creature)
		end
	else
		return false
	end
	return true
end)
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, false)
npcType:register(npcConfig)
