local storage = Storage.Quest.U11_80.MeasuringTibia
return {
	name = "Measuring Tibia",
	startStorageId = storage.Areas,
	startStorageValue = 0,
	endStorageId = storage.Areas,
	endStorageValue = 20,
	missions = {
		{
			name = "A Speck of Land",
			missionId = 11225,
			storageId = storage.Points,
			startValue = 0,
			endValue = 5,
			description = function(player)
				return string.format("Every single spot of Tibia holds hidden places to discover.\n\nYou have discovered %d/5 points of interest in the current subarea.", player:getStorageValue(storage.Points))
			end,
		},
		{
			name = "The Wide World",
			missionId = 11226,
			storageId = storage.Areas,
			startValue = 0,
			endValue = 20,
			description = function(player)
				return string.format("The world of Tibia is vast and wild but step by step you are discovering every corner.\n\nYou have discovered %d/20 areas", player:getStorageValue(storage.Areas))
			end,
		},
	},
}
