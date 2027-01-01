# Canary-specific guidance

The global Git, commit, PR, C++ header, exception, and documentation policies apply. This file only records Canary-specific gates.

## Reviewing Changes

- When asked to review or self-review a change, also read `.agents/docs/self-review-rules.md`.

## World map

- Before you read, edit or review `data-otservbr-global/world/map`, read `.agents/skills/world-map/SKILL.md`.

## Recurring Defect Prevention

- For Lua encounter timestamps in milliseconds, use Canary's registered `systemTime()`. Exercise the encounter entry point without adding nonstandard functions such as `os.mtime` to the test runtime.
- For persistent reward cooldowns, store a Unix expiry in seconds in player KV and check it again on delivery. Test two open claim windows and the exact expiry boundary.
- Return `true` from Lua talk actions after handling input, including usage errors. Exercise the registered `onSay` on both success and refusal to verify the command is consumed.

- Quest catalogs load before vocation constants. Resolve `VOCATION` inside mission callbacks and validate catalog loading with the global unset before checking vocation-specific text.
- Allocate mission IDs across the loaded quest catalog. Searching literal assignments misses generated missions. Validate uniqueness across quests after loading the catalog.
- Match Measuring Tibia requirements to the exact subarea names and IDs in the bundled discovery catalog. Check saved city and surroundings progress alongside an optional subarea, whole-region completion, and placement of five reachable points in a small subarea.

- For a reusable defect, inspect analogous paths by behavior and ownership, fix confirmed siblings atomically, and keep the audit proportional; do not turn a one-off into a speculative refactor.
- Decide whether tooling makes recurrence impossible. If not, add a narrow rule to the nearest `AGENTS.md` that states the unsafe pattern, required alternative, and validation rather than incident history.
- Prefer enforceable safeguards—types, helpers, static checks, architecture docs, or focused tests—especially for lifetime, arithmetic, identity, ownership, bounds, and cancellation escapes.
- In Lua tile-item scans, treat a missing `Tile:getItems()` result as empty and pass item IDs to `ItemType`. Validate ground-only tiles and tiles with blocking items.
- For a fixed map interaction authorized by its coordinates, verify the expected object on that server tile when clients can select layered decorations. Validate a decoration on the correct tile and the absence of the object.
- Give each action position and each movement event type and position one registration across the loaded scripts, including registrations through helpers such as `SimpleTeleport`. Scope encounter routes to their map positions and validate registration plus active and inactive portals.
- For player drops on fixed positions, check the engine's event dispatch before using a position-based AddItem handler. In `playerOnItemMoved`, verify the moved item itself reached the intended server tile before consuming it. Exercise rejected moves with a matching item already on the tile.
- In step-in callbacks that apply tile effects or move a player, check that the player is still on the event tile before acting. Validate a layered teleport on success and failure.
- Give terrain conditions a distinct source ID and sub-ID. Preserve their timers across adjacent affected tiles and remove only the terrain effect on exit. Test equipment changes while stationary and concurrent spell conditions.
- Register each source item ID in one Lua `Action` per datapack profile. Route shared items by target in that handler and validate registration and each use through the shared action.
- For stateful floor tiles, register gameplay effects for both item forms even when the visual transformation only applies to one. Resend tile-dependent menus during client session setup. Validate both tile forms on entry and exit, and reconnect while still on the tile.
- Check the bundled map flags when migrating monster spawns. Preserve forced placement for monsters staged on protection-zone tiles and validate entry through the registered lever.
- After a map spawn export, check that every active spawn name resolves in the selected datapack and that each group has children. Compare respawn interval outliers with nearby placements and check that the loader can scale them without overflow. Preserve placements for unfinished encounters as inactive references until their scripts own placement.
- When populating an area, reconcile monster definitions against both world spawn data and encounter registrations. Use world spawns for recurring hunting creatures and trigger scripts for rare or encounter-only creatures. Validate spawn tiles, failed placement, and trigger expiry.
- Define each Lua raid ID and spawn zone in one loaded script. Resolve calendar entries against their engine's registered IDs and record slots only after a successful start. Validate the catalog, busy-slot retries, and reloads.
- For user-facing local dates, format a local `std::tm` obtained with `localtime_r` (Linux) or `localtime_s` (Windows), rather than a `system_clock::time_point`. Check the conversion result before formatting. Test whole-second output, non-UTC calendar boundaries, and failed conversions.
- Send gameplay skill advances through `sendSkillAdvance`. Verify the event-specific IDs against the client decoder and cover the emitted packet bytes when changing the mapping.
- For impact tracker opcode 0xCC, select the damage-dealt layout by client family and version. Check each analyzer kind against its reader and verify the next message boundary with a nonzero damage element.
- In Lua bindings that accept both numeric enums and names, check the Lua argument before conversion. Treat zero as a valid enum value where defined. Test zero, a nonzero enum, and a named value.
- In Lua request parsers, check unread bytes before consuming required fields and leave unused packet suffixes unread. Validate the shortest supported request, a truncated required field, and a request with the suffix present.
- For the Soulseals window, send completed Animus Mastery race IDs in opcode 0xBA and keep encounter eligibility separate. Validate the emitted list with mastered, eligible unmastered, and ineligible creatures, then exercise admission through the selection request.

