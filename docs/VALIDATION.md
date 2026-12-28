# Assessment and validation

Version 0.6.1 uses Forever aura spell IDs for the 24 ranked elixirs and
corrects the priority of Elixir of Lesser Intellect and Elixir of Wisdom.
See [rank and discovery evidence](ELIXIR_RANKS.md) for the source data,
fallback, and rank selection policy.

On 6 November 2026 the owner reported that the local 0.6.0 test now works and
requested release to CurseForge. **PASS (owner-reported):** basic local use after
the discovery change. No exact build, locale or individual checklist results were
provided; the complete item/aura, scroll-targeting and combat matrix remains
**NOT VERIFIED**.

On 26 December 2026 the owner confirmed that one macro press in 0.6.0
consumed one Minor Fortitude elixir and applied a buff. **PASS:** manual click
and single-item consumption for that test. **FAIL:** Fortitude showed MISSING
and the remaining elixir stayed queued. **PASS (owner-reported):** the 0.6.1
Minor Fortitude retest recognized the active buff and skipped the remaining
elixir. The exact live aura ID, other ranked elixirs and combat behavior remain
**NOT VERIFIED**.

## Overlapping elixirs and scrolls in 0.6.3

The owner reported that the local macro used a weaker elixir before the stronger
scroll that replaced it. The exact item pair and client build were unspecified.
The ranking table uses the [build 71619 records and stacking evidence](ELIXIR_RANKS.md).

**PASS (Lua 5.1 harness)** for selecting the stronger known effect across
categories, skipping downgrades after the active item's last stack is used,
selecting a useful part of a mixed effect, and respecting item data, level,
toggles and combat restrictions. **NOT VERIFIED in-game** for the new selection.
With both Elixir of Minor Strength and Scroll of Strength carried, check that
the scroll queues first, one press uses it on the player, and the weaker item
stays out of the queue after the scroll has left the bag. Repeat with
Lesser Defense and Protection III, then with Greater Intellect and Intellect IV
for the reverse ordering. Check Phalanx against the flat-health and armor
elixirs and test a familiar beside Arcane Intellect on a mage.

## API evidence and limits

For the reported stronger-buff rejection, the Forever 1.60.1.71619
[UI error frame](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_UIErrorsFrame/Mainline/UIErrorsFrame.lua)
reads the error type and localized message from `UI_ERROR_MESSAGE`. The
[buff frame](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_BuffFrame/BuffFrame.lua)
uses `auraInstanceID` to identify individual buffs. The owner observed that the
queue stalls when a stronger buff blocks an item. Exact error text, timing and
the blocking aura were not captured in that report. The fix assumes Forever
delivers the localized `SPELL_FAILED_AURA_BOUNCED` message within one second
of the failed click. The event has no item ID, so the addon associates the error
with the most recent macro attempt while its item is still queued.

**NOT VERIFIED in-game:** With a stronger buff that the addon does not already
recognize and at least two eligible items, press the macro once. After the
client error, check `/fem status` for the next eligible item and verify it needs
its own press. After the blocking aura expires, check that the skipped item
becomes eligible again. Repeat across combat and with a scroll.

