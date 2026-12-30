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
				return string.format("You have discovered %d of 5 points of interest in your active subarea.", player:getStorageValue(storage.Points))
			end,
		},
		{
			name = "The Wide World",
			missionId = 11226,
			storageId = storage.Areas,
			startValue = 0,
			endValue = 20,
			description = function(player)
				return string.format("You have fully discovered %d of 20 areas. Visit Charos in the Adventurers' Guild at 10, 15 and 20 areas to claim your Discoverer rewards.", player:getStorageValue(storage.Areas))
			end,
		},
	},
}