## Combat, Currency, and Catalog Validation

- For monsters that push creatures and must block each other, set `pushable = false` explicitly. Verify that two of the same type and a mixed pair cannot enter each other's tiles.

- Apply equipped spell augments to the matching combat field. Verify critical chance and extra damage independently in basis points, including a spell with both bonuses.
- Cyclopedia donation debits, totals and audits must commit together in the existing protobuf `kv_store`. Use `CyclopediaStorage` for `cyclopedia.atomic.*`; never put this transaction-owned keyspace in the global KV write-back cache or recreate the legacy tables at runtime. Preserve source SQL during migration, reject conflicting imports, and validate migration rollback, restart persistence and stale-owner behavior.

- Combat transformations must read and write the matching damage component; never use a primary amount to calculate a secondary result or overwrite an already computed primary result. Validate unequal components, secondary-only effects, and both components together.
- In Lua health-change callbacks, convert signed hit values to positive damage before comparing against a phase threshold. Return zero damage for invulnerable phases, and validate both damage components and healing through the registered event.
- Scripted phase immunity must cover originless combat, which skips health-change events. Validate reflected neutral damage during and after the protected phase.
- When a scripted monster death replaces the body with a tile mechanic, disable the default corpse with `corpse = 0` and keep normal death events enabled. Validate that only the replacement appears and the intended creature can step onto it.
- Keep loot processing enabled for unmastered monsters whose death events award progress. Use the loot table or loot callback for reward filtering and validate the event through the normal creature-death path.
- Count shared world objectives through one creature death event. Per-player kill callbacks run for each credited party member. Validate both thresholds and reload with progress already recorded.
- Verify NPC and monster outfits against the correct registry in bundled appearances. Use `lookType` for creature outfits and `lookTypeEx` for item appearances, and check loaded registrations for invalid looktype warnings.
- When assigning a nonzero monster corpse ID, verify the fresh corpse sprite, corpse and container flags in the bundled appearances, and the complete decay chain in the item definitions. Do not infer stage order from adjacent IDs. Decorative items and missing-sprite placeholders must never be assigned as corpses.
- Verify the pickup flag for boss reward item IDs against the bundled appearances and XML overrides. Deliver only pickupable items and exercise a mixed reward with a map-only appearance.
- Use a verified item ID for monster loot when multiple registered items share the same name. Check new name-based loot against both item definitions and bundled appearances.
- Keep one `items.xml` override per server item ID, including IDs covered by ranges. Reconcile attributes into the surviving node and validate catalog uniqueness and the affected item behavior.
- Resolve numeric bestiary race IDs with `MonsterType(raceId)` before passing them to a binding that requires a registered bestiary entry. Exercise kills without a bestiary entry alongside valid kills.
- Validate player-entered money as finite, positive, integral, and within the accepted range before monetary bindings or mutations. Exercise rejected values and successful operations; preserve explicitly supported nonnumeric commands such as `all`.
- Game Store offer IDs must match the advertised registered item, mount, or outfit, and quantity fields must match the purchase handler's `count` or `charges` contract. Validate the real catalog through delivery helpers against the relevant registrations; XML absence alone does not prove an asset-backed item invalid.
- When tuning concoction bonuses, verify numeric item and Game Store descriptions against the effect applied by the gameplay path. Test configurable callback effects against the registered amount.
- NPC shop dialogue must match the registered item currency. Verify the advertised item ID and validate a purchase with sufficient inventory currency and a refusal with insufficient funds.
- When custom NPC dialogue handles `trade`, disable the FocusModule trade callback so its keyword cannot consume the request. Validate the response through NPC speech dispatch.
- Hunting Task Point shops must check premium eligibility before charging for premium cosmetics when ownership APIs hide them after premium expires. Validate previously owned rewards after premium lapse and a successful purchase with premium.

