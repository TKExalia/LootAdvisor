# Changelog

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
