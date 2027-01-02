local mission = "targuna.an-ancient-enemy"
return {
	name = "Targuna",
	startStorageId = mission,
	startStorageValue = 1,
	startOnAnyMission = true,
	missions = {
		{
			name = "An ancient enemy",
			missionId = 11227,
			storageId = mission,
			startValue = 1,
			endValue = 4,
			description = function(player)
				local progress = player:getQuestProgress(mission)
				if progress >= 4 then
					return "You've told Camilla about the Hidden Lizard Temple under Targuna and the research Lizzie was involved in to uncover the danger hidden beneath.\n\nCamilla, Lizzie and all citizens of Targuna are grateful for your efforts, ensuring the town stays safe for years to come."
				elseif progress == 3 then
					return "You finally put an end to the reign of the Lizard Commander. Based on Lizzie's research, this lizard group will soon dissolve and won't be a threat again.\n\nTalk to the mayor, Camilla. about your work. You can find her in the upper levels of the depot."
				end
				local kills = progress == 2 and 1 or 0
				return "After talking to Lizzie you received all necessary information about the lizard group on Targuna. Your mission is now to eliminate the Lizard Commander and put an end to his reign.\n\nYou've eliminated " .. kills .. "/1 Lizard Commander.\n\nInform Lizzie after eliminating your target."
			end,
		},
		{
			name = "A long lost treasure",
			missionId = 11228,
			storageId = "targuna.treasure",
			startValue = 1,
			endValue = 5,
			description = function(player)
				local stage = player:getQuestProgress("targuna.treasure")
				if stage == 1 then
					return "Sterling told you that his turtle Matilda can take you from Targuna to the pirate island Aragonia, whenever you're ready.\nTravel to Aragonia and take care of the pirates and save Morla in the process."
				elseif stage == 2 then
					local pirates = player:kv():get("targuna.pirates") or 0
					local eggs = player:kv():get("targuna.eggs") or 0
					return string.format(
						"You've arrived in Aragonia. Help Sterling and his friend Morla by saving the tortoise eggs scattered around the island and taking care of the local pirate problem.\n\nYou already killed %d/20 pirates and saved %d/10 tortoise eggs.\n\nReport back to Morla once your objective is completed. You can find her in a small cave on the south side of Aragonia.",
						pirates,
						eggs
					)
				elseif stage == 3 then
					return "After talking to Morla and assuring her that she and her eggs will stay safe from now on, she handed you an old map she stole from one of the sleeping pirates.\n\nTravel back to Targuna and show Sterling the mysterious treasure map and let him decipher it."
				elseif stage == 4 then
					return "Sterling deciphered the map and told you about the spot on Targuna.\nThe long lost treasure can be found for those who have their eyes open and their hearts pure.\nLook for a hidden place on the island where water and rocks meet."
				end
				return "You found the marked spot on Targuna and dug into the sand. Beneath it, a hidden entrance to a previously unknown cave was revealed. At the end of the cave you find the long forgotten treasure chest ready to be opened. Take what is hidden inside as your reward for your hard work and service to Sterling, Morla and targuna as a whole."
			end,
		},
		{
			name = "Burning Heat",
			missionId = 11229,
			storageId = "targuna.burning-heat",
			startValue = 1,
			endValue = 5,
			states = {
				[1] = "Emiliana asked you to help her fight the danger lingering within the portal. Use the teleporter in her upstairs room to travel into the Crimson Court and speak to Emiliana again to discuss your further plans.",
				[2] = "You've reached the Crimson Court and talked to Emiliana about your next actions. She tasked you to make your way deeper into the crater. Find out where the uprising demonic force called Herald of Fire resides and destroy his growling kingdom in order to save Targuna and its residents.",
				[3] = "At last his kingdom comes to an end as you feel the power bursting from the remains of the Herald of Fire. Take what's now rightfully yours and travel back to Emiliana on Targuna to discuss further actions.",
				[4] = "As a sign of gratitude for your service, Emiliana gifted you a bunch of turnips, hinting at the wild ram living behind the bakery on Targuna. Emiliana seems to know how much these creatures enjoy the taste of fresh roots.",
				[5] = "You used the bunch of turnips on the ram in Targuna. It enjoyed your gift so much that it will now follow you as a partner in crime after helping Emiliana and the citizens of the island by taking care of the Herald of Fire. Where will you and your new wandering partner head next?",
			},
		},
	},
}