## House Ownership and Item Transfer

- When loading house items, report a deliberately skipped, fully decoded record as success. Keep malformed records fatal in World mode. Validate an empty fixed bed followed by another item and a truncated bed attribute.

- When clearing house ownership, update the in-memory auction state and persisted state together. Validate eviction followed by a save and reload, and preserve active auctions on unowned houses.
- Collect transfer candidates before wrapping or moving items from a tile or container. Validate mixed pickupable and wrappable items, including contents of wrappable containers, and preserve the recipient of owner-bound items.
- Within one inbox transfer, reuse the same loaded player for each recipient GUID. Validate that multiple items routed to the same offline character persist together.
- For automatic eviction, commit changed inboxes, remaining tile data, and the vacancy together. Keep the owner while any delivery is blocked. Enable normal map saves only after startup eviction succeeds. Validate full inboxes, partial delivery followed by retry, and rollback on a failed database write.
- Use rollback-on-failure transactions for grouped house writes. A failed statement must end the transaction instead of reconnecting and retrying the statement in autocommit mode.

## Server self tests

- A change in the behavior of a system that has a suite in `data/selftest/suites` updates that suite. Read `docs/development/self-tests.md`.
- A new feature or a bug fix also adds a self test when only a running server shows its effect and no other automated test covers it. Cover the real case that a player or a script meets, and see the test fail without the change. When a self test cannot cover it, say why in the pull request.

## Deferred Callback Lifetime Safety

- Assume scheduled, deferred, timer, and worker callbacks can outlive their source object or state.
- Never capture raw `this`, references, iterators, or mutable-container pointers across that boundary. Use immutable values plus `std::weak_ptr` or re-resolvable identity validated with the original identity, generation, epoch, or session token.
- Removal, replacement, reload, or reinterpretation must cancel pending work or advance a checked generation. Callback-owning types are non-movable unless moving cancels or safely rebinds every event.
- Use bounded arithmetic for intervals; stale work must become a no-op before gameplay, Lua, combat, movement, persistence, or client output. Cover destroyed/replaced owners, reused IDs, shutdown, and ownership transfer where practical.
- Award encounter completion from the verified objective of the active run. Keep reset and timeout paths reward-free. Validate a failed spawn, a repeated completion event, and a stale callback after arena reuse.
- Apply temporary health penalties through scoped conditions after admission succeeds. Never overwrite saved maximum health for an encounter. Check rejected teams, failed spawns, early exit, timeout and victory on every floor.

## Static Ownership Lifetime Safety

- Never rely on cross-translation-unit static destruction order for caches, registries, or other global owners of gameplay objects. Prefer runtime-owned state; when global ownership is unavoidable, provide an explicit idempotent drain during controlled shutdown.
- Stop and join every producer and consumer before draining global ownership, and release retained objects while all services their destructors may access are still alive. Validate shutdown with retained entries and lifetime instrumentation where practical.

