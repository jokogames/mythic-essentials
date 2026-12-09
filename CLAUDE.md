# CLAUDE.md

Memory of the Mythic Essentials repository (`https://github.com/jokogames/mythic-essentials`): project context, standing rules and current status. The
global rules are in `~/.claude/CLAUDE.md` (versioned in `primo-ideas/claude/CLAUDE.md`); technical
documentation is in `docs/` (index: `docs/README.md`).

## What it is

Mythic Essentials, a World of Warcraft addon (Retail, 12.1.5), the third of the Essentials after Trading
Essentials (`../trading-essentials`) and World Quest Essentials (`../world-quest-essentials`): a small
Mythic+ window with the group's DPS (class-coloured bars, names only on hover), the key timer and
progress in the spirit of WarpDeplete but smaller, and the number of players without flask or food
(who, on hover; nothing shown when everyone is ready).

## Layout

The addon is at the repository root (`MythicEssentials.toc`, the `.lua` files it lists, `UI/`,
`Locales/`, `Media/`); `install.ps1` copies only those into a local WoW install. `tests/` holds the test
suite (Lua 5.1 through lupa, against a small fake client). `art/` holds the icon sources.

## Build, test, release

```powershell
py -V:3.12 -m pip install "lupa>=2.0"
py -V:3.12 tests/run.py
luacheck .                           # .luacheckrc declares the game globals used
stylua .                             # stylua.toml; CI runs stylua --check .
.\install.ps1                        # then /reload in game
```

CI (`.github/workflows/ci.yml`, on version tags `v*` only) runs luacheck, the StyLua check and the tests,
then makes the GitHub release of the tag with the packaged zip (marked latest);
it deploys nothing. Pushing a tag
releases on CurseForge (webhook): the user pushes, not Claude.

## Decisions

- 2026-11-25: v1.0.0 shows DPS only (no healing, no other meters). The damage comes from the game's
  damage meter (`C_DamageMeter`, Overall session), the only source since Midnight; its values are secret
  in combat (docs/architecture.md).
- 2026-11-25: consumables are flask and food, recognised by buff name in the client's language (and the
  "Well Fed" icon), not by spell IDs, and checked out of combat only.
- 2026-11-25: the icon is a violet keystone with a plus inside a gold timer ring, drawn for the project and
  dedicated to CC0 (`art/icon.svg`); `Media/Icon.tga` is built from it and is also the minimap icon.
  `art/icon.png` is the CurseForge project icon.
- 2026-12-01: options in the game's options, AddOns tab (`UI/Options.lua`, a canvas like Trading
  Essentials's). Bars are flat (no texture shading); DPS bars in class colours by default, or all in one
  bar colour chosen in the options, which also colours the forces bar. The consumables line shows only in
  heroic and harder (heroic, mythic, Mythic+, heroic/mythic raids), everywhere with an option. The
  minimap icon's right click opens the options (it locked the window in v1.0.0).
- 2026-11-25: history: the first commit, "Initial commit" (the `LICENSE` file alone), is the user's own and
  stays so; everything after it is Claude's, without trailer.

## Working rules

- **Language:** everything in the repository is in English, except translations (`Locales/`). Talk to
  the user in French.
- The logic is tested outside the game; what only the client can show is checked in game by the user
  (README, "Check in game").

## Status

- 2026-11-25: v1.0.0 released (tag pushed by the user). The CurseForge summary and description are in
  `docs/curseforge.md`.
- 2026-12-01: v1.1.0: options page, flat configurable bars, consumables only in heroic and harder. Tests
  green, not yet seen in game. `main` pushed; the tag `v1.1.0` is local, for the user to push.
- Unverified in game, to watch first: the `C_DamageMeter` field and enum names (taken from community
  documentation), the forces' `quantityString` format, and the flask buff names of Midnight.
- 2026-12-08: the repository is now `jokogames/mythic-essentials`. luacheck (`.luacheckrc`, no warning)
  and StyLua (`stylua.toml`, whole code base formatted) set up as in Trading Essentials, both checked in
  CI before the tests; LF line endings (`.gitattributes`). The debug global `MythicEssentials` is gone
  (`/dump MythicEssentialsDB...` instead). `docs/` restored from the old history (dropped by the history
  rewrite). LuaLS annotations are still missing.
- 2026-12-08: `install.ps1` finds WoW through the registry (the Battle.net uninstall entry's
  `InstallLocation`) when `-WowPath` is not given, as in trading-essentials.
