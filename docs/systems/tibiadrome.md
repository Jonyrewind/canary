# Thais Tibiadrome

This encounter uses the custom Thais hall in `data-otservbr-global/world/otservbr.otbm`. Keep that map when deploying. The older downloadable world lacks the hall. The scripts do not write to the OTBM.

## Starting the server

Deploy the rebuilt server and both data directories together. Start the server with the OTServBR Global data pack and the custom world. A full restart loads the new monster definitions, map hooks, combat rules and database migration 61. The migration adds `players.drome_score` and `tibiadrome_results`. Back up the database before upgrading a live world.

The Thais entrance only changes destination if the lever, both return portals, lobby and arena floor are present. Startup fills the empty top of the existing stairs with ground 469 and assigns action ID 1050 to the closed level gate. All of these adjustments are in memory.

| Object | Position (x, y, z) | Item |
| --- | --- | --- |
| Thais entrance | 32352, 32221, 7 | 1959 |
| Return to Thais | 32285, 32205, 11 | 1959 |
| Arena return point | 32291, 32205, 11 | 7760 |
| Leaderboard and live status | 32291, 32203, 11 | 36828 |
| Rules | 32285, 32208, 11 | 36829 |
| Active modifiers | 32285, 32207, 11 | 36830 |
| Lorenzo | 32297, 32203, 11 | NPC |
| Stairs | 32291, 32208, 11 and 12 | 469 above 1977 |
| Level gate | 32291, 32205, 12 | 22504 |
| Lever | 32289, 32198, 12 | 8911 |
| Waiting line | 32289, 32199 through 32203, 12 | 429 |
| Center grate | 32290, 32186, 12 | 21298 |
| Arena exit | 32295, 32178, 12 | 34111 |

## Playing and testing

1. Use the Thais entrance with a premium character of level 50 or above. Read all three boards and walk down the stairs. The leader stands on the first grey tile south of the lever. Up to four more characters in shared experience range can join.
2. Pull the lever. Check the eight-second preparation period and the two-minute deadline. Expect 4, 8, 11, 14 or 17 monsters for one through five remaining players.
3. Try a health potion, a mana potion, a rune and an arrow or bolt. Check the stack sizes, empty flasks, skill progress and stamina before and after combat. Test friendly fire and a spell that costs soul.
4. Clear one wave, then have one teammate use the north exit. The others should continue. Check entry health and mana, the one-hour cooldown and the five-level starting penalty. Repeat with lethal damage and a timeout.
5. Check the standings and talk to Lorenzo using `hi`, `points`, `trade` or `lower`. For a purchase, say the item number or name and then `yes`.
6. On a disposable test database, verify a rotation boundary with an offline competitor. Check the score, top-five title, points and inbox after login, then reconnect and confirm there is no second payout.

Run `luajit tests/lua/test_tibiadrome.lua` from the repository root for the simulated encounter, shop, potion and reward tests. These use Lua stand-ins for the engine and database. They do not open the production database.

## Implementation and tuning

- `data-otservbr-global/lib/others/tibiadrome.lua` owns the calendar, record queries, ranking, prize allocation and claim cursor. Rotations use local server save every other Wednesday, anchored to 9 December 2026. A deterministic local schedule selects two different modifiers. It does not retrieve the live Tibia pair.
- `data-otservbr-global/scripts/quests/tibiadrome/arena.lua` owns the run, participant identity, eight-second breaks, modifiers and recovery. Each spawned monster gets a wave-specific condition and a death handler. A failed spawn, removal or stale death cannot complete a wave. Starting health and damage scale by 1.039 per wave with an exponent cap of 300 for arithmetic safety.
- `data-otservbr-global/monster/tibiadrome/arena.lua` defines the five opponents. Damage, support stacks, jump cadence, elemental effects and invisibility timing are tuning estimates. Check these with representative parties. The one-second arena clock samples seed occupancy and telegraphs with magic effects.
- `data-otservbr-global/scripts/quests/tibiadrome/hall.lua` implements the boards and Drome Cube. `data-otservbr-global/npc/lorenzo.lua` implements the reward catalogue. The shop uses NPC dialogue and a text window.
- The C++ combat checks use the zone name `tibiadrome.arena`. The two title checks share storage keys 64091 and 64092 with Lua. Keep the names and keys aligned.
- Each completed wave updates the rotation best only when higher. A tie favours less character experience at the time of the record, then the lower character ID. Settlement adds the best level to cumulative score. The next claim credits ten spendable points per level. Potions are delivered to the inbox with failed deliveries retained on the character.

The encounter is scoped to the supplied Thais map. The hall and spectator area's map protection flags remain as authored. Other cities do not get new arenas.

Reference mechanics are described in [Tibia's combat manual, section 5.3.14](https://www.tibia.com/gameguides/?section=combat&subtopic=manual) and the [Tibiadrome guide](https://tibia.gg/en/articles/tibiadrome).
