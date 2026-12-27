# LootAdvisor development

## Current status

**0.1.7 on main** targets WoW Forever interface 16001. Recommendations only.
The latest change adds independent Common and Poor exclusions, both off by
default. This handoff changes documentation and test tooling only.

**Verified** on Windows with Lua 5.1 via Lupa 2.6: syntax, core, providers,
bag lifecycle/native arrow reuse and the local ZIP smoke test passed.
Earlier client feedback confirmed V/A and Pawn protection in Combined Backpack.
Mocks cannot establish client timing, rendering or freedom from taint.

### Outstanding issues and next action

No confirmed open regression. Live verification remains outstanding.

1. **Next** test white and grey equippable items alongside a green control.
   Toggle each filter separately and together in /la. Check immediate refresh,
   /la status and persistence after /reload on existing and new characters.
2. Cold-open stock bags with Pawn 2.14.12 and PawnSpecIcons 0.2.3+.
   Check latency, pending slots and a two-handed upgrade against a one-hand
   weapon plus shield. Toggle /psi weapons and change equipment/spec.
3. Check separate reagent bag contents with equipment-only off, container
   and profession tool exclusions, manual ignores and bound versus tradeable
   copies. Verify D/S, tooltip isolation, click/drag and combat recovery.
   Capture settings, /la status, item link, screenshot and errors for failures.

### Deferred improvements

Custom bag support, per-item enchanting skill checks and auction sale risk
remain out of scope. The +0.5 dust/essence estimate is empirical. Revisit
with new measurements before changing the model.

### Resolved historical issues

Carried reagent bag omission (0.1.1), missing companion cross-weapon
protection (0.1.4) and storage item recommendations (0.1.5) have code fixes.
0.1.6 reduces duplicate Pawn queries on the verified configuration.
Keep live confirmation separate from implementation history.

## Working map

Read [AGENTS.md](AGENTS.md) for change and release rules. Core.lua owns
defaults and pricing, Providers.lua handles binding and optional integrations,
Settings.lua owns commands and preferences, and Bags.lua handles stock slots,
deferred scans, caching and overlays. Preserve exact link and binding checks,
bounded retries and suppression while upgrade protection is pending.
See [release notes](CHANGELOG.md) for changes and the
[frozen 0.1.0-0.1.7 notes](docs/DEVELOPMENT-HISTORY.md) for historical
research and client checklists. Older dependency assumptions there are dated.

## Windows regression tests

Use PowerShell from the repository root and 64-bit CPython 3.13 with pip.
For a different install location replace the first path with the full
python.exe path. One-time setup needs PyPI or a cached wheel.

~~~powershell
$python = "$HOME\AppData\Local\Programs\Python\Python313\python.exe"
$venv = Join-Path $HOME 'AppData\Local\LootAdvisor-tests-py313'
& $python -m venv $venv
& "$venv\Scripts\python.exe" -m pip install --only-binary=:all: lupa==2.6
~~~

Run in any new session with the existing environment.

~~~powershell
$venv = Join-Path $HOME 'AppData\Local\LootAdvisor-tests-py313'
& "$venv\Scripts\python.exe" tests/run_windows.py
if ($LASTEXITCODE) { throw 'LootAdvisor validation failed' }
~~~

The runner reads the [push and PR workflow](.github/workflows/test.yml),
checks coverage against tests/*.lua and runs each script in order in a fresh
lupa.lua51 state. Expect syntax, core, provider and bag passes plus the
package check and exit code 0. CI uses Ubuntu lua5.1 and runs only the four
Lua scripts. The older tests/run.py helper requires system liblua5.4 and
explicit script paths. Use the 5.1 suite for regression decisions.

## Packaging

There is no automated release job. For a manual distribution ZIP, put
LootAdvisor.toc, the Lua files in TOC order (Core, Providers, Settings,
Bags) and LICENSE directly under one LootAdvisor/ folder. Exclude tests,
docs, saved data and third-party addons. The Windows runner checks the TOC,
Core and latest changelog versions, compares module names with root Lua files
and reads back this payload byte-for-byte from an in-memory ZIP. It leaves
no release artifact. Check load order and installation in the client.
