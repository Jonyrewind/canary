-- Minlevel and multiplier are MANDATORY
-- Maxlevel is OPTIONAL, but is considered infinite by default
-- Create a stage with minlevel 1 and no maxlevel to disable stages
experienceStages = {
	{
		minlevel = 1,
		maxlevel = 8,
		multiplier = 120,
	},
	{
		minlevel = 9,
		maxlevel = 50,
		multiplier = 80,
	},
	{
		minlevel = 51,
		maxlevel = 80,
		multiplier = 50,
	},
	{
		minlevel = 81,
		maxlevel = 100,
		multiplier = 30,
	},
	{
		minlevel = 101,
		maxlevel = 130,
		multiplier = 25,
	},
	{
		minlevel = 131,
		maxlevel = 250,
		multiplier = 20,
	},
	{
		minlevel = 251,
		maxlevel = 400,
		multiplier = 15,
	},
	{
		minlevel = 401,
		maxlevel = 700,
		multiplier = 10,
	},
	{
		minlevel = 701,
		multiplier = 3,
	},
}

skillsStages = {
	{
		minlevel = 10,
		maxlevel = 60,
		multiplier = 50,
	},
	{
		minlevel = 61,
		maxlevel = 80,
		multiplier = 30,
	},
	{
		minlevel = 81,
		maxlevel = 110,
		multiplier = 15,
	},
	{
		minlevel = 111,
		maxlevel = 125,
		multiplier = 10,
	},
	{
		minlevel = 126,
		multiplier = 3,
	},
}

magicLevelStages = {
	{
		minlevel = 0,
		maxlevel = 60,
		multiplier = 40,
	},
	{
		minlevel = 61,
		maxlevel = 80,
		multiplier = 20,
	},
	{
		minlevel = 81,
		maxlevel = 100,
		multiplier = 15,
	},
	{
		minlevel = 101,
		maxlevel = 110,
		multiplier = 8,
	},
	{
		minlevel = 111,
		maxlevel = 125,
		multiplier = 5,
	},
	{
		minlevel = 126,
		multiplier = 2,
	},
}