The retained Blizzard Forever UI source at commit
[aff0d8cd53bf4d9ef1c1dd2786b94461a276fb16](https://github.com/Gethe/wow-ui-source/tree/aff0d8cd53bf4d9ef1c1dd2786b94461a276fb16/Interface/AddOns)
was inspected on 2 November 2026:

- [SecureTemplates.lua](https://github.com/Gethe/wow-ui-source/blob/aff0d8cd53bf4d9ef1c1dd2786b94461a276fb16/Interface/AddOns/Blizzard_FrameXML/SecureTemplates.lua)
  contains the item action, item attribute parsing and useOnKeyDown handling.
- [SlashCommands.lua](https://github.com/Gethe/wow-ui-source/blob/aff0d8cd53bf4d9ef1c1dd2786b94461a276fb16/Interface/AddOns/Blizzard_ChatFrameBase/Shared/SlashCommands.lua)
  resolves named buttons for /click, checks access constraints and forbidden
  scripted input, then forwards the requested click phase. The engine may still
  reject a click. Source presence is not proof of successful item use.
- [ItemDocumentation.lua](https://github.com/Gethe/wow-ui-source/blob/aff0d8cd53bf4d9ef1c1dd2786b94461a276fb16/Interface/AddOns/Blizzard_APIDocumentationGenerated/ItemDocumentation.lua)
  documents C_Item.GetItemCount with separate bank/reagent/account flags,
  GetItemInfo's fifth result as required level, and GetItemSpell.
- [UnitAuraDocumentation.lua](https://github.com/Gethe/wow-ui-source/blob/aff0d8cd53bf4d9ef1c1dd2786b94461a276fb16/Interface/AddOns/Blizzard_APIDocumentationGenerated/UnitAuraDocumentation.lua)
  documents aura queries and secret-value restrictions. The addon does not read
  auras in combat and stops selection when a required value is unreadable.
- [SecureStateDriver.lua](https://github.com/Gethe/wow-ui-source/blob/aff0d8cd53bf4d9ef1c1dd2786b94461a276fb16/Interface/AddOns/Blizzard_RestrictedAddOnEnvironment/SecureStateDriver.lua)
  and its SecureHandlerStateTemplate support macro-condition-driven attributes.
  State changes run on the client's next driver update, not synchronously inside
  this addon's event handler. Keep the macro's /stopmacro [combat] guard and test
  transitions; do not assume a zero-latency driver.
- A [client-generated API capture](https://github.com/Atraeau/WoW-Addons/blob/main/docs/api/README.md)
  identifies build 70170 / interface 16001. The installed client and Blizzard's
  version feed both reported build 71619 on 25 December. The addon-facing item,
  container, aura and secure-click source files were identical between the
  retained snapshot and [build 71619](https://github.com/Gethe/wow-ui-source/commit/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac).

The existing secure button architecture is retained. A fixed secure state driver
only enables/disables its prepared action for combat. Insecure code never calls
item-use functions or updates protected attributes during combat. pcall contains
ordinary API failures; it does not grant access to protected data or actions.
The invisible button is alpha-zero and off-screen, not explicitly hidden.
The owner verified one macro-triggered click for Minor Fortitude in 0.6.0.
Other items and click configurations remain **NOT VERIFIED**.

## Item and aura assumptions

The maintained [rank ledger](ELIXIR_RANKS.md) records all supported items and their
Forever sources. Required levels come from client item data. Each group's original
item ID remains its saved setting key.

Ranked aura recognition uses the direct aura spell IDs listed in the Forever
1.60.1.71619 item export and keeps the original English item labels as a fallback.
The [current Blizzard buff frame](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_BuffFrame/BuffFrame.lua)
reads `auraData.spellId`. Discovered items assume the client's item or use-spell
names. Within the six ranked groups, equal/stronger recognized effects
prevent downgrades; a stronger carried rank may be offered as a manual upgrade.
New categories use ascending item ID, not inferred strength, and any matching aura
blocks reuse. Cross-category stacking and buff replacement remain unverified.
Disable a group if `/fem buffs` misidentifies its active effect or its replacement
behavior is unverified.

## Automated validation

Version 0.6.2 uses a versioned filename in the CurseForge upload. The
publication tests verify the filename sent for Alpha, Beta and Release while
checking the uploaded ZIP bytes and metadata.

Run from the repository root:

```text
python scripts/validate.py
python scripts/validate.py --tag v0.6.2
python -m unittest discover -s tests -p "test_*.py"
```

Use Lua 5.1 on PATH (CI installs lua5.1). Windows can instead install the optional
development dependency with `python -m pip install lupa==2.8`; the runner
explicitly loads lupa.lua51. Nothing is bundled with the addon.

The Lua harness covers missing/present buffs and items, priorities, level changes,
fixed-order toggles, bag/aura events, combat, secure attribute updates, startup,
per-character persistence/migration, ignored legacy configuration, invalid/missing
APIs, secret-value rejection, item-cache completion and event coalescing. The
ranked regressions cover repeat-use suppression, Armor auras with the same name
and different IDs, and the corrected Intellect priority.
Discovery tests include the reported Minor Strength regression, arbitrary new IDs
in both categories, unrelated-category exclusion, player targeting, localized
use-spell-name matching, duplicate stacks, bank exclusion, cache failures, stable
ordering and preservation of old choices. They test assumptions with synthetic
data; they do not establish actual item classification or aura identity in-game.
Secure state snippets are executed in a mock, not a real protected environment.
Python validates exact TOC entries, metadata, tag/version agreement and actual ZIP
members/bytes. The package is an allowlist with one ForeverElixirManager/ root;
LICENSE is included to satisfy MIT redistribution requirements.

GitHub Actions reports current results on each pull request. Do not execute
release/upload workflows merely to test publication. Passing automated tests does
not verify real secure clicks, combat transitions, item/aura data, stacking or taint.

## Optional wowlua tests

The supplementary suite uses [wowlua v0.13.8](https://github.com/DomenikIrrgang/wowlua/releases/tag/v0.13.8)
and Blizzard UI to test startup, commands, bag refresh, combat transitions and
frame scheduling. It remains outside required CI and the distributed addon.
The reviewed Windows x86_64 ZIP has SHA-256
`a150e84df47d15e3878624cd3137afa20f15165aff4d3e07f6ce604208e22ec4`.

Run with that binary installed outside the repository:

```text
python scripts/probe_wowlua.py --binary /path/to/wowlua
```

The runner requires exactly 0.13.8, creates a disposable addon copy, enables the
Blizzard UI and runs `tests/wowlua/*.test.wowlua`. UI data is cached under ignored
`dist/wowlua-cache`; later runs can add `--offline`. Tests use separate emulator
worlds and the runner returns the failing exit status.

Use `mock.nextFrame()` for frame-driven behavior. `mock.advanceTime()` advances
timers without running `OnUpdate`, which the addon's refresh and the Blizzard
state driver require. See the pinned [clock implementation](https://github.com/DomenikIrrgang/wowlua/blob/v0.13.8/crates/wowlua-engine/src/clock.rs)
and [testing guide](https://github.com/DomenikIrrgang/wowlua/blob/v0.13.8/docs/guide/testing.md).
The reviewed UI source revision is `172a387e3ab8`. Emulator results cannot certify
secure execution or real item/aura data; use the client checklist below.

## In-game checklist - all NOT VERIFIED until a tester records results

Record date, locale, exact GetBuildInfo() output and PASS / FAIL for each step.
Use a clean addon profile first, then repeat relevant checks with normal addons.

1. Confirm interface 16001 matches the intended Forever build and the addon loads.
2. Login, reload, relog and change characters. Verify settings persist independently.
   Check legacy disabled entries migrate without changing the account table.
   Upgrade from 0.3.0: toggles persist, while old priorities, mappings and blockers
   are ignored and remain stored for rollback.
3. Confirm item IDs, localized names, required levels and durations for the listed
   ranks in all six groups using the actual client. Record evidence in the ledger.
4. Manually use each item from a normal bag/action-bar slot in a controlled test.
   Compare `/fem buffs` before and after with the actual player buffs. Record
   the aura name and spell ID. Disable a group if its active buff stays MISSING.
5. Test equal effects, higher ranks, relevant class buffs and other elixirs.
   Record which replace, coexist or reject. Verify recognized equal/stronger ranks
   prevent downgrades and weaker ranks allow manual upgrades. Disable groups with
   unwanted replacement behavior or mismatched aura names.
6. With a missing tracked effect and an available item, test the documented macro.
   Test ActionButtonUseKeyDown both enabled and disabled, repeated presses,
   modifiers and key holds. Exactly one manual activation may attempt one use.
7. Confirm the alpha-zero/off-screen button accepts the authorized click. If the
   engine rejects it, stop; use the normal item action bar pending an approved
   architecture decision. Do not try alternative protected execution tricks.
8. Move/split/sell/delete the queued stack, bank it, buy another stack and consume
   the last item. Confirm ID-based targeting and prompt clearing/refreshing.
9. Gain/lose a buff, level up, zone and encounter an uncached item. Confirm refresh.
10. Enter combat with a queued item, then change bags/buffs. Verify the secure state
    driver removes the action type, the macro does nothing, and configuration and
    aura inspection pause. After combat, verify the freshly eligible item.
    Also test /reload while already in combat.
11. Check Lua errors, taint logs and blocked-action messages. Record exact errors
    without committing personal logs. Confirm no automatic consumption, chat
    flooding or persistent OnUpdate handler.
12. Install the produced ZIP in a clean AddOns directory and test rollback.
13. Carry Elixir of Minor Strength: verify `/fem list` discovers it and `/fem status`
    queues it when eligible. Use it once; `/fem buffs` must then report ACTIVE and
    the queue must move on. Record the actual aura name if it does not.
14. Repeat with each carried elixir/scroll category, especially a stat scroll while
    another friendly or hostile unit is targeted. The scroll must buff the player.
    Test category toggles 7/8, multiple ranks and other buffs. Compare the aura IDs
    and actual effects with the documented overlap table. Verify potions,
    flasks, recipes and quest scrolls outside these categories are not queued.

Until these pass, the addon remains experimental. CI cannot certify item data,
stacking, engine timing, secret restrictions or secure execution.
