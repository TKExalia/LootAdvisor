# LootAdvisor

A standalone WoW Forever bag addon that recommends how to dispose of loot based
on estimated net proceeds. It does not sell, auction, disenchant, or move items.

| Icon | Meaning |
| --- | --- |
| V | Vendor |
| A | Auction House |
| D | Ordinary disenchant |
| S | Save for disenchanting with Arcane Salvager |

Markers are placed at the top-left of carried inventory slots and sized
independently of Pawn. Native game icons are the default (gold coins for Vendor,
parchment for Auction, Disenchant spell icon for both D and S). Enable the
letter mode or the separate Arcane Salvager item icon in settings. The normal item tooltip is never modified.
Optional separate valuation tooltips appear only over the recommendation icon.
All icons are click-through. Recommendations are hidden during combat.

## Installation

Clone this repository as `World of Warcraft\...\Interface\AddOns\LootAdvisor`
or extract the GitHub source ZIP and rename the extracted folder from
`LootAdvisor-main` to `LootAdvisor` under AddOns. The folder must directly contain
`LootAdvisor.toc`. Restart the game when installing a newly added addon.

Optional integrations:
- Auctionator: item-link-specific resale quotes and item-ID material quotes.
- Disenchant Buddy: normal disenchant outcomes; no bundled or duplicated loot table.
- Pawn: suppress disposal icons on its upgrades by default. PawnSpecIcons 0.2.3 or newer also protects independently detected two-handed upgrades against your currently equipped one-hand/off-hand gear. PawnSpecIcons is optional; LootAdvisor does not modify its settings. On verified Pawn 2.14.12 stock bags, reuse the native arrow result to avoid consuming Pawn's shared evaluation budget twice; wait for unresolved slots and use the public predicate on other versions/configurations.

## Settings

Type `/la` or `/lootadvisor` outside combat for the per-character settings panel.

- Optional color-coded letters instead of native game icons; optionally distinguish the Salvager icon.
- Equippable items only (default on); disable to include materials and consumables, including items stored in the reagent bag.
- Ignore bags and storage containers (default on), including profession/reagent bags and quivers. This excludes the bag items themselves, not items stored inside them.
- Independently ignore white (Common) or grey (Poor) items (both default off, including on existing characters). Applies to LootAdvisor markers only.
- Independently ignore trinkets or relics (both default off).
- Ignore known profession tools by default (mining and skinning tools, fishing poles and common crafting tools).
- Manually protect additional item IDs with `/la ignore <item link or ID>`. Use `/la unignore <item>` to remove a manual exception and `/la ignored` to list them. All copies of the item ID are protected on that character.
- Toggle direct Auction House resale without disabling auction prices for materials.
- Independently allow ordinary disenchanting and saving for Salvager.
- Protect Pawn upgrades, including optional PawnSpecIcons cross-weapon results; unresolved results hide the icon. Toggle the companion comparison with `/psi weapons on/off`.
- Allow tradeable gear to be disenchanted on an alt (default on).
- Hide recommendations if an enabled eligible price is unknown (default on).
  Disable this only if you want the best *known* option even with incomplete data.
- Enable an independent valuation tooltip (off by default).
- `/la size 35` sets icon size to 35% of the slot (range 25-48, default 42).
- `/la gain 5` requires at least 5 silver improvement over vendoring (default 0).
- `/la on`, `/la off`, `/la refresh`, `/la status`.

## Valuation

Vendor price is the game's per-unit sell price. Auction resale and estimated
material proceeds both deduct a 5% auction cut; quotes are estimates rather than
guarantees and omit deposits, sale probability and time. Disenchant estimates use
the probability-weighted mean quantity for each outcome. Arcane Salvager adds
0.5 expected units to dust/essence outcomes only, without changing shard/crystal
quantity or material outcome probabilities. The per-craft consumable cost is
not allocated. S can appear with the buff inactive because it recommends saving
the item for later. Normal disenchant wins an equal rounded-copper tie with S;
vendor wins ties overall, then auction, then ordinary DE.

Actual binding is read from the bag instance rather than relying on BoE alone.
Binding/data uncertainty suppresses recommendations. Bound gear is only
considered for DE when the character knows Disenchant. Tradeable gear may be
sent to an enchanter if the corresponding setting is enabled. Not every
enchanter will have the required skill for every item; the initial version checks
spell knowledge, not per-item enchanting skill requirements.

## Scope and status

v0.1.7 targets the stock WoW Forever bags (including Combined Backpack and the separate reagent bag).
Custom bag replacements are outside the supported scope. See
[development status](DEVELOPMENT.md#current-status) for pending client checks
and [Windows tests](DEVELOPMENT.md#windows-regression-tests) for local validation.
The additive Salvager model is supported by community measurements
and is not an assertion about the exact server implementation. LootAdvisor
never takes action on items.

## Credits

TKExalia. Design and API integration references: PawnSpecIcons, LootTracker
(original author Daylight), and SkillUpForever. Pawn, Auctionator and Disenchant
Buddy are optional separate addons; their source/assets are not bundled.
