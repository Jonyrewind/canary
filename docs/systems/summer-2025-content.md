# Summer 2025 content on the 15.25 server

This integration uses the global datapack and the bundled world. The July 21 update introduced Between the Lines, Bloody Tusks, the Illuminator outfit, tradeable imbuements, weapon proficiency, and client interface changes. [Official announcement](https://www.tibia.com/news/?id=8436&subtopic=newsarchive) and [15.10.46b862 content inventory](https://tibia.gg/en/wiki/update-15-10-46b862)

The checkout already contained the fourteen summer hunting creatures, their world spawns and corpse chains, the Norcferatu equipment, the proficiency system, and the imbuement scroll catalog and handlers. Weapon Mastery achievement triggers and the original client HUD features are outside this datapack integration. The quest storages 49153 and 49154 and journal mission IDs 11204 and 11205 are local assignments. The map interaction scripts use the existing OTBM objects, with thirteen NPC placements added to the global spawn XML. No OTBM edits are required.

## Between the Lines

| Stage | Server implementation |
| --- | --- |
| Carlin | A premium level 200 character with a familiar starts with Phillip and enters Inkwing's cellar at 32523, 31761, 9. A successful entry starts the two-hour cooldown. Phillip refers the player to Wyrdin after the kill. |
| Edron and Crumbling Caverns | The dead tree, stump and mushrooms in the Crumbling Caverns each hold their corresponding page. The bundled map marks all three interaction objects. The player returns the pages to the two Ivory Towers books and the castle library book. The castle interaction takes the familiar and temporarily prevents its usual summon spell. |
| Vocation preparation | Knights ink a sword, paladins speak to Quentin, and sorcerers collect the quill near Pydar's flame. Wyrdin supplies the druid pigments. Monks complete their trial through Death's dialogue in Book World. The cauldron and Blue Valley preparation scenes are incomplete. |
| Book World | Quill gives a dip pen. Mapped ink stains, fire flowers, archery seals, painted herbs and the wounded deer, a paper boat, the sorcerer seal trial, Death, and the knight's Lion Hydra objective lead to Sir Leonard. The rescue uses the one furnished familiar room in this map for all vocations. Quill gives the matching figurine and Wyrdin awards the outfit, painting, and Power of Words. |
| Optional paintings | The mapped paintings in Liberty Bay, Venore and Yalahar admit players after the main quest. They start scripted versions of Tropical Desolator, Blight Mariner and Wrathful Archivist on a 20-hour cooldown. Recovered accessories can be claimed from Wyrdin and used individually for the corresponding outfit addons. The achievement requires both addons. The fights use direct combat with local attack values and guaranteed quest accessory recovery on victory. The detailed painting puzzles and retail loot distributions are incomplete. |

The journal records the main objectives and the NPCs provide original dialogue. [Between the Lines guide](https://tibia.gg/en/wiki/between-the-lines) and [Illuminator addon requirements](https://tibia.gg/en/wiki/illuminator-outfits-quest)

The Sir Leopold invasion is registered once in the third chapter and starts at 06:00 server time on the 23rd, matching the checkout's default server-save time. It spawns three groups at ten-minute intervals before Sir Leopold arrives with the last group. Successful starts are recorded through the existing persistent raid calendar. [Sir Leopold schedule and stages](https://www.tibiawiki.com.br/wiki/Sir_Leopold)

## Bloody Tusks

A premium level 250 character with Vengoth access from Blood Brothers can start with the ominous bat. The original underground Edron NPC tile was missing from this map, so the bat gives the introduction directly. Anaztassja and the ancestor provide the Vengoth objectives. Fifty turns on the marked stones unlock the blood totem encounter.

The totem starts a Blind Monstrosity fight. Anaztassja then accepts seventeen talismans to open a five-minute window through the guardian portal. The original blood-hit counter and the tile-by-tile Behemoth lure are represented by the fight and turn-in. The sealed door and lower ritual chamber lead to a three-stage defense. The defense uses minion and abomination waves, followed by the Norcferatu Monstrosity. Ritual spell upgrades and enemy pathing toward Anaztassja remain incomplete.

The party traverses the belly to destroy the Vampiric Heart and confronts Vladrukh in the lower chamber. Vladrukh's essence phase blocks damage to him, heals him, and ends when the four essences are destroyed. The blood pool hazards, stomach damage reflection, and temporary disappearance during the essence phase are incomplete. The last report gives the first-clear catalyst, Gloom Maw, Bat Person, and access to the NPC shortcut routes. Using the fortress machine at (32921, 31413, 1) teleports the player to (32914, 31439, 6). [Bloody Tusks guide](https://tibia.gg/en/wiki/bloody-tusks) and [Vladrukh data and loot](https://www.tibiawiki.com.br/wiki/Vladrukh)

## Spawn placement

The bundled map has 100 recurring hunters in Crumbling Caverns and 374 in Book World. The Norcferatu Fortress has 21 additional placements across floors 1 through 6, and the Norcferatu Dungeons have 48 additional placements across floors 8 through 11. The new placements use the same 60-second respawn interval as nearby spawns. The map audit checked walkability, protection-zone flags, and overlapping placements. [Summer hunting areas](https://tibiamaps.io/blog/summer-update-2025)

- Carlin has four recurring Ink Splashes on their earlier map-export tiles. The Inkwing encounter owns five Vicious Ink Splashes on the archived arena tiles and removes them when the arena resets. [Ink Splash](https://tibia.gg/en/wiki/ink-splash) and [Vicious Ink Splash](https://tibia.gg/en/wiki/vicious-ink-splash)
- Sir Leonard can summon up to five Crusader Guardians. The summon interval and roll are local estimates. [Sir Leonard](https://tibia.gg/en/wiki/sir-leonard)
- The belly encounter owns all thirteen Digestive Ooze placements from the earlier export. The wizard-tower door opens for characters sent to the Crumbling Caverns by Wyrdin. [Bloody Tusks](https://tibia.gg/en/wiki/bloody-tusks) and [Crumbling Caverns](https://intibia.com/database/locations/crumbling-caverns)

## Assets and validation

- Client data confirms Bosstiary IDs 2642, 2679 through 2683, and 2694. Inkwing and Vladrukh use appearance-verified corpse chains starting at 51374 and 51572. The two knights use the existing Crusader corpse. NPC looks, unnamed corpse art assignments, damage values, and drop rates are estimates unless explicitly supported by the client or public data.
- The Illuminator male registration uses look type 1860 and the female uses 1861. Both Bat Knight looks and the Battle Werewolf mount appearance are present in the client. Battle Werewolf uses local server mount ID 241. The individual Store offers use those registrations. The Shadow Vengeance bundle and live Store icons remain unverified. [Bat Knight](https://tibia.gg/en/wiki/bat-knight) and [Battle Werewolf](https://tibia.gg/en/wiki/battle-werewolf)
- The automated checks cover journal registration, missing interaction objects, failed spawn and retry, companion progression, timed portal access, the defense waves, timeouts, originless damage in Vladrukh's essence phase, repeat reward attempts, reconnect recovery, the monthly raid's busy-slot retry, and Store cosmetic delivery. The static audit checks map objects and walkable destinations, NPC placements, loot pickup flags, and XML identities against the bundled map and appearances.
- The quest routes have been exercised through Lua callbacks with mocked engine services. A connected client and database-backed server are still needed to verify the full playthrough, map floor-change ordering, party admission and loot delivery.

## Files

Under `data-otservbr-global/`:

- `lib/core/storages.lua`, `lib/core/quests/catalog/init.lua`, `lib/core/quests/catalog/056_between_the_lines.lua`, `lib/core/quests/catalog/057_bloody_tusks.lua`, `lib/quests/quest.lua`, and `lib/quests/summer_2025.lua` hold quest IDs, journal entries and common quest operations.
- `npc/phillip.lua`, `npc/quentin.lua`, `npc/wyrdin.lua`, `npc/summer_2025.lua`, and `world/otservbr-npc.xml` provide NPC dialogue and placement.
- `monster/quests/summer_2025_encounters.lua`, `scripts/quests/summer_2025/book.lua`, `scripts/quests/summer_2025/tusks.lua`, and `scripts/quests/summer_2025/encounters.lua` implement the gameplay.
- `scripts/raids/bosses/sir_leopold.lua` and `scripts/globalevents/others/raids_schedule.lua` wire the invasion.

The shared changes are in `data/items/items.xml`, `data/XML/mounts.xml`, `data/XML/outfits.xml`, `data/events/scripts/player.lua`, `data/libs/functions/player.lua`, and the two cosmetic catalogs `data/modules/scripts/gamestore/catalog/cosmetics_mounts.lua` and `data/modules/scripts/gamestore/catalog/cosmetics_outfits.lua`. The two validation files are `tests/lua/test_summer_2025.lua` and `tests/lua/test_gamestore_cosmetic_deliveries.lua`. This report is `docs/systems/summer-2025-content.md`.
