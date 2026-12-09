local registerNpc = dofile(DATA_DIRECTORY .. "/lib/functions/oskayaat_npc.lua")

registerNpc({
	name = "Niral",
	outfit = { lookType = 1648, lookHead = 94, lookBody = 95, lookLegs = 86, lookFeet = 81, lookAddons = 1 },
	flags = { profession = "normal" },
	speechBubble = SPEECHBUBBLE_QUEST,
	greeting = "Welcome to the temple, |PLAYERNAME|. Have you heard about the {foxmouse} near the beacon?",
}, function(npc, creature, player, message, npcHandler)
	if not MsgContains(message, "foxmouse") and not MsgContains(message, "toy ball") then
		return false
	end

	local storage = Storage.Quest.U13_20.Oskayaat.ToyBallReceived
	if player:hasMount(218) then
		npcHandler:say("You have already earned the foxmouse's trust.", npc, creature)
	elseif player:getStorageValue(storage) == 1 then
		npcHandler:say("Take the toy ball to the crack by the southern beacon. A foxmouse can sense the curse, even when you look yourself.", npc, creature)
	elseif player:addItem(43901, 1, false) then
		player:setStorageValue(storage, 1)
		npcHandler:say("Take this toy ball to the crack by the southern beacon. Use a purple nightshade blossom first if you are cursed.", npc, creature)
	else
		npcHandler:say("Make some room in your backpack and ask me again.", npc, creature)
	end
	return true
end)
