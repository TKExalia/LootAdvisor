# Changelog

## 0.1.7 — 2026-12-26

- Add independent per-character ignore filters for Common (white) and Poor (grey) items. Both default off to preserve recommendations for leveling characters.
- Exclude selected qualities before consulting Pawn or pricing providers; refresh icons when the options change. Does not alter Pawn or PawnSpecIcons. Regression coverage added; live UI verification pending.

## 0.1.6 — 2026-12-25

- Reuse confirmed native Pawn 2.14.12 stock bag arrow results to reduce shared query contention. Defer disposal while the native slot is pending or mismatched and preserve the cross-weapon protection gate. Fall back to the public query for other configurations. Live timing pending.

## 0.1.5 — 2026-12-25

- Default-on, per-character exclusion for bag items, profession/reagent bags, quivers and ammo pouches. Items stored inside bags remain eligible for recommendations.
- Add an independent container toggle to `/la` and status output. Exclude these items before pricing or Pawn queries; automated regression coverage added. Live testing pending.

## 0.1.4 — 2026-12-21

- Protect two-handed weapons identified as upgrades by PawnSpecIcons 0.2.3’s optional cross-weapon comparison, even if Pawn’s own arrow is absent.
- Invalidate recommendation cache on comparison-option changes, defer on incomplete scores and preserve native Pawn protection without the companion.
- Regression coverage for companion positives, negatives, pending/error results, version compatibility and refresh notifications. Live testing pending.

## 0.1.3 — 2026-12-21

- Default-on per-character profession-tool protection (mining picks, skinning knives including Forever quest alternatives, fishing poles, and common crafting tools).
- Manual per-character item-ID exclusions: /la ignore, /la unignore, /la ignored. Manual exclusions are independent of the profession-tool setting.
- Filter excluded items before Pawn and pricing calls. Regression coverage for both exception types.

## 0.1.2 — 2026-12-21

- Move recommendation markers to the top-left of bag slots.
- Default to native game textures (gold coins, auction parchment, and Disenchant), with a per-character letter-mode toggle.
- Share the Disenchant texture for ordinary and boosted DE by default; optional separate Salvager item texture with fallback. Valuation remains unchanged.
- Extend regression coverage for marker position, live visual-mode toggles and fallback. In-game rendering pending.

## 0.1.1 — 2026-12-21

- Default to recommendations for equippable items only; per-character opt-out.
- Independently filter trinkets and relics by their equipment slot (default off).
- Include the separate carried reagent bag, while excluding bank containers.
- Regression tests cover new scopes, reagent-bag lifecycle, and BoP exclusion on non-enchanters (including transient unbound slot reports). Live verification pending.

## 0.1.0 — 2026-12-21

- Initial standalone inventory recommendation addon for WoW Forever (16001).
- V/A/D/S markers with vendor, net auction, ordinary and boosted disenchant
  estimates; +0.5 conditional dust/essence model, no shard/crystal bonus.
- Per-character settings, independent disposal filters, configurable marker
  size and minimum gain, configurable conservative handling of missing prices.
- Actual item-instance binding and optional tradeable-alt disenchanting;
  hide on Pawn upgrades (including pending Pawn evaluations).
- No standard item-tooltip modifications, optional separate icon tooltip.
- Auctionator database-update and Pawn-refresh hooks; bounded deferred scans.
- Regression coverage for pricing, settings, binding, Pawn, and bag lifecycle.
- Live WoW testing pending.
