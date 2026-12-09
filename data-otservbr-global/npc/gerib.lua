local registerNpc = dofile(DATA_DIRECTORY .. "/lib/functions/oskayaat_npc.lua")

registerNpc({
	name = "Gerib",
	outfit = { lookType = 134, lookHead = 58, lookBody = 68, lookLegs = 95, lookFeet = 77 },
	flags = { profession = "banker" },
	speechBubble = SPEECHBUBBLE_BANKER,
	greeting = "Welcome, |PLAYERNAME|. I can help with your {bank} account or {trade} you postal supplies.",
	shop = {
		{ itemName = "label", clientId = 3507, buy = 1 },
		{ itemName = "letter", clientId = 3505, buy = 8 },
		{ itemName = "parcel", clientId = 3503, buy = 15 },
	},
}, function(npc, creature, player, message, npcHandler)
	npc:parseBank(message, npc, creature, npcHandler)
	npc:parseGuildBank(message, npc, creature, player:getId(), npcHandler)
	npc:parseBankMessages(message, npc, creature, npcHandler)
	return true
end)
