local internalNpcName = "Curos"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 2000
npcConfig.walkRadius = 2

npcConfig.outfit = {
	lookType = 29,
}

npcConfig.flags = {
	floorchange = false,
	profession = "trader",
}
npcConfig.speechBubble = SPEECHBUBBLE_TRADE

local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)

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

npcType.onSay = function(npc, creature, type, message)
	npcHandler:onSay(npc, creature, type, message)
end

npcType.onCloseChannel = function(npc, creature)
	npcHandler:onCloseChannel(npc, creature)
end

local TheNewFrontier = Storage.Quest.U8_54.TheNewFrontier
local AnUneasyAlliance = Storage.Quest.U8_54.AnUneasyAlliance
local tasks = {
	{
		request = {
			"Sometimes even a Mooh'Tah master gets sentimental. We rarely have the opportunity to drink some milk here in this strange land. ...",
			"As you travel a lot, you might have the opportunity to get some. So bring me a bucket full of milk!",
		},
		question = "Do you have a bucket of milk for me?",
		reward = "Hmm, milk. The source of all life! Here is your reward.",
		item = 2873,
		subtype = 9,
		experience = 800,
		gold = 650,
	},
	{
		request = {
			"We are breeding more and more wolves for our elite cavalry. Unfortunately the orcs have killed nearly all giant caimans that lived here with the lizards. ...",
			"Those vile predators delivered the finest meat to raise the most fierce war wolves. These days such food has become rare. At least the leader of the wolf pack needs some caiman steaks now and then. ...",
			"In the lizard territory you'll find some remaining caimans. Take an obsidian knife and slice a caiman steak from one of their corpses.",
		},
		question = "Did you bring me a caiman steak?",
		reward = "Excellent. This will serve well to satisfy the hunger of the pack leader at least for now. Here is your reward.",
		item = 10219,
		experience = 1800,
		gold = 2250,
	},
	{
		request = {
			"Some time ago, we pursued the lizards through the mountains. Sadly, one of our youngest members led his troop into an ambush and was slain. ...",
			"The survivors buried him, but only rarely someone of us manages to visit his grave to honour him. ...",
			"You'll find his grave in the mountains north of here. His grave is in the western part of the mountains at the shore. Meditate on his grave about his failure to honour him.",
		},
		reward = "Though I don't feel the contemplation of true meditation in you, I guess it's the best I can expect of a human. Here is a small reward for your efforts.",
		experience = 1100,
		gold = 1000,
	},
	{
		request = {
			"While we have driven the lizards back behind the mountains, there are still things that simply can't be fought. When the lizards fled, they left some evil spirits behind. ...",
			"These spirits haunt our orcs and drive them mad. It will be your task to appease one of these spirits. ...",
			"You will need a flute. Travel to the haunted trees in the east, close to the shore as well as close to the mountain. ...",
			"Play the flute until you appeased the spirit. You'll have to fight its minions whenever you fail. You can't appease the spirit while it has its visible form, so you might have to wait a bit between your tries.",
		},
		reward = "So the spirits have found some peace for a while. And you have earned yourself a reward.",
		experience = 1400,
		gold = 750,
	},
}