## Canary build discipline

- Before an authorized local build, read `docs/building/local-validation.md`; its maintained entry-point, environment, preset, cache, and MSVC Ninja workflow is mandatory.
- Fetch NuGet from the bootstrapped vcpkg checkout and check both the fetch status and the reported file before passing it to Mono. Validate a failed fetch and any file-cache fallback.
- C++ source/header additions, removals, and renames must update every maintained entry: the relevant CMake list, server `vcproj/canary.vcxproj`, and test CMake list when applicable.
- Keep backports for in-tree vcpkg ports beside the portfile so builds can apply them from disk. Verify each SHA-512 against the pinned upstream recipe, apply the backports in order to the pinned release, and check package resolution for affected triplets.

### MSVC Ninja dependency tracking

- Before configuring, repairing, or auditing an MSVC Ninja build, read `docs/building/local-validation.md#msvc-ninja-dependency-tracking`. Its code-page, launcher, dependency-log, and concurrency rules remain mandatory.

## Precompiled Header Policy

- `src/pch.hpp` owns broad shared standard includes; do not duplicate an unguarded PCH include.
- Headers must declare their public dependencies. When a source needs a PCH-provided include without PCH, guard it with `#ifndef USE_PRECOMPILED_HEADERS`; add broad includes to the PCH with the same local fallback.
- Include the owning project header for each new dependency in the source file that uses it. Use the non-unity Linux Debug CI job to check include completeness.

## Declaration Parameter Order

- A definition names its parameters as its declaration does, in the same order. Same-typed parameters reordered in either one still compile, and a call written against one passes values the body reads under the other's names; before reordering a call's arguments to match a declaration, read the definition.
- Validate with `cppcheck --enable=warning -I src` on the files that define the changed functions: each changed `.cpp`, and for a changed header the `.cpp` that defines its functions, or the header itself where it defines them. It reports a reorder as `funcArgOrderDifferent`, which it misses without `-I src`.

## Lua Shared Userdata Gate

- Before changing `std::shared_ptr` Lua userdata, read `docs/systems/lua-shared-userdata.md` and use its typed trait, registration, and push helpers.
- Never combine shared `pushUserdata` with a manual metatable, use a weak metatable for shared userdata, or wrap a borrowed object without a no-op deleter. Run the document's two `rg` checks and investigate every match.

## Docker Quickstart Policy

- For quickstart changes, read `docs/docker/quickstart-for-beginners.md` and `docker/DOCKER.md`; keep CI/build, development, and user quickstart responsibilities separate.
- The default client path is `login-server` at `http://localhost:8088/login`, never MyAAC `login.php`. MyAAC remains website/admin-only, uses `slawkens/myaac` `2.x`, and keeps `http://localhost:8080`; public config stays `CANARY_*`, and the quickstart uses the published Canary runtime image.
- Bazaar ownership transfer must await a committed final character save and seal the old session under the same persistence lock. Retain failed logout saves until retry; queued and direct old-session saves must not write after transfer. Queued login and reconnect must revalidate the authenticated account against the loaded character owner. Discovery must opt in only from the owning creature walk task, never from pushes, Lua moves or the teleport animation flag; validate adjacent native/script teleports and door rollback.

## Store delivery validation

- Store bundles must validate every registered component and prepare all owner-bound decoration kits before charging or granting cosmetics. A delivery, unlock or payment failure must remove the kits and restore the exact prior cosmetics; the purchase is charged once. Validate with `tests/lua/test_store_bundles.lua`.
- House and bed Store offers must check `ITEM_DECORATION_KIT` space for every part, bind every kit to its buyer, and remove new kits on failure. Record summaries only after payment. Validate with `tests/lua/test_store_house_purchase.lua` and `tests/lua/test_store_house_catalog.lua`.
- Ownership checks for purchases and rollback must use `hasOutfit(lookType, addon, true)` and `hasMount(mountId, true)`, never access-based wearability.
