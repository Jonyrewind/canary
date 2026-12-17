# Winter 2025 content on the 15.25 server

## Discovery before integration

The scope is the [24 November announcement](https://www.tibia.com/news/?id=8570&subtopic=newsarchive) and [15.20.7a5cc9 inventory](https://tibia.fandom.com/wiki/Updates/15.20.7a5cc9), cross-checked against the [Brazilian update tables](https://www.tibiawiki.com.br/wiki/Update_de_Inverno_2025).

| Group | Found in this checkout | Gap or integration dependency |
| --- | --- | --- |
| Client | Protocol 1525, appearances SHA-256 aa44a154f30c7ed59acc25f246286396e4043851ef0b54ef3cf3951e46d1ce50, Crypt proficiency IDs 457 through 463 | Keep the supported protocol. Opacity, cursor targeting and cycling hotkeys are client controls. Verify combat perks independently from tree availability. |
| Task Board | Bounties, weeklies, rerolls, soulseals, talisman 51978, shop with a custom Soulseal offer and a final Wheel offer | Add the Feral Trapper family, three predators and achievement progression without changing earlier reward indices. |
| Equipment and objects | Client appearance records, no matching winter equipment XML | Crypt weapons, Stag set and refinement, soul cores, products, runes, quest tools, keys, letters, consumables, holiday and house objects, decay and merchant integration. |
| Isle of Ada | User map, existing deer and Lion party, Bounac vault and Ancient Lion Warlock, Drume encounter, both Advisor outfits and King's Council | No usable Lion completion storage or Kesar. Missing Stag storyline, access, guards, night raids, hunts, three knights, overseer, Court, mount, optional errands, lore and rewards. Protect the pre-existing Rootthing spawns under the island. |
| Dragon cemetery | Draconia, four paired travel portals and five lines of five stone staging tiles, two crypt gateways, several zero-destination portals | Missing NPCs, crypt populations, progression, group encounters, relics, final fight, cooldown resets and rune exchange. The separate access and encounter objectives need server checks. |
| Persistence | Existing world XML edits and world.zip, quest catalog, KV and boss cooldown APIs | Preserve local changes. Use position registrations for fixed interactions and existing tools for shared actions. Avoid editing OTBM. |

The supplied client map index was used for NPC positions. Its static data supplied 14 bestiary entries, boss identities and achievement IDs. Generic map decorations and unnamed corpses require visual checks. Server mount IDs, quest storage keys and mission IDs are local. Appearance IDs are shared between the XML and client except for the explicit mount ID mapping.

## Integration report

This is a partial server implementation for the global datapack. The two main quest paths have registered callbacks and automated simulations. A server with a real database and a connected client is still needed to verify playability. The public guides do not establish all server formulas or drop rates.

### Equipment, currency and rewards

* Added 179 item records to `data/items/items.xml`, including 80 corpse stages, 14 soul cores for the new bestiary creatures, all five Crypt runes, quest and travel items, parts, letters, consumables, reset drops, a holiday collectible, carpet forms and house decorations. The XML uses shared numeric item IDs. Each corpse starts on a corpse-flagged appearance and decays through the registered stages. The existing Soulpit lookup resolves cores by monster name.
* The seven level 450 Crypt weapons use client classifications and the existing proficiency data. Spine is for paladins (52332), Splitter and Breaker for knights (52333, 52334), Strike for monks (52335), Bile for sorcerers (52336), Jaw for druids (52337) and Slicer for knights (52338). The two casters use a Lua wand registration because the XML wand element names omit physical damage. The 21 mana, 85 to 135 hit range and projectile presentation need gameplay confirmation.
* The level 350 Stag set includes helmet, robe, plate, legs, shinguards, boots, footwraps, spellbook, scrolls and shield (52348 through 52357), plus refined shield 52649. The client lists classification 4 for the seven weapons and the first seven Stag pieces. The four off-hand items have no upgrade classification. The item parser uses integers for spell bonuses, so 6.5% is represented as 7%. The [Stag Shield](https://tibia.fandom.com/wiki/Stag_Shield) and [Refined Stag Shield](https://tibia.fandom.com/wiki/Refined_Stag_Shield) use the launch defense values 40 and 41. Later revisions differ. The exact imbuement categories, combat rounding and every proficiency perk still need live verification.
* One change in `Spell::getCombatDataAugment` applies equipped critical-hit chance in the same basis points used by combat. The XML parser and combat rolls already supported the field. This also activates the previously ignored chance on existing items for Ethereal Spear, Ultimate Energy Strike, Ultimate Terra Strike and Greater Tiger Clash. The local rule in `AGENTS.md` covers the two independent critical fields.
* Added the male 1907 and female 1906 [Feral Trapper](https://tibia.gg/en/wiki/feral-trapper-outfit) outfit and two addons at 100,000, 35,000 and 35,000 Hunting Task Points. Sources differ on premium status. I followed the [outfit listing](https://tibiawiki.com.br/wiki/Feral_Trapper_Outfits) for wear and purchase restrictions, and the [quest guide](https://tibia.fandom.com/wiki/Feral_Trappers_Quest) for prices. Added the [Tidal Seawater](https://www.tibiawiki.com.br/wiki/Tidal_Seawater_Predator), [Ashen Coast](https://www.tibiawiki.com.br/wiki/Ashen_Coast_Predator) and [Crimson Bay](https://tibia.fandom.com/wiki/Crimson_Bay_Predator) predators at 145,000 each. Their local mount IDs 238, 239 and 240 map to appearances 1908, 1909 and 1910. These three offers are available to free accounts. The shop still includes the existing Soulseal and Wheel offers. Both their indices shift by six, so reopen the board after deployment.
* Added Battlefrazzle (local 237, appearance 1882) via the existing premium taming handler. [Marinated sturgeon](https://www.tibiawiki.com.br/wiki/Marinated_Sturgeon) drops from skirmishers on yellow kitchen flooring. The exact tile bounds, roll of 270 per 100,000 before rate adjustment, 30% taming chance and failure outcomes are estimates.
* Registered [achievements](https://tibia.fandom.com/wiki/Achievements) 572 through 581. Errand Runner, Workhorse and Taskaholic use 100, 500 and 1,000 weekly completions. Pest Control counts 10,000 claimed bounties. The others cover Mimic, Bastard, Razor's Edge, Lost Letters, Stagmeister and Feral Trapper. The full outfit requires both addons. No historical credit migration is included. Taskaholic's threshold and zero points, Mimic's 20 reactions and the letters' nine-part read requirement need confirmation.
* Added 25 Yasir purchase prices, John of Bounac's 10,000 gold folded carpet and Ruprecht's Ancient Bonelord Santa for 250 Christmas tokens (6526). Client NPC sale records provided the prices and currency. Carpet VIII uses the existing house carpet action. The brass-shod chest checks house ownership before unpacking.
* The [Newhaven update](https://tibia.fandom.com/wiki/Updates/15.12.c7d92c) predates the requested release. Excluded its brooch, book, four soul cores, guardian ring, lit candlestick and refined bow. Nearby IDs alone do not identify a release.

### Isle of Ada

The [Order of the Stag guide](https://tibia.fandom.com/wiki/The_Order_of_the_Stag_Quest) and [Portuguese walkthrough](https://www.tibiawiki.com.br/wiki/The_Order_of_the_Stag_Quest) informed this route. The server uses quest storage 49151, mission 11201 and player KV scope `winter-2025`. Progress increases from 1 to 13.

1. Visit Kesar the Younger during daylight as a premium player of at least level 250. This checkout lacks an authoritative completion writer for the Order of the Lion. One or more Drume Bosstiary kills serve as a proxy. The priest's stand takes frozen starlight 3249. A pick opens a personal 60-second vault interaction. Search for the certificate and return to Kesar.
2. Use the fishing boat at Bounac, show Demeron the certificate, climb from the mines and report to Harlan. His food errand uses 20 venison and awards 10,000 XP once. The herald and ship-repair errands record separate progress. Demeron exchanges 30 iron, 20 bronze and 10 silver parts for the compass.
3. Talk to Hartford and skin twenty fresh Night Harpies yourself with an obsidian knife. The script counts successful skinning while on this mission. Reporting leaves the beaks in inventory. The skinning roll follows Canary's 25% convention. A purchased stack gives no quest credit.
4. Equip a melee weapon at the tapestry. Eldoran requires three distinct corpse piles. Speak to Captain Banner and use the panel to access the Court Warlock. Report victory to Eldoran and then Kesar for the broken sword, chest, Bastard, Royal Bounacean Advisor addon 2 (1436 and 1437), and King's Council.
5. The [Ada key and chest listings](https://www.tibiawiki.com.br/wiki/Isle_of_Ada) and [chest walkthrough](https://www.tibiawiki.com.br/wiki/Ba%C3%BAs_de_Recompensa_Isle_of_Ada) informed 13 mapped interactions. Keys use silver key 2969 with local action IDs 7770, 7772 and 7909. No new map unique IDs were assigned. The mine door is open in this map, so its chest checks the unlock too. The door orientation, key material, permanent character unlock, daily search limits, equal reward weights and 10% mimic roll are estimates. Chest locations from guides without a verified object were left alone.
6. For [shield refinement](https://www.tibiawiki.com.br/wiki/Como_Forjar_um_Stag_Shield), unlock the forge using 7772. Use the shield or plans on the anvil at (33870, 32103, 5) while carrying both. Other interactions cover a repair kit, grinding beaks, enhanced lager, battle tactics, nine letters and three lore records. The 50% repair roll and 10% damage reduction for four hours are approximations. The NPC lines, letters and lore summaries are original. The accessory compass, silver circlet, oak wood and some decorations have item metadata only. Unconfirmed uses, additional recipes and undiscovered document texts remain open.

### Dragon cemetery and arenas

The [Roost of the Graveborn guide](https://tibia.fandom.com/wiki/The_Roost_of_the_Graveborn_Quest) and [Portuguese walkthrough](https://www.tibiawiki.com.br/wiki/The_Roost_of_the_Graveborn_Quest) informed quest storage 49152, missions 11202 and 11203, and the same scoped player KV. The journal tracks eleven stages and shows entry balances after completion.

* A premium level 450 character can start with S'Zallar M'Andar. Use the jade head on Draconia, visit the Dragon Ancestor Spirit and report back. Complete the four hoards in order. Each requires a victory, use of the mapped relic and a report with the jade head. First-clear hearts and fossils are delivered at the relic, with separate delivery flags to handle a full backpack. A pending relic can be reached again through the lever.
* The cemetery, Forgotten, Forsaken and Unhallowed routes have position checks and separate entry counters. The [English charge entry](https://tibia.fandom.com/wiki/Favour_of_the_Ancients) and the Portuguese guide disagree about fossils. This implementation uses two visits per fossil, five per fetid heart and one of each from the post-quest talisman every 14 days. The two paid routes consume a visit after successful travel. The charge timing, head transformations and exact access stage need in-game verification.
* Defeat Bone Overlord and ask S'Zallar for a random rune. The ancestor exchanges one of each rune (52657 through 52661) for a random Crypt weapon. The exchange NPC, distribution and eligibility rules remain provisional.
* Six team levers check the five staging tiles, quest access, premium, level, PvP lock, cooldown and occupancy. The encounter clock tracks each participant by ID, GUID and session. The actor registry checks the run token, registered death event and creature identity. A failed initial spawn or entry aborts before cooldown, an abandoned run and a timeout clear without victory, and only the active objective can give credit. The inferred common limits are 15 minutes and 20 hours. The reset items are used on the player.

| Encounter | Lever (x, y, z) | Reset item | Implemented mechanics and remaining approximations |
| --- | --- | --- | --- |
| [Adventurer Group](https://www.tibiawiki.com.br/wiki/Adventurer_Group) | 32744, 31532, 15 | 52710 | Five simultaneous adventurers, low-health avatars, crystal death mana drain and hex, then Fatal Bug. The exact crystal trigger and avatar bonuses need confirmation. |
| [Eldritch Dragon Lord](https://www.tibiawiki.com.br/wiki/Eldritch_Dragon_Lord) | 32810, 31600, 15 | 52711 | Four lava sources, increasing range, healing, fire immunity, damage reduction and immunity at three full totems. Timers approximate the health-driven transitions. |
| [Ice Horror](https://www.tibiawiki.com.br/wiki/Ice_Horror) | 32845, 31532, 15 | 52727 | Delayed cannon marks, two blockades, roots, fear, drunk effects, crawler wave and vulnerability below half health. The ice holes and cannon presentation are simplified. |
| [The Gravedigger](https://tibia.fandom.com/wiki/The_Gravedigger) | 32790, 31534, 15 | 52712 | Line attacks, marks, dragon adds and Razor's Edge at 18 or 19 marks. Attack geometry, frequency and lethal strike at 20 need live tests. |
| [Bone Overlord](https://www.tibiawiki.com.br/wiki/Bone_Overlord) | 32866, 31573, 15 | 52714 | Four element-gated cages, linked spirits, healing and conditions, gaze, prison, barriers, eye, drains and curses. The stationary final objective represents the phylactery. Gaze selection, shared health behavior and some effects differ from the guide. |
| [Court Warlock](https://www.tibiawiki.com.br/wiki/Court_Warlock) | 33842, 32141, 3 | 52746 | Elemental knights, reinforcements, hazardous floor checks, displacement and Falcons before the boss. The opening player is approximated by the lever leader. Wave progression, transformations, changing terrain and variable starting boss health are incomplete. |

### Populations, identity and estimates

* The new registrations comprise 52 monster types, including 14 bestiary creatures, 15 Bosstiary identities and 23 other actors or summons. The local client static data confirms race IDs. 2773 belongs to Adventurer Group. Fatal Bug is the server proxy that owns the group reward and cooldown. Its look 45 and the item look 52831 used for Bone Overlord are stand-ins. Appearance existence alone does not confirm the intended costume, palette, NPC outfit or animation.
* 311 creature placements cover 17 recurring types, with 120-second hunting spawns and 300-second named hunters. These include three Tamed Frazzlemaws, three kitchen skirmishers, Adlerauge, Clavius, Michael the Stalwart and Overseer Osverger. The XML omits Imperial and Night Harpy. Imperial has an estimated one-in-four roll every 30 minutes and a ten-minute lifetime. Harpies use an estimated one-in-four hourly night roll, a three-hour event, five-minute waves at up to 18 locations, and daytime cleanup. Positions, density, radii, cooldowns and timing are estimates based on walkability and guide regions.
* The 32 NPC types have 33 placements including two honour guards. The client map index supplied positions. Guard Post moved one tile south to avoid a blocked tile. Kesar currently stays at one position and checks daylight during conversation. Named mission NPCs have custom keyword handlers. The remaining soldiers and bystanders provide short hints. Patrols, complete dialogue trees, schedules and merchant assortments without verified data are incomplete.
* The Lua definitions contain 368 loot rows with numeric IDs. Observed samples informed the three Raubritters, Cyclursus, Crypt Fiend, Crypt Construct, Creepy Crawler, Night Harpy, Roaming Dread, Crypt Mage, Michael, Court Warlock, Ice Horror and The Gravedigger. The kitchen roll is separate. Samples can omit rare drops or differ across versions. All rates, counts, damage, AI, summons, resistances, mitigation, speeds, armor, charm values, occurrence settings, HP and XP should be treated as provisional unless verified independently. The following table records what the server actually uses. The wiki links are research references for each entry, including [loot statistics](https://tibia.fandom.com/wiki/Loot_Statistics/DPL), [bestiary difficulty](https://tibia.fandom.com/wiki/Bestiary/Difficulties) and the [Brazilian update tables](https://www.tibiawiki.com.br/wiki/Winter_Update_2025).

| Name | Race ID | Look | HP | XP |
| --- | ---: | ---: | ---: | ---: |
| [Raubritter Skirmisher](https://tibia.fandom.com/wiki/Raubritter_Skirmisher) | 2750 | 1900 | 11000 | 8550 |
| [Raubritter Marksman](https://tibia.fandom.com/wiki/Raubritter_Marksman) | 2751 | 1901 | 10500 | 9025 |
| [Raubritter Chastener](https://tibia.fandom.com/wiki/Raubritter_Chastener) | 2752 | 1902 | 10000 | 9500 |
| [Cyclursus](https://tibia.fandom.com/wiki/Cyclursus) | 2757 | 1884 | 13500 | 11775 |
| [Crypt Fiend](https://tibia.fandom.com/wiki/Crypt_Fiend) | 2758 | 1885 | 30000 | 19070 |
| [Walking Dread](https://tibia.fandom.com/wiki/Walking_Dread) | 2759 | 1886 | 25000 | 18000 |
| [Crypt Construct](https://tibia.fandom.com/wiki/Crypt_Construct) | 2760 | 1887 | 25000 | 19730 |
| [Haunted Hunter](https://tibia.fandom.com/wiki/Haunted_Hunter) | 2762 | 1889 | 23000 | 19500 |
| [Creepy Crawler](https://tibia.fandom.com/wiki/Creepy_Crawler) | 2763 | 1890 | 27000 | 22380 |
| [Night Harpy](https://tibia.fandom.com/wiki/Night_Harpy) | 2764 | 1899 | 14000 | 21000 |
| [Roaming Dread](https://tibia.fandom.com/wiki/Roaming_Dread) | 2765 | 1904 | 14500 | 10350 |
| [Crypt Mage](https://tibia.fandom.com/wiki/Crypt_Mage) | 2766 | 1905 | 14000 | 14200 |
| [Stag](https://tibia.fandom.com/wiki/Stag) | 2774 | 1913 | 50 | 0 |
| [Imperial](https://tibia.fandom.com/wiki/Imperial) | 2775 | 1914 | 100 | 0 |
| [Court Warlock](https://tibia.fandom.com/wiki/Court_Warlock) | 2741 | 1903 | 120000 | 147000 |
| [Adlerauge](https://tibia.fandom.com/wiki/Adlerauge) | 2754 | 1901 | 45000 | 75000 |
| [Michael the Stalwart](https://tibia.fandom.com/wiki/Michael_the_Stalwart) | 2753 | 1900 | 60000 | 75000 |
| [Clavius](https://tibia.fandom.com/wiki/Clavius) | 2755 | 1902 | 40000 | 75000 |
| [Overseer Osverger](https://tibia.fandom.com/wiki/Overseer_Osverger) | 2756 | 1902 | 75000 | 75000 |
| [Bone Overlord](https://tibia.fandom.com/wiki/Bone_Overlord) | 2771 | item 52831 | 450000 | 750000 |
| [The Gravedigger](https://tibia.fandom.com/wiki/The_Gravedigger) | 2721 | 1880 | 420000 | 750000 |
| [Ice Horror](https://tibia.fandom.com/wiki/Ice_Horror) | 2733 | 1881 | 542700 | 259000 |
| [Eldritch Dragon Lord](https://tibia.fandom.com/wiki/Eldritch_Dragon_Lord) | 2739 | 1879 | 480000 | 750000 |
| [Fatal Bug](https://tibia.fandom.com/wiki/Fatal_Bug) | 2773 | 45 | 250000 | 750000 |
| [Yorik Youngbook](https://tibia.fandom.com/wiki/Yorik_Youngbook) | 2712 | 268 | 155000 | 0 |
| [Percy Peacetinker](https://tibia.fandom.com/wiki/Percy_Peacetinker) | 2713 | 137 | 155000 | 0 |
| [Grendel Greenlunch](https://tibia.fandom.com/wiki/Grendel_Greenlunch) | 2714 | 144 | 155000 | 0 |
| [Fiona Firstdream](https://tibia.fandom.com/wiki/Fiona_Firstdream) | 2715 | 1681 | 155000 | 0 |
| [Nigel Neverguess](https://tibia.fandom.com/wiki/Nigel_Neverguess) | 2716 | 1837 | 155000 | 0 |

### Map and deployment notes

The OTBM was read for validation only. The last audited file had SHA-256 `7b8f0abba9a49d939525b659762740bf7704fa8d8b7fbf8e638f6c975e2e5d2a`. No client assets, world archive, SQL schema or user config were changed. The new placements are in the loose world XML. A separate map save during integration reordered the spawn files, removed one new NPC entry and changed unrelated houses and werecreatures. The missing quest NPC was restored. Keep those unrelated changes separate when reviewing or committing the world files. A future editor export should retain S'Zallar M'Andar at (32703, 31592, 7). The regression test checks all 32 NPC names.

The server supplies the missing Court lever (8911) at (33842, 32141, 3) through the existing action registration API. No manual OTBM edit was required for the implemented routes. The map already contains the four paired entrance teleports, battle staging lines, relic objects with action ID 100 and empty-destination portals used by the scripts. The server verifies the expected object even when the client selects a decoration. No additional chests were created at unconfirmed sites such as the daytime harpy chest and bear route.

Deploy the matching rebuilt server, shared data, global datapack and updated world XML together. If another deployment regenerates XML from a map archive, merge the new spawn entries there first. Restart to load item, appearance, NPC and quest catalogs consistently.

### Validation performed

* Configured the existing `windows-release` cache with the VS 14.44 toolset that created it, project vcpkg, matching MSVC include prefix and compiler launchers disabled. The repository has a Windows configure preset but no corresponding Windows build preset, so the build used `cmake --build build/windows-release --target canary --parallel 3`. All 28 build steps passed and linked `canary.exe`. C++ unit tests are disabled in this preset. The server was not launched.
* The required `cppcheck --enable=warning -I src src/creatures/combat/spells.cpp` encountered Boost.DI and Lua compatibility macro errors. A rerun with Lua 5.1 and the DI namespace macros defined reported 26 uninitialized-member warnings and two duplicate-condition warnings in unchanged headers. There was no parameter-order diagnostic or diagnostic on the changed line.
* Compiled 28 changed Lua files to bytecode with bundled LuaJIT. StyLua checked the 12 new Lua files. All 31 `tests/lua/test_*.lua` files passed separately, including 84 Task Board cases. `tests/lua/test_winter_2025.lua` uses simulated engine APIs. It exercises callbacks, layered objects, a missing object, the ground fallback, key use, personal beak progress, kitchen drops, mount eligibility, shield conversion, both quest paths, all six encounters, prison return, rejected team, failed spawn, expiry, reused ID, repeated death, neutral damage, healing, entry costs, reward delivery failure, merchant currency and event reload.
* Parsed all changed XML, checked item ranges against the bundled appearances, matched equipment level, vocation and slot counts, resolved numeric loot IDs, checked the corpse flags and decay chains, and cross-checked race and appearance IDs. Spell field and XML checks found independent chance and damage inputs for Divine Grenade, Spiritual Outburst and Berserk. No live critical rolls were measured.
* Scanned the loaded script directories for conflicting monster names, race IDs, item actions and position registrations. Checked 63 position registrations against the supplied map using `tests/lua/test_winter_2025.lua --positions` and a read-only OTBM scan. 62 expected objects were on the map and the Court lever is supplied at startup. Checked the 311 monster and 33 NPC coordinates for walkable tiles and overlap, with no hunting spawn in a protection zone. The 22 wildlife candidates and six sets of entry, staging and exit tiles were checked separately. Static checks do not prove navigation or runtime placement.
* Reviewed the diff and ran `git diff --check`. The two world XML files also contain the results of the separate map export. The file inventory below covers this implementation.

### Remaining in-game validation

1. Start a test database and server with client 15.25. Review registration messages, check charge persistence across a save and reconnect, and confirm the new NPC names and group boss entry in the client. Verify the outdoor entrances, ramp landing, boat selection, key locks on both sides, Court lever creation, chest access and portal destinations.
2. Run the six rooms with one and five players. Check leader placement, reconnects, simultaneous deaths, stalled summons, stage changes, damage attribution, reward chest credit, cooldown display, the 20-hour lockout, cooldown tokens, phase immunity and timeout cleanup. Tune only against measured evidence.
3. Check attacks, defense, damage split, imbuements, proficiencies, level and vocation restrictions. Test critical chance and extra damage separately and together. Try a Stag plate and shinguards with Divine Grenade, expecting 100 extra basis points of chance and 800 of extra damage before other bonuses.
4. Verify hunt density, rare spawns, corpse decay, soul cores, skinning, mount taming, NPC transactions and housing with actual inventories. Confirm premium lapse, both outfit sexes, addons and point deductions with the real Task Board UI. Client-only controls, unverified retail assets, exact text and every peripheral interaction remain outside this implementation.

### Files

#### Modified

- `AGENTS.md`
- `data-otservbr-global/lib/core/quests/catalog/init.lua`
- `data-otservbr-global/lib/core/storages.lua`
- `data-otservbr-global/lib/quests/quest.lua`
- `data-otservbr-global/npc/john_bounac.lua`
- `data-otservbr-global/npc/ruprecht.lua`
- `data-otservbr-global/npc/yasir.lua`
- `data-otservbr-global/scripts/actions/mounts/mounts.lua`
- `data-otservbr-global/scripts/actions/tools/grinder.lua`
- `data-otservbr-global/scripts/actions/tools/skinning.lua`
- `data-otservbr-global/scripts/lib/register_actions.lua`
- `data-otservbr-global/world/otservbr-monster.xml`
- `data-otservbr-global/world/otservbr-npc.xml`
- `data/XML/mounts.xml`
- `data/XML/outfits.xml`
- `data/items/items.xml`
- `data/modules/scripts/taskboard/rules.lua`
- `data/modules/scripts/taskboard/settings.lua`
- `data/scripts/actions/doors/key_door.lua`
- `data/scripts/actions/objects/carpets.lua`
- `data/scripts/lib/register_achievements.lua`
- `src/creatures/combat/spells.cpp`
- `tests/lua/test_taskboard_module.lua`

#### Created

- `data-otservbr-global/lib/core/quests/catalog/054_order_of_the_stag.lua`
- `data-otservbr-global/lib/core/quests/catalog/055_roost_of_the_graveborn.lua`
- `data-otservbr-global/lib/quests/winter_2025.lua`
- `data-otservbr-global/monster/quests/winter_2025.lua`
- `data-otservbr-global/npc/winter_2025.lua`
- `data-otservbr-global/scripts/quests/winter_2025/ada_wildlife.lua`
- `data-otservbr-global/scripts/quests/winter_2025/encounters.lua`
- `data-otservbr-global/scripts/quests/winter_2025/graveborn.lua`
- `data-otservbr-global/scripts/quests/winter_2025/isle_of_ada.lua`
- `data-otservbr-global/scripts/quests/winter_2025/stag_items.lua`
- `data/scripts/weapons/scripts/crypt_wands.lua`
- `docs/systems/winter-2025-content.md`
- `tests/lua/test_winter_2025.lua`

### Corpse appearance follow-up

The summer hunters and Book World hunters now use their dedicated corpse sprites. The corpse audit matched each fresh sprite to the creature art and verified the container and corpse flags. The XML records 14 four-stage decay chains with existing Canary timings. Dworc Shadowstalker, Orclops Bloodbreaker and Varg start at 51537, 51538 and 51539. Their first decay targets are 51540, 51543 and 51546 respectively. This sequence keeps each creature in its own chain.

Bone Bear uses look 1888 and its existing corpse chain beginning at 52567. Night Harpy retains 52680 as the fresh corpse, which the knife action recognizes. Roaming Dread and Crypt Mage retain the corpse art of Walking Dread and Crypt Construct. Exact replacements were unconfirmed. The adjacent corpse ranges 52697?52704 and 52832?52835 show the missing-sprite marker in the supplied client, so these IDs are unsuitable for visible loot corpses. Bone Overlord, Eldritch Dragon Lord and Fatal Bug retain working fallback corpses until matching assets are verified. The staged adventurers and mechanical actors keep their existing scripted deaths. [Haunted Hunter and Bone Bear](https://tibia.gg/en/wiki/haunted-hunter) ? [Roost of the Graveborn encounters](https://www.tibiawiki.com.br/wiki/The_Roost_of_the_Graveborn_Quest)

The Lua corpse catalog test checks the fresh IDs and every decay target. The appearance audit verifies that each stage has the corpse flag and only the container stages are declared as loot containers.
