# Development

## v0.1.0 checkpoint

Default branch: main. Keep manifest, Core.VERSION and CHANGELOG.md consistent.
Use small tested commits, and continue autonomously until a live test or
decision is needed. Do not change Pawn, PawnSpecIcons, Auctionator, SkillUpForever
or LootTracker to make LootAdvisor work. Preserve their existing behaviour.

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
