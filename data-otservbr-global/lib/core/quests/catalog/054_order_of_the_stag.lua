local storage = Storage.Quest.U15_20.OrderOfTheStag
return {
	name = "The Order of the Stag",
	startStorageId = storage,
	startStorageValue = 1,
	missions = {
		{
			name = "The Order of the Stag",
			missionId = 11201,
			storageId = storage,
			startValue = 1,
			endValue = 13,
			ignoreendvalue = true,
			states = {
				[1] = "Place frozen starlight on the northern stand in the Bounac cathedral. Pick the carved stone, use it and search the frozen vault.",
				[2] = "Return the certificate to Kesar during the day.",
				[3] = "Use the rope on the fishing boat south of Bounac. Show the certificate to Demeron.",
				[4] = "Explore the mines. Climb the ramp to the camp and speak to Harlan.",
				[5] = "Climb the stairs by the landing. Find Guard Captain Hartford at the bastion.",
				[6] = "Skin fresh night harpies with an obsidian knife. Report to Hartford after skinning 20 beaks.",
				[7] = "Take a weapon to the tapestry. Speak to Eldoran upstairs.",
				[8] = "Burn all three piles of bodies by the fires below the court.",
				[9] = "Report the cleared piles to Eldoran.",
				[10] = "Find Captain Banner through the pens. Activate the wall panel and defeat the Court Warlock.",
				[11] = "Report your victory to Eldoran.",
				[12] = "Return to Kesar for your place at court.",
				[13] = "The Stags are free. You serve as royal advisor.",
			},
		},
	},
}
