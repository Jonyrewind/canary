RevolutionSupplies = {}

local suppliesMenu = "Yezz, I have zzome tazzkzz for you indeed. Mozzt importantly we are in need of zzuppliezz. Furzzermore, zze emperor will zzurely zztrike back zzoon. I've zzought about a zztrategy for a zzmaller zztrike to weaken hizz forzzezz even furzzer."
local chartanMenu = {
	"Yez, of courze. We are in dire need of zome zuppliez. And we alzo need zomeone to collect food and plantz from around Zao. Zere iz alzo ztill zome trouble lurking at ze great gate. ...",
	"You are already familiar to our hit and run tacticz, developed by Zalamon himzelf. A zmaller ztrike now and zen directly at ze gate will weaken hiz forzez and furzer diztract him from ze tunnelz zat connect uz to ze zouz.",
}
local suppliesRequest = {
	"If we want to build up a zzturdy forzze to take on zze emperor, we will need zzufficient amountzz of weaponzz and provizzionzz. Gazzer zzome fish and weaponzz in zze provinzze of Chaochai, but beware, zze army izz zztill guarding zze locationzz. ...",
	"And don't forget our fellow warriorzz who are held prizzoned near zze village. If you can zzneak up to zzem, you should help zzem by giving zzem zzome of zze fish.",
}
local suppliesConfirmation = {
	"I zzee, zzere izz fish, weaponzz and... more fish? And zze prizzonerzz have been zzupplied azz well, very good! ...",
	"Will you give zze itemzz to me?",
}
local collectRequest = {
	"Yez, we need to collect edible plantz and food from around Zao. It would be far more efficient and alzo more convenient if we could zurvive on our own here, wizout any dependenziez on ze Muggy Plainz. ...",
	"My zoldierz brought zome food and ztrange... plantz. Zey zaid zey were ztarving. Literally. And zey juzt tried zome of it. It helped zem to get back here. Zo, it can't be all bad. ...",
	"I want you to go out zere, gazer whatever you can and bring it back here to me. I will zen dezide if it iz of any uze or not. What do you zay?",
}
local collectThanks = {
	"Oh no, ztop, ztop. Enough, you really tazted enough of zem. Are you alright? Well, nozing zere for uz today but I will not let you go like ziz. ...",
	"I'm over here! Here! Yez. Oh no, you can barely ztand. Here, take ziz for your bravery and rezt. You can alwayz come back here any ozer day! Wait, wait carefully zere... alright, zere iz ze exzit, yez. Yez, very good... goodbye heh!",
}

local rewards = { 3038, 3039, 3041, 10384 }
local function checkSupplies(player)
	local kv = player:kv()
	if not kv:get("revolution-fed") or not kv:get("revolution-crate") then
		return "Feed the prisoners and collect the weapons crate first."
	end
	local crate = player:getItemById(10247, true)
	local fish = player:getItemById(10218, true)
	if not crate or not fish then
		return "I need the weapons crate and the remaining corned fish."
	end
	return nil, crate, fish
end

