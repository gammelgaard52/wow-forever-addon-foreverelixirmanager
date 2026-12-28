# ForeverElixirManager

**One macro for your next missing elixir or scroll in World of Warcraft: Forever.**

![ForeverElixirManager artwork](assets/logo.jpg)

The addon finds eligible elixirs and scrolls in your bags and compares the
strength of overlapping buffs. For example, Scroll of Strength (+5) goes
ahead of Elixir of Minor Strength (+4), and the scroll's active buff keeps the
elixir out of the queue. Press your macro to use the next item on yourself.
Nothing is consumed automatically, and selection pauses in combat.

**Version 0.6.3**, targeting Forever interface **16001**.
See [validation and limitations](docs/VALIDATION.md) for live test results.

## Installation and macro

Download an approved [GitHub release](../../releases) and extract its
`ForeverElixirManager` folder into your Forever client's `Interface/AddOns/`.
The folder should contain the `.toc`, `.lua` and `LICENSE` files. For development,
copy the two files from this repository's `ForeverElixirManager` folder.

Create a macro, place it on your action bar and bind a key:

```text
#showtooltip
/stopmacro [combat]
/click ForeverElixirSecureBtn LeftButton 0
```

No aura-ID setup is needed. Outside combat, `/fem status` shows the next item;
press the macro once to attempt one use. The macro has no dynamic item tooltip.
If the client reports a stronger active buff after a press, the addon skips
that item. A rejected single-effect item also rules out weaker and equal
bonuses of that effect. The addon queues the next
eligible item for your next press. Skipped items can be selected again when
one of the buffs present at the failed attempt ends. Entering the world again
or reloading also resets the skips. If the macro click itself fails, use the
normal item action bar.

For a locally built package, extract `dist/ForeverElixirManager-0.6.3.zip` into
`Interface/AddOns/`, replacing the previous addon folder while the client is closed.
With Elixir of Minor Strength and Scroll of Strength in your bags and no
active Strength buff, run `/fem status` outside combat. It should queue the
scroll. Target another unit and press the macro once. The scroll should buff
your character. Check `/fem buffs` and `/fem status` to confirm that the
remaining elixir stays out of the queue. If the result differs, report the exact
status/buffs output, both item names and your client build.

## Commands

| Command | Effect |
|---|---|
| `/fem` | Refresh and show help |
| `/fem list` | Show eight group choices and discovered bag items (cached in combat) |
| `/fem enable N` / `/fem disable N` | Turn effect group N on or off, including all ranks |
| `/fem buffs` | Show tracked buffs as active or missing |
| `/fem status` | Show the next item or an unavailable-data diagnostic |

The fixed group order is: **1** Fortitude, **2** Cleric's,
**3** Mageblood, **4** Spirit, **5** Intellect, **6** Defense,
**7** Other elixirs, **8** Scrolls.
For example, `/fem disable 2` skips every Cleric's rank. Choices are saved per
character; configuration changes are unavailable in combat. Existing disabled
choices also disable higher ranks when upgrading from 0.4.0.

Known effects use the bonus amount across all enabled groups, including the
four ranks of each basic stat scroll. An active effect of equal or greater
strength covers that stat even after its item leaves your bags. A combination
elixir can still be useful if it supplies the best bonus for another stat.
The addon waits for carried items with a stronger known effect while their
item data loads. Over-level items and failed loads allow fallback.

Groups 7 and 8 are enabled by default, including on upgrades. They discover
items the client classifies as Consumable/Elixir or Consumable/Scroll with
readable item data and a use-spell name. Items from groups 1 through 6 keep
their existing on/off choices. Use `/fem disable 7` or `/fem disable 8` to
skip the corresponding category.

## Limitations and upgrades

Unmapped items use ascending item ID and an exact item or use-spell name to
check whether their buff is already active. Percentage effects, buffs with
charges or stacking ranks, and unfamiliar items need separate evidence for
strength comparisons. `/fem buffs` shows the aura ID or assumed aura name.
See the [overlap rules and evidence](docs/ELIXIR_RANKS.md).

