# Development

## v0.1.0 checkpoint

Default branch: main. Keep manifest, Core.VERSION and CHANGELOG.md consistent.
Use small tested commits, and continue autonomously until a live test or
decision is needed. Do not patch external addons to make LootAdvisor work. Preserve existing behaviour; the separately authorized PawnSpecIcons 0.2.3 comparison integration uses a versioned public API.

### Modules

- Core.lua: pricing maths, option defaults and deterministic candidate selection.
- Providers.lua: runtime adapters, current slot binding, Pawn gating, AH pricing,
  raw Buddy outcomes, profession eligibility. Uses documented integration points
  from TKExalia/LootTracker and TKExalia/PawnSpecIcons, not their private state.
- Settings.lua: per-character preferences, commands, independent options panel.
- Bags.lua: weak-key overlay registry, bag-frame discovery, secure post-hooks
  with deferred coalesced scans, 12 evaluations per pass, bounded item-data retry,
  exact link + actual binding cache keys, combat suppression, optional independent
  tooltip. Does not modify item button fields or GameTooltip.

### Salvager research checkpoint (2026-12-21)

Latest LootTracker export: 266 recorded disenchants (258 boosted, 8 normal).
Of the boosted observations, 244 were dust/essence and 14 shards; all observed
shards were quantity one. The initial 124 boosted had an estimated +0.597
materials per eligible outcome relative to Buddy's conditional baseline.
The additional 134 boosted had approximately +0.413 per eligible outcome
against standard conditional ranges (normal assumptions). Combined about
+0.50. This motivates the +0.5 expected quantity constant but does not determine
an independent 50% proc chance. No private saved variables are shipped.

### Tests

Run in repository root:

    lua5.1 tests/syntax_test.lua
    lua5.1 tests/core_test.lua
    lua5.1 tests/providers_test.lua
    lua5.1 tests/bags_test.lua

Alternatively use `python tests/run.py tests/syntax_test.lua tests/core_test.lua tests/providers_test.lua tests/bags_test.lua`
with system liblua5.4. CI runs Lua 5.1. Local mocks do not prove Blizzard API
compatibility, absence of taint or in-game rendering.

### First client test

1. Restart WoW after cloning; type /la status and verify Auctionator/Buddy.
2. Open combined stock bags. Verify V/A/D/S on known non-upgrade loot; no mark
   on a known Pawn upgrade. Verify underlying item click and drag still work.
3. Disable direct AH resale in /la and check that D/S/V recompute.
4. Disable Salvager; check D and normal vendor choices.
5. Toggle separate hover tooltip, verify standard tooltip is unchanged.
6. Move an item between bags, open/close bags, compare a soulbound BoE to an
   unbound copy; test on a non-enchanter and after gear/spec changes.
7. Confirm no icon flicker or Lua error. Report missing marks with /la status,
   enabled settings, item link, screenshot; no quote should silently be zero.

Current PawnSpecIcons main 0.2.2 provides no published per-scale exclusion API.
The first release uses Pawn's own upgrade-arrow predicate (visible/eligible
scales and level gating), not guessed companion settings. If a future version
adds an exclusion API, integrate it explicitly after confirming semantics.
Custom bag integrations, minimum enchanting skill eligibility, and real-world
auction sale risk are not yet implemented.

## v0.1.1
User confirmed V/A and Pawn-protected icons appear in Combined Backpack. The reagent bag was omitted by the bag ID restriction; include its enum ID (5 fallback on Forever) while excluding bank slots. Default to only equippable items by GetItemInfo equipLoc, independent of disenchant quality/class eligibility. Individual trinket/relic exclusions default off. Preserve existing settings, hide excluded slots before price queries, and invalidate caches on toggles. Test both on and off in-game; first separate-reagent-bag rendering still needs verification.
Existing binding logic retained: bindType 1 never counts as transferable, even if a slot reports unbound. New explicit test checks BoP excludes auction, DE and Salvager when Disenchant is not known, and allows DE/S when it is known.

## v0.1.2
User requests top-left, game textures by default, letters optional. Vendor uses INV_Misc_Coin_02, AH uses INV_Misc_Note_01, both DE methods use INV_Enchant_Disenchant by default. Distinct Salvager toggle resolves item 279985 through the client icon API; it falls back to DE if unavailable. Neither display setting affects valuations, priority or Pawn protection. Verify visual rendering and placement in-game (especially potential overlap with Pawn if protection is explicitly disabled).

## v0.1.3
Known profession tools are excluded by stable item IDs and fishing pole weapon subclass, not locale-specific names. Verify on Mining Pick 2901, Skinning Knife 7005, any Forever alternate knife (e.g. Keen 269716 or Yeti 287069) and fishing poles. Included client records for future tools do not imply availability. Manual ID exceptions allow new/unlisted tools and situational gear to be protected without an addon update. Applies to all copies of a given ID on the current character. /la unignore removes manual protection only; other filters still apply.

## v0.1.4

PawnSpecIcons 0.2.3 offers an opt-in/out cross-weapon comparison enabled by default. Keep the native Pawn arrow predicate as the first protection gate. If it returns false, consult the version-1 PawnSpecIconsAPI.GetCrossWeaponUpgrades; nonempty results protect the item, empty results permit normal valuation, and nil/error results defer. Without the compatible API, keep the original behavior. Subscribe once to RegisterForUpdates so /psi weapons on/off refreshes both addons; equipment changes and Pawn refreshes are already observed. Check actual 1H/shield plus 2H upgrades in-game before using disposal recommendations on those items.

## v0.1.5

Exclude storage container items by class ID (1 Container, 11 Quiver) and bag equip locations. Default on for existing and new characters, with an independent `/la` checkbox. This is item-level filtering, not filtering by the containing bag ID: contents of ordinary and reagent bags remain eligible. Verify an unequipped bag, profession bag, quiver or ammo pouch, and ordinary loot in-game; toggling off restores the previous behavior subject to the other scope filters.

## v0.1.6 native arrow result reuse

When the verified Pawn 2.14.12 stock bag advisor is enabled, read its slot cache stamp, exact link and native UpgradeIcon visibility instead of calling the shared budgeted predicate again. Unknown/mismatched results are pending and never permit disposal; known negatives still consult the optional PawnSpecIcons cross-weapon API. No Pawn state is written. Other versions, disabled native bag advisor or absent native icons retain public-predicate fallback. Validate cold bag refresh latency with both companion addons installed; no change to Pawn's own time budget or valuation math.

## v0.1.7 item quality filters

Add independent opt-in per-character Common (1) and Poor (0) exclusions in `/la`. Keep both defaults false for leveling characters and existing saved variables. Apply these exact-quality filters in InScope before Pawn/price providers and independently of the equipment-only option. Regular green and higher-quality items remain eligible; no change to other addons or valuation. Verify both checkboxes, status text, immediate icon refresh, and settings persistence.
