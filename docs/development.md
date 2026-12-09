# Development

## Tests

The tests run the addon on Lua 5.1, the version WoW uses, against a small fake client (`tests/wow_mock.lua`): a damage meter, a key with its criteria, and group members with their buffs, which each test sets. Secret values are simulated by a wrapper Lua cannot compare or compute with, as the client refuses to. The window is built and refreshed on frames that accept any call: that checks its code runs, with plain and secret values, not how it looks, which is checked in game (README, "Check in game"). They need Python with [lupa](https://pypi.org/project/lupa/) 2.0 or later; Python 3.12 works, and is what CI uses.

```powershell
py install 3.12
py -V:3.12 -m pip install "lupa>=2.0"
py -V:3.12 tests/run.py
```

## Lint and format

The code follows two tools, configured at the root:

- [luacheck](https://github.com/lunarmodules/luacheck), with `.luacheckrc`: Lua 5.1, and every game global the addon reads or writes declared there. A new API call means a new line in `read_globals`; the only globals the addon writes are its saved variables and what the client looks up by name (slash command, addon compartment). Everything else stays local to the addon's files or on its namespace (`local addonName, ns = ...`). luacheck also rejects what Lua 5.1 lets through, such as an unknown escape in a texture path (`"Interface\Minimap"` with single backslashes).
- [StyLua](https://github.com/JohnnyMorganz/StyLua), with `stylua.toml`: 4 spaces, 120 columns, double quotes.

```powershell
luacheck .
stylua .            # formats in place
stylua --check .    # what CI runs
```

On Windows, `winget install JohnnyMorganz.StyLua` installs StyLua; luacheck ships as a standalone `luacheck.exe` in its GitHub releases.

## Continuous integration

`.github/workflows/ci.yml` runs only when a version tag (`v*`) is pushed: luacheck, the StyLua check, then the test suite. Nothing runs on branch pushes or pull requests. Then a Release job packages the addon from `.pkgmeta` with the BigWigsMods packager (nothing uploaded; CurseForge still packages through its webhook) and makes the GitHub release of the tag with the zip, under a fixed name (`releases/latest/download/MythicEssentials.zip`), marked latest. Releases go through CurseForge, below.

## Publishing on CurseForge

`.pkgmeta` describes the package: a `MythicEssentials` folder holding the `.toc`, the files it lists and `Media/`, the same as `install.ps1`. As for the other Essentials, a CurseForge webhook on the GitHub repository packages each tag; the tag name becomes the version (`@project-version@` in the `.toc`), and a tag containing `alpha` or `beta` publishes an alpha or beta.

## Files

| File | Role |
| --- | --- |
| `MythicEssentials.toc` | The addon's description and the files it loads |
| `Core.lua` | Events, saved data, secret values, formatting, `/mye` command, addon compartment |
| `Meter.lua` | The group's damage, from the game's damage meter |
| `Keystone.lua` | The running key: timer, chests, forces, bosses |
| `Consumables.lua` | Who has no flask or no food |
| `UI/Window.lua` | The window and its layout |
| `UI/MinimapButton.lua` | The minimap icon |
| `UI/Options.lua` | The options page, under AddOns in the game's options |
| `Locales.lua`, `Locales/` | Language selection and translations (English is the key and the fallback) |
| `Media/` | Textures: `Icon.tga`, the addon's icon in the addon list and on the minimap |
| `art/` | Source images, left out of the package: `icon.svg` (CC0) and `icon.png`, 512 x 512, also the CurseForge project icon |
| `install.ps1` | Copies the addon into a local WoW install |
| `tests/` | Fake client and tests |
| `docs/` | This documentation |
| `.github/workflows/` | Continuous integration |
| `.luacheckrc`, `stylua.toml` | Lint and format settings |

## The icon

A violet keystone marked with a plus, inside a gold timer ring with two chest marks, drawn for this project and dedicated to the public domain (CC0 1.0), as its source `art/icon.svg` says. `art/icon.png` is that drawing at 512 x 512 on a transparent background, rendered with headless Chrome (`--headless --screenshot --default-background-color=00000000 --window-size=512,512` on a page holding only the image).

The client reads TGA (and BLP) textures, with sides a power of two. After changing `art/icon.png`, rebuild `Media/Icon.tga`, an uncompressed 32-bit TGA of 64 x 64, with Pillow:

```powershell
py -V:3.12 -c "from PIL import Image; Image.open('art/icon.png').convert('RGBA').resize((64, 64), Image.LANCZOS).save('Media/Icon.tga')"
```

Then restart WoW: a texture file new to the addon folder is only found at launch. On CurseForge, upload `art/icon.png` as the project icon.