Flasks, potions, recipes, enchantments and quest items in other client categories
are excluded, even if their names contain "elixir" or "scroll". Discovery covers
the backpack and equipped bags. Missing item/use-spell data or insufficient level
prevents selection. Cooldowns and other restrictions remain the client's
responsibility. After an item-data load failure, reload once data is available.

Upgrading from 0.3.0 or 0.4.0 keeps on/off choices. Custom priorities, aura mappings and
blockers are no longer used; their saved data is retained for rollback. Older
account-wide on/off choices are copied on first use for each character.

## Development

Run `python scripts/validate.py` and
`python -m unittest discover -s tests -p "test_*.py"`.
See [release notes](CHANGELOG.md), [validation](docs/VALIDATION.md) and
[repository instructions](AGENTS.md). CI tests the Lua logic and installation ZIP;
it cannot verify actual secure clicks or client behavior.

To release a prepared version, run **Release addon (Alpha, Beta or Release)**
manually on `main`, select the type and click **Run workflow** to approve publication. The workflow
uses the version prepared by the agent, validates, creates the tag and GitHub
release, and uploads to CurseForge for automatic publication after moderation.
Alpha/Beta are GitHub prereleases; Release is stable. See
[publishing setup and recovery](docs/CURSEFORGE.md#release-a-prepared-version).
This is the only publication workflow. **Validate addon** runs automatically on
PRs and main; **Monitor Forever versions** performs compatibility checks.
Changes visible outside GitHub count toward the addon version and release notes,
including the installation package and CurseForge display names, notes, links and
metadata in administration or on the public project page. GitHub-only changes,
such as workflow updates, tests and repository documentation, do not bump the version.
The [repository instructions](AGENTS.md) define the version policy.

PR checks include a blocking **release-policy** check against the agent's
`release-plan.json` decision, plus an advisory **Addon version assessment** in the Actions
job summary. GitHub-only changes keep the current version. Addon and publication
changes get a proposal; packaging changes also require ZIP review. Nothing is written
or released by this check. Locally: `python scripts/version_plan.py --base origin/main`.
Use `--bump minor` or `--bump major` when reviewing features or breaking changes.

For reviewed release preparation, `scripts/prepare_release.py` can update the TOC
and prepend supplied release notes and record the semantic decision on a clean
branch. It compares against the latest release tag, defaults to a preview, and
never commits, tags or uploads.
GitHub-only changes do not write a new version. See the
[preparation commands](docs/CURSEFORGE.md#agent-release-preparation).

An optional [wowlua test suite](docs/VALIDATION.md#optional-wowlua-tests)
checks startup, commands, bag refresh and combat transitions against Blizzard UI.
It is separate from required CI and cannot establish live-client compatibility.

## Forever version monitoring

**Monitor Forever versions** checks CurseForge's configured
Forever category every six hours. A newer, untracked game version triggers tests,
a rebuild of the existing addon version and a compatibility-review issue with the
result. The ZIP is a temporary Actions artifact, not a release. Addon version,
Interface and publication settings remain unchanged.

Run the workflow manually on main for a check; issue creation is off by default
for manual runs. See [monitor operation and limitations](docs/CURSEFORGE.md#forever-version-monitor).

## Rollback

Exit the game and back up this addon's account and per-character SavedVariables
files under `WTF`. Replace only `Interface/AddOns/ForeverElixirManager` with the
previous release, restoring this addon's saved files if needed. Version 0.2.0 uses
the preserved account-wide choices. To stop using the addon, disable it in the
AddOns menu. Do not delete the whole `WTF` directory.

## License

Copyright © 2026 Martin Gammelgård Rasmussen. **[MIT License](LICENSE)**,
including original repository artwork. World of Warcraft and Blizzard are
trademarks of their respective owners. Not affiliated with Blizzard Entertainment.
