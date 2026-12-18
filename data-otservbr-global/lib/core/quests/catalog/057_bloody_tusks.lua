local storage = Storage.Quest.U15_10.BloodyTusks
return {
	name = "Bloody Tusks",
	startStorageId = storage,
	startStorageValue = 1,
	missions = {
		{
			name = "Bloody Tusks",
			missionId = 11205,
			storageId = storage,
			startValue = 1,
			endValue = 11,
			ignoreendvalue = true,
			states = {
				[1] = "Find Anaztassja Moroia at the Norcferatu Fortress and speak to the orchish ancestor.",
				[2] = "Turn while standing on the ritual markings to perform the ancestor's dance.",
				[3] = "Break the blood totem's hold and defeat the Blind Monstrosity.",
				[4] = "Bring 17 norcferatu talismans to Anaztassja to divert the blood guardian.",
				[5] = "Follow the portal down from the fortress and open the sealed door.",
				[6] = "Meet Anaztassja in the lower ritual chamber.",
				[7] = "Use the lever in the blood at the ritual chamber and withstand the norcferatu assault.",
				[8] = "Meet Anaztassja in the depths and destroy the Vampiric Flesh.",
				[9] = "Confront Vladrukh. Destroy his essences whenever he withdraws.",
				[10] = "Report back to Anaztassja.",
				[11] = "Vladrukh has fallen. The fortress and dungeon shortcuts are open to you.",
			},
		},
	},
}