local function report(player)
	local problem, crate, fish = checkSupplies(player)
	if problem then
		return problem
	end
	local kv = player:kv()
	if not crate:remove(1) then
		return "I could not take the crate."
	end
	if not fish:remove(1) then
		player:addItem(10247, 1)
		return "I could not take the fish."
	end
	local reward = rewards[math.random(#rewards)]
	if not player:addItem(reward, 1, false) then
		player:addItem(10247, 1)
		player:addItem(10218, 1)
		return "Make room for your reward first."
	end
	kv:set("revolution-ready", os.time() + 20 * 60 * 60)
	kv:remove("revolution-active")
	kv:remove("revolution-crate")
	kv:remove("revolution-fish")
	kv:remove("revolution-fed")
	kv:remove("revolution-greeted")

	return "How kind of you. We'll zzurely need zzizz in zze battlezz zzat are ahead of uzz now. Take zzizz " .. ItemType(reward):getName() .. ", I hope it will zzuffizze to recompenzze your effortzz."
end

local function collectReward(player)
	local kv = player:kv()
	if (kv:get("zao-tasted") or 0) ~= 127 then
		return "Taste all seven different samples near me first."
	end
	local roll = kv:get("zao-reward") or math.random(4)
	kv:set("zao-reward", roll)
	if roll <= 2 then
		local itemId, count = 268, 100
		if player:isPaladin() then
			itemId, count = 7368, 50
		elseif not player:isKnight() then
			itemId, count = 3155, 45
		end
		if roll == 2 then
			itemId, count = 238, 40
			if player:isKnight() then
				itemId, count = 239, 25
			elseif player:isPaladin() then
				itemId, count = 7642, 25
			end
		end
		local accessory = player:addItem(roll == 1 and 814 or 3097, 1, false)
		if not accessory then
			return "Please make room for your reward."
		end
		if not player:addItem(itemId, count, false) then
			accessory:remove()
			return "Please make room for your reward."
		end
	end
	kv:set("zao-collect-ready", os.time() + 20 * 60 * 60)
	kv:remove("zao-collect")
	kv:remove("zao-tasted")
	kv:remove("zao-reward")
	player:addExperience(({ 12000, 12000, 20000, 25000 })[roll], true)
	if not player:hasAchievement(175) then
		player:addAchievement(175)
	end
	return collectThanks
end

local function collect(player, accept)
	local kv = player:kv()
	if (kv:get("zao-collect-ready") or 0) > os.time() then
		return "Come back later for more samples."
	end
	if kv:get("zao-collect") then
		return collectReward(player)
	end
	if accept then
		kv:set("zao-collect", true)
		return "Good, good. Very good. You juzt tazte it and we will take everyzing zat didn't change your complexion. Mh, I can already zmell ze deliciouz new mealz we will create from all ziz... provided you don't get killed in ze prozezz. Or worze. Good luck!"
	end
	return collectRequest, 53
end

local function strike(player, accept)
	local kv = player:kv()
	if (kv:get("zao-strike-ready") or 0) > os.time() then
		return "The army needs more time to regroup."
	end
	if kv:get("zao-strike-done") then
		kv:set("zao-strike-ready", os.time() + 164 * 60 * 60)
		kv:remove("zao-strike-done")
		player:addExperience(10000, true)
		return "The strike was a success. Here is your reward."
	end
	if kv:get("zao-strike") then
		return "Stand with three other fighters on the switches and stay until the Phantom Army battle ends."
	end
	if accept then
		kv:set("zao-strike", true)
		return "Return to the Phantom Army with a team of four. Report back after the battle."
	end
	return "Will you join the next strike against the emperor?", 54
end

function RevolutionSupplies.useSuppliesGreeting(player)
	local kv = player:kv()
	return kv:get("revolution-active") and not kv:get("zao-collect")
end

function RevolutionSupplies.talk(handler, npc, creature, player, message, chartan)
	local id = player:getId()
	local topic = handler:getTopic(id)
	local confirm = topic and topic >= 51 and topic <= 54
	if confirm and not MsgContains(message, "yes") and not MsgContains(message, "no") then
		handler:setTopic(id, 0)
		confirm = false
		topic = 0
	end
	local collecting = MsgContains(message, "collect") or topic == 53
	local striking = MsgContains(message, "strike") or MsgContains(message, "zztrike") or topic == 54
	local menu = MsgContains(message, "tasks") or MsgContains(message, "task")
	local reporting = MsgContains(message, "mission") and player:kv():get("revolution-active")
	if not confirm and not reporting and not collecting and not striking and not menu and not MsgContains(message, "zzuppliezz") and not MsgContains(message, "zzupplies") and not MsgContains(message, "supplies") then
		return false
	end
	handler:setTopic(id, 0)
	if confirm and not MsgContains(message, "yes") then
		return MsgContains(message, "no")
	end
	local kv = player:kv()
	local emperor = player:getStorageValue(Storage.Quest.U8_6.WrathOfTheEmperor.Questline)
	if player:getStorageValue(Storage.Quest.U8_54.ChildrenOfTheRevolution.Questline) < 21 or not player:isPremium() then
		handler:say("Finish Children of the Revolution with a premium account first.", npc, creature)
	elseif chartan and player:getStorageValue(Storage.Quest.U8_6.WrathOfTheEmperor.Mission12) < 1 then
		handler:say("Finish Wrath of the Emperor before requesting tasks.", npc, creature)
	elseif chartan ~= (emperor >= 31) then
		handler:say(chartan and "Ask Zalamon for supplies." or "Ask Chartan for supplies.", npc, creature)
	elseif collecting or striking then
		if collecting and not chartan then
			handler:say("Chartan handles plant samples.", npc, creature)
		else
			local task = collecting and collect or strike
			local answer, nextTopic = task(player, confirm)
			handler:say(answer, npc, creature)
			handler:setTopic(id, nextTopic or 0)
		end
	elseif menu then
		local useSupplies = not chartan or RevolutionSupplies.useSuppliesGreeting(player)
		handler:say(useSupplies and suppliesMenu or chartanMenu, npc, creature)
	elseif (kv:get("revolution-ready") or 0) > os.time() then
		handler:say("We have enough supplies for now.", npc, creature)
	elseif not kv:get("revolution-active") then
		kv:set("revolution-active", true)
		handler:say(suppliesRequest, npc, creature)
	elseif topic == 51 then
		local problem = checkSupplies(player)
		handler:say(problem or suppliesConfirmation, npc, creature)
		if not problem then
			handler:setTopic(id, 52)
		end
	elseif topic == 52 then
		handler:say(report(player), npc, creature)
	else
		handler:say("Already finished? Did you get zze zzuppliezz I requezzted from you?", npc, creature)
		handler:setTopic(id, 51)
	end
	return true
end