local function dailyTask(npc, creature, player, message)
	local id = player:getId()
	local topic = npcHandler:getTopic(id) or 0
	npcHandler:setTopic(id, 0)
	local kv = player:kv()
	if player:getStorageValue(AnUneasyAlliance.Questline) < 5 then
		npcHandler:say("Finish your {mission} first.", npc, creature)
		return
	end
	if not player:isPremium() then
		npcHandler:say("These tasks require a premium account.", npc, creature)
		return
	end
	if (kv:get("curos-ready-at") or kv:get("curos-milk-ready-at") or 0) > os.time() then
		npcHandler:say("Come back later. I have no work for you yet.", npc, creature)
		return
	end

	local taskId = kv:get("curos-task")
	if not taskId and kv:get("curos-milk-assigned") then
		taskId = 1
		kv:set("curos-task", taskId)
		kv:remove("curos-milk-assigned")
	end
	if not taskId then
		if topic == 2 and MsgContains(message, "yes") then
			taskId = math.random(#tasks)
			kv:set("curos-task", taskId)
			npcHandler:say(tasks[taskId].request, npc, creature)
		else
			npcHandler:say("There is nothing of urgency to be done right now. But you may improve your status buy doing some minor tasks to show your courage and dedication. Are you ready for that?", npc, creature)
			npcHandler:setTopic(id, 2)
		end
		return
	end

	local task = tasks[taskId]
	if MsgContains(message, "mission") then
		npcHandler:say(task.request, npc, creature)
		return
	end
	if task.item then
		if topic ~= 3 or not MsgContains(message, "yes") then
			npcHandler:say(task.question, npc, creature)
			npcHandler:setTopic(id, 3)
			return
		end
		if not player:removeItem(task.item, 1, task.subtype or -1) then
			npcHandler:say(task.request, npc, creature)
			return
		end
	elseif not kv:get("curos-complete") then
		npcHandler:say(task.request, npc, creature)
		return
	end

	kv:set("curos-ready-at", os.time() + 20 * 60 * 60)
	kv:remove("curos-task")
	kv:remove("curos-complete")
	player:addExperience(task.experience, true)
	player:addMoney(task.gold)
	if taskId == 1 and not player:hasAchievement("The Milkman") then
		player:addAchievement("The Milkman")
	end
	npcHandler:say(task.reward, npc, creature)
end

local function creatureSayCallback(npc, creature, type, message)
	local player = Player(creature)
	local playerId = player:getId()

	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	local topic = npcHandler:getTopic(playerId) or 0
	if MsgContains(message, "task") or (MsgContains(message, "mission") and player:getStorageValue(AnUneasyAlliance.Questline) >= 5) or (topic >= 2 and MsgContains(message, "yes")) then
		dailyTask(npc, creature, player, message)
	elseif topic >= 2 then
		npcHandler:setTopic(playerId, 0)
	elseif MsgContains(message, "mission") then
		if player:getStorageValue(TheNewFrontier.Questline) == 16 then
			npcHandler:say("You come here to ask us to spare your people? This land has no tolerance for the weak, we have it neither. If you want us to consider you as useful for us, you'll have to prove it in a {test} of strength and courage. ", npc, creature)
			npcHandler:setTopic(playerId, 1)
		elseif player:getStorageValue(TheNewFrontier.Questline) == 18 then
			npcHandler:say({
				"We have seen that you can fight and survive. Yet, it will also need cleverness and courage to survive in these lands. We might see later if you've got what it takes. ...",
				"However, I stand to my word - our hordes will spare your insignificant piece of rock for now. Time will tell if you are worthy living next to us. ...",
				"Still, it will take years until we might consider you as an ally, but this is a start at least.",
			}, npc, creature)
			player:setStorageValue(TheNewFrontier.Questline, 19)
			player:setStorageValue(TheNewFrontier.Mission06, 4) --Questlog, The New Frontier Quest "Mission 06: Days Of Doom"
		elseif player:getStorageValue(TheNewFrontier.Mission06) >= 5 and player:getStorageValue(AnUneasyAlliance.Questline) < 1 then --An Uneasy Alliance Quest
			npcHandler:say({
				"So you still think you can be of any use for us? Words are cheap and easy. Admittedly, you've passed our first test but even some resilient beast might have accomplished that. ...",
				"Your actions will tell if you are only yelping for attention like a puppy or if you have the teeth of a wolf. ...",
				"A first tiny step was taken. You survived the test and ensured the survival of your allies for a while. Now it is time to make the next step. ...",
				"So listen human: Our rule over the orcs is not unchallenged. Of course now and then someone shows up who thinks he can defeat us. Usually these fights end fast and bloody in the ring. ...",
				"Right now, some coward from our midst, who is too afraid to face us in single combat, has gathered a group of followers, hoping more will follow and change sides. ...",
				"With your help, his defeat will not only be deadly but also humiliating and so discourage others to follow his example. ...",
				"You will seek out this rebel commander in his hideout and kill him. We will show them that not even a Mooh'Tah master is needed to get rid of such wannabe leaders but that a mere human can handle them. ...",
				"Find him in the mountain north-west of here and kill him. If you find any loot, you can keep it.",
			}, npc, creature)
			player:setStorageValue(AnUneasyAlliance.Questline, 1)
			player:setStorageValue(AnUneasyAlliance.QuestDoor, 0)
		elseif player:getStorageValue(AnUneasyAlliance.Questline) == 1 and player:getStorageValue(AnUneasyAlliance.QuestDoor) == 1 then
			npcHandler:say("With the death of their leader, the rebels return to our camps one by one, deeply humiliated. It might be a wise decision to let a useful tool like you continue to exist.", npc, creature)
			player:setStorageValue(AnUneasyAlliance.Questline, 2)
		elseif player:getStorageValue(AnUneasyAlliance.Questline) == 2 then
			npcHandler:say({
				"We are aware that the lizards use magic to spy on us. In the Dragonblaze Mountains north of here, there is a tower which can only be entered through one of their underground fortresses. ...",
				"In this tower, there must be some accessory used for magical scrying. Some pond, a crystal ball, or a mirror maybe - it has to be something shiny. ...",
				"Usually we would send one of our youngsters on such a mission, but we are few and there is little new blood in our ranks. ...",
				"We can't send a Mooh'Tah master on such a trivial assignment, neither can we use orcs for an infiltration mission. ...",
				"This is your chance to show us your potential. Infiltrate this tower and destroy their scrying device. Once you have blinded our enemy, we might respect you somewhat more.",
			}, npc, creature)
			player:setStorageValue(AnUneasyAlliance.Questline, 3)
		elseif player:getStorageValue(AnUneasyAlliance.Questline) == 4 then
			npcHandler:say({
				"Finally, our enemy's vision is obscured. Now we can move in for some more daring raids until they replace their scrying device. You have proven yourself brave and useful so far. With that, you bought your allies some more days to live. ...",
				"Here is a reward. It's a strange tome that we've found in the lizard ruins. Maybe it is of some value for you or your allies.",
			}, npc, creature)
			player:setStorageValue(AnUneasyAlliance.Questline, 5)
			player:addItem(10217)
		end
	elseif MsgContains(message, "test") then
		if npcHandler:getTopic(playerId) == 1 then
			npcHandler:say({
				"First we will test your strength and endurance. You'll have to face one of the most experienced Mooh'Tah masters. As you don't stand a chance to beat such an opponent, your test will be simply to survive. ...",
				"Face him in a battle and survive for two minutes. If you do, we will be willing to assume that your are prepared for the life in these lands. Enter the ring of battle, close to my quarter. Return to me after you have passed this test.",
			}, npc, creature)
			npcHandler:setTopic(playerId, 0)
			player:setStorageValue(TheNewFrontier.Questline, 17)
			player:setStorageValue(TheNewFrontier.Mission06, 2) --Questlog, The New Frontier Quest "Mission 06: Days Of Doom"
		end
	end
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:setMessage(MESSAGE_GREET, "Be greeted blank skin.")
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

-- npcType registering the npcConfig table
npcType:register(npcConfig)
