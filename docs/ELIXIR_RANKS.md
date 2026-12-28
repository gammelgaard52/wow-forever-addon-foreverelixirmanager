# Elixir rank evidence and selection

The 0.6.3 selection policy compares known effects across elixirs, scrolls and
selected active buffs. The original ranks and the added consumable records use
the December 25 item export for Forever build 71619. See [live test results](VALIDATION.md).

## Selection contract

The original six groups and the discovery categories retain their numbered
toggles and saved keys. Each enabled, carried item must meet the client's
required level. A known stronger item that is waiting for data holds back a
weaker item for that effect until its data arrives or the load fails. A weaker
item remains eligible for an effect if the stronger item is disabled, absent,
over-level or failed to load.

For each effect, compare the actual bonus of all eligible items with the largest
recognized active bonus. A known item must win at least one effect that improves
on the current buff. On equal amounts, prefer an item that improves more effects,
then use the existing group and item order. An item that wins all of its useful
effects precedes an item that wins only some. For example, +25 Strength can go up
first, followed by Elixir of Brute Force if its +18 Stamina is still useful.
Each item still needs its own manual click outside combat.

## Overlapping effects in Forever

| Basic scroll ranks I–IV | Bonuses | Known elixir overlap |
|---|---|---|
| Strength | 5, 9, 13, 17 Strength | Minor Strength, Ogre Strength, Strength, Greater Strength, Giant Growth, Brute Force, Ferocity, Grizzly |
| Agility | 5, 9, 13, 17 Agility | Minor, Lesser, normal and Greater Agility, Cunning, Ferocity, Mongoose |
| Stamina | 4, 8, 12, 16 Stamina | Brute Force |
| Intellect | 4, 8, 12, 16 Intellect | Wisdom, Lesser Intellect, Intellect, Greater Intellect, Cunning, Owl, Elixir of the Sages |
| Spirit | 3, 7, 11, 15 Spirit | All four Spirit elixirs, Elixir of the Sages, Elixir of Sages, Whale |
| Protection | 60, 120, 180, 240 armor | All four Defense elixirs and Phalanx |

Additional overlaps include Phalanx with Fortitude's flat health and Wicked
Regeneration with Mageblood's mana regeneration and Troll's Blood's health
regeneration. Arcane Elixir ranks compete for general spell power. School-specific
power can coexist with general power. The shared crit bonus of the five
stat-and-crit elixirs counts once, and their other stats are evaluated separately.

Arcane Intellect and Arcane Brilliance cover Intellect, Divine Spirit and Prayer
of Spirit cover Spirit, and Power Word and Prayer of Fortitude cover Stamina.
Juju Power covers Strength. Familiar scrolls compete in their own series (+2 Rat,
+6 Frog, +12 Cat), with a separate Intellect bonus that can coexist with the
ordinary Intellect effects. The item export lists them as mage-only.

