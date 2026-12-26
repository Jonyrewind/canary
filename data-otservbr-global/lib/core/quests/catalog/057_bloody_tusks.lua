local journal = Storage.Quest.U15_10.BloodyTusksJournal
local entries = {
	{ 11205, "Into the grave", "Find the strange grave the bat was talking about. It can't be that far." },
	{ 11210, "Through the mist", "You were sent to investigate a looming threat of some kind of orcish vampire and his offspring. Locate the Norcferatu fortress in Vengoth and find a way to enter it." },
	{ 11211, "The wrath of the ancestors", "You first have to gain the assistance of the angered spirits of the orcish ancestors. Find the ancient burial cave and find a way to contact and appease them." },
	{ 11212, "Dance of death", "Appease the norcferatu ancestors by participating in the ancient orcish ritual dance. Dance the dance of the red full moon and gain their approval." },
	{ 11213, "The next step", "With the ancestor spirits on your side, it's time to learn what to do next to gain entrance to Vladrukhs underground lair. Report back to Anaztassja." },
	{ 11214, "Bloodbath", "To fool the magic wards of the fortress, you must first befoul yourself. Gain entrance to the bloodbath and let the Norcferatu's tainted blood seep into your flesh." },
	{ 11215, "Well prepared", "You have finished the necessary preparations. Talk to Anaztassja about entering the lower levels." },
	{ 11216, "Breaking in", "Gain access to Vladrukh's underground dungeon. Use orcish talismans to lure a possessed Behemoth to the gate." },
	{ 11217, "Into the vampire's lair", "Seek out Anaztassja, hidden deep within the dungeon levels of Blood Tusk Keep. She will know what must be done next." },
	{ 11218, "The blood ritual", "Protect Anaztassja while she tries to break the final seals in a magic ritual." },
	{ 11219, "Facing the true threat", "Now you are prepared to face the instigators of this new vampiric threat. Seek their hideouts in the depths of the dungeon." },
	{ 11220, "The belly of the beast", "Get devoured by the shaman, fight your way to his heart and destroy the monstrosity for good." },
	{ 11221, "Hard to digest", "The shaman, or whatever he had become, is dead now. Talk to Anaztassja to finally face the true threat and challenge the orc vampire Vladrukh." },
	{ 11222, "The father of vampires", "With all wards broken and the dead shaman's magic waning, it's time for the last push. Destroy the dastardly orc-vampire Vladrukh!" },
	{ 11223, "Vampire slayer", "Ding, Dong, the vampire is dead. Talk to Anaztassja to receive your reward." },
	{ 11224, "Another sucker defeated.", "Ding, Dong, the vampire is dead. Talk to Anaztassja to receive your reward." },
}

-- Only the next mission closes the previous one. The final greeting stops at 16.
local missions = {}
for index, entry in ipairs(entries) do
	missions[index] = {
		missionId = entry[1],
		name = entry[2],
		description = entry[3],
		storageId = journal,
		startValue = index,
		endValue = index + 1,
		ignoreendvalue = true,
	}
end

return {
	name = "Bloody Tusks",
	startStorageId = journal,
	startStorageValue = 1,
	missions = missions,
}