The table describes the addon's comparison policy using [item effects for build
71619](https://github.com/wowsims/gamedata/blob/4c6da28aee693b8c3eb1a6f3916eb44df4efc38d/items/items.txt),
[priest spells](https://github.com/wowsims/gamedata/blob/4c6da28aee693b8c3eb1a6f3916eb44df4efc38d/spells/priest/discipline.txt),
and [mage spells](https://github.com/wowsims/gamedata/blob/4c6da28aee693b8c3eb1a6f3916eb44df4efc38d/spells/mage/arcane.txt).
WoWSims documents same-stat and class-buff behavior in [EV-0185](https://github.com/wowsims/forever/blob/3081201d834c24aa2f41286b41fc269ab3e1e74c/docs/evidence/EV-0185-elixir-stats-count-only-the-strongest-elixir.md)
and [familiar replacement in EV-0329](https://github.com/wowsims/forever/blob/3081201d834c24aa2f41286b41fc269ab3e1e74c/docs/evidence/EV-0329-mage-familiars-stack-with-intellect-buffs.md).
The [WoWSims ruling](https://github.com/wowsims/forever/blob/3081201d834c24aa2f41286b41fc269ab3e1e74c/docs/rulings/R-0054-elixir-and-scroll-stats-strongest-only.md)
applies a strongest-only rule to all basic stat scrolls. Its earlier Intellect
scroll check reported possible coexistence with elixirs. Armor overlap follows
the shared aura type and effect in the export. The current client needs
verification of each replacement pair, especially Armor, Intellect and combined buffs.

## Bag discovery

Reviewed on 6 November 2026 before implementation. API source evidence is the
retained Forever UI snapshot
[`aff0d8cd53bf4d9ef1c1dd2786b94461a276fb16`](https://github.com/Gethe/wow-ui-source/tree/aff0d8cd53bf4d9ef1c1dd2786b94461a276fb16/Interface/AddOns),
not a capture of the tester's installed build:

- `Blizzard_APIDocumentationGenerated/ItemConstantsDocumentation.lua` defines
  Consumable class 0, Elixir subclass 2 and Scroll subclass 4. The addon uses those
  numeric categories, not English-name pattern matching or Classic item IDs.
- `ItemDocumentation.lua` documents GetItemInfo's minimum level and class/subclass
  results, and GetItemSpell's name. The use-spell ID is deliberately not treated as
  the resulting aura ID.
- `ContainerDocumentation.lua` documents C_Container.GetContainerNumSlots and
  GetContainerItemID. Scan bag 0 through NUM_BAG_SLOTS only. The cached Forever UI
  revision `172a387e3ab8`, `Blizzard_FrameXMLBase/Constants.lua`, assigns
  NUM_BAG_SLOTS from Constants.InventoryConstants.NumBagSlots. No bank bags are scanned.
- `Blizzard_FrameXML/SecureTemplates.lua` passes the secure item action's unit to
  SecureCmdUseItem. The button now explicitly sets unit to `player` for scrolls.
  This supports the intended self-target, but is not evidence of a successful click.

Concrete client-derived examples:

| Item | Forever evidence | Use-spell name evidence |
|---|---|---|
| 2454 Elixir of Minor Strength | [Icy Veins datamined record, build 1.60.1.70532](https://db.icy-veins.com/wow-forever/items/2454): Consumable/Elixir, +4 Strength | Lesser Strength (2367); not a verified resulting aura |
| 954 Scroll of Strength | [ForeverDB client observations](https://foreverdb.net/item/954): Scroll, required level 10, +5 Strength to target | Strength; not a verified resulting aura |

Observed locally: the user carried Elixir of Minor Strength and the old macro did
nothing; the old allowlist excludes it. On 6 November 2026 the owner reported the
local 0.6.0 test now works. Actual aura names, installed build and individual
checklist outcomes were not supplied; see the limited result in VALIDATION.md.

Discovery covers every carried item that the client classifies as an elixir or a
scroll, once its name, required level and use-spell name are readable. It is not a
claim that every database item exists, drops or works in the current client.
Other categories (including flasks, potions, recipes and quest items) are excluded.
Uncached item data is requested once and refreshed on receipt; failed loads need
a reload. Missing APIs or incomplete data are reported when nothing can be queued.

The original 24 items keep their groups and toggles. Groups 7 (Other elixirs)
and 8 (Scrolls) are on by default and discover additional items. Items with
known amounts take part in the comparison above. The fallback uses ascending
item ID and suppresses reuse when the active aura has the same localized
item or use-spell name. This heuristic does not rank unfamiliar items, stacked
or percentage bonuses, or new effects from later game builds. Items such as
the beta-event Endless consumables need separate stacking and availability data.

## Source ledger

The linked database pages reproduce Forever item records. The retrieved 60.tools
pages identify beta builds 1.60.1.70245, 70425 and 70532; the Minor Fortitude page
was retrieved from the current 1.60.1 index. These are snapshots from different
beta builds, not one verified launch dataset. Mageblood uses the ForeverDB
client-extracted record (beta 1.60.1.70009; also corroborated by RaidDex's Forever
1.60.1 record). Higher-level availability remains unverified. No Classic-only
item data is used as proof of a Forever rank.

The [build 71619 item export](https://github.com/wowsims/gamedata/blob/4c6da28aee693b8c3eb1a6f3916eb44df4efc38d/items/items.txt)
records the direct aura effect for all 24 ranked elixirs. It lists Minor Fortitude
as Health (2378), Lesser Defense and Defense as Armor (3220 and 11349), and
Scroll of Protection II as a separate Armor effect (8094). That export also
corrects the older Wisdom record to +3 Intellect and gives both Wisdom and
Lesser Intellect a one-hour duration.

| Group | Item and source | Effect magnitude | Listed required level |
|---|---|---|---|
| Fortitude | [250335 Greater Fortitude](https://www.60.tools/items/250335-elixir-of-greater-fortitude) | 400 health | 55 |
| Fortitude | [250334 Fortitude](https://www.60.tools/items/250334-elixir-of-fortitude) | 200 health | 45 |
| Fortitude | [3825 Lesser Fortitude](https://www.60.tools/items/3825-elixir-of-lesser-fortitude) | 120 health | 25 |
| Fortitude | [2458 Minor Fortitude](https://www.60.tools/items/2458-elixir-of-minor-fortitude) | 27 health | 2 |
| Cleric's | [250333 Greater Cleric's](https://www.60.tools/items/250333-greater-clerics-elixir) | 40 healing | 55 |
| Cleric's | [250332 Cleric's](https://www.60.tools/items/250332-clerics-elixir) | 30 healing | 45 |
| Cleric's | [250331 Lesser Cleric's](https://www.60.tools/items/250331-lesser-clerics-elixir) | 20 healing | 25 |
| Cleric's | [250330 Minor Cleric's](https://www.60.tools/items/250330-minor-clerics-elixir) | 10 healing | 5 |
| Mageblood | [250341 Greater Mageblood](https://www.60.tools/items/250341-greater-mageblood-elixir) | 20 mana/5 s | 55 |
| Mageblood | [20007 Mageblood](https://foreverdb.net/es/item/20007) | 12 mana/5 s | 40 |
| Mageblood | [250340 Lesser Mageblood](https://www.60.tools/items/250340-lesser-mageblood-elixir) | 6 mana/5 s | 25 |
| Mageblood | [250339 Minor Mageblood](https://www.60.tools/items/250339-minor-mageblood-elixir) | 3 mana/5 s | 5 |
| Spirit | [250347 Greater Spirit](https://www.60.tools/items/250347-elixir-of-greater-spirit) | 18 spirit | 55 |
| Spirit | [250346 Spirit](https://www.60.tools/items/250346-elixir-of-spirit) | 10 spirit | 45 |
| Spirit | [250345 Lesser Spirit](https://www.60.tools/items/250345-elixir-of-lesser-spirit) | 6 spirit | 25 |
| Spirit | [250344 Minor Spirit](https://www.60.tools/items/250344-elixir-of-minor-spirit) | 3 spirit | 5 |
| Intellect | [9179 Greater Intellect](https://www.60.tools/items/9179-elixir-of-greater-intellect) | 25 intellect | 37 |
| Intellect | [250354 Intellect](https://www.60.tools/items/250354-elixir-of-intellect) | 10 intellect | 45 |
| Intellect | [250353 Lesser Intellect](https://www.60.tools/items/250353-elixir-of-lesser-intellect) | 6 intellect (1 hour) | 25 |
| Intellect | [3383 Wisdom](https://www.wowhead.com/forever/item=3383/elixir-of-wisdom) | 3 intellect (1 hour) | 10 |
| Defense | [13445 Greater Defense](https://www.60.tools/items/13445-elixir-of-greater-defense) | 450 armor | 43 |
| Defense | [8951 Defense](https://www.60.tools/items/8951-elixir-of-defense) | 250 armor | 29 |
| Defense | [3389 Lesser Defense](https://www.60.tools/items/3389-elixir-of-lesser-defense) | 150 armor | 16 |
| Defense | [5997 Minor Defense](https://www.60.tools/items/5997-elixir-of-minor-defense) | 50 armor | 1 (index) |

## Assumptions and validation limits

Known effects use the direct aura spell IDs. The original ranks also accept
their exact English item names. Discovered items can match their localized item
or use-spell name when a buff ID is unreadable. Name fallback may conflate
ranks when they share an aura name. The Lua harness uses synthetic inventory,
level and aura data; live-client outcomes are tracked in [VALIDATION.md](VALIDATION.md).
