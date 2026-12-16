# sts-mod-starter

Minimal template for **Slay the Spire 2** mods (Godot 4.5 + C# / .NET 9 + Harmony 2.4).

> StS2 is not StS1: there is no ModTheSpire/BaseMod/Java. The game ships its own mod
> loader (`MegaCrit.Sts2.Core.Modding.ModManager`) and Harmony, so a mod is just a
> .NET 9 DLL plus a JSON manifest.

## Requirements

Works on **Windows, macOS and Linux**, against the **public or beta** branch.

| Tool | How |
|---|---|
| .NET 9 SDK | `mise install` (pinned in `mise.toml`), or the installer from dot.net |
| just (optional) | `mise install`, or `winget install Casey.Just` / `brew install just` |
| ilspycmd (optional) | `dotnet tool install -g ilspycmd --version 9.1.0.7988` |
| Slay the Spire 2 | Steam; mods enabled in the in-game settings |

Everything also works with plain `dotnet` if you don't use just (see the justfile for the commands).

### Finding the game

`build/Sts2.targets` locates the install automatically, in this order:

1. `Sts2Dir` property: `Local.props` (copy `Local.props.example`) or `-p:Sts2Dir=...`
2. `STS2_DIR` environment variable
3. Every Steam library listed in `steamapps/libraryfolders.vdf` under the default Steam root:
   - Windows: `%ProgramFiles(x86)%\Steam`
   - macOS: `~/Library/Application Support/Steam`
   - Linux: `~/.local/share/Steam`, `~/.steam/steam`, Flatpak, Snap

`just info` prints what it found:

| | Game DLLs | `mods/` folder (next to the executable) |
|---|---|---|
| Windows | `<game>\data_sts2_windows_*\` | `<game>\mods\` |
| Linux | `<game>/data_sts2_linuxbsd_*/` | `<game>/mods/` |
| macOS | `<game>/<App>.app/Contents/Resources/data_sts2_*/` | `<game>/<App>.app/Contents/MacOS/mods/` |

Game log: `SlayTheSpire2/logs/godot.log` under `%APPDATA%` (Windows), `~/Library/Application Support` (macOS)
or `~/.local/share` (Linux).

## Usage

```sh
just rename MyMod   # once, right after copying the template (rename.sh / rename.ps1)
just info           # show detected game folder, version, mods folder
just build          # -> dist/MyMod/{MyMod.dll, MyMod.json}
just deploy         # build + copy into the game's mods folder
just run            # launch through Steam
just logs           # tail the game log, filtered
just decompile      # decompile sts2.dll into ./decompiled (gitignored) to read game code
just undeploy       # remove from the game's mods folder
```

After launch the log should contain:

```
[INFO] [StsModStarter] loaded; 1 patch class(es) applied, 0 skipped.
[INFO] [StsModStarter] added main menu button 'Starter Mod Added'
```

## Public vs beta branch

Steam installs the branch you pick into the same folder, so you always compile against
whichever one is installed (`just info` shows the version). To keep one DLL working on both:

- **One DLL works on both.** The game redirects a mod's `sts2` reference to the installed
  version, so a mod built on one version loads on another (seen: built on 0.111, ran on 0.115), as long as the
  members it uses still exist.
- **Patches are applied one class at a time** (`ModEntry`). If an update renames a method
  you patch, that patch is skipped with a warning and the rest of the mod still loads.
- **Keep the code that touches the game in non-inlined helper methods wrapped in try/catch**
  (see `MainMenuButtonPatch`). A missing member then throws inside your catch instead of
  crashing the game screen you patched.
- **Look nodes up by type when you can**, and fall back when a node name changes.
- **Set `min_game_version` to the oldest version you support** (the public one). The game
  refuses to load mods whose minimum is newer than the installed version.
- **To test the other branch without switching,** copy its install somewhere and build with
  `-p:Sts2Dir=<copy>`.

## How the game loads mods

Learned from the decompiled `ModManager` (game v0.111–0.115):

- Scans `mods/` next to the executable (recursively) and Steam Workshop folders for `*.json` manifests.
- For a manifest with `"id": "X"`, it loads `X.dll` (if `has_dll`) and `X.pck` (if `has_pck`)
  **from the same folder**. File names must match the id.
- If a class has `[ModInitializer("Method")]`, that static method is called. Otherwise the
  game creates a Harmony instance and calls `PatchAll` for you.
- Init runs before `ModelDb` and localization are built, so register content
  (`ModHelper.AddModelToPool<TPool, TModel>()`) in the initializer.
- `affects_gameplay: true` marks the mod as gameplay-relevant (compared in multiplayer).
- `dependencies` is an array of objects (old string-only form is deprecated).
- Launch with `--nomods` to skip all mods.

## Layout

```
StsModStarter.csproj     ModId and compiler settings
StsModStarter.json       mod manifest (copied next to the DLL)
build/Sts2.targets       locates the game, adds references, stage/deploy/undeploy/decompile/info
Directory.Build.*        imports Local.props and build/Sts2.targets
src/ModEntry.cs          [ModInitializer] entry point, per-class Harmony patching
src/Patches/             example patch: inert "Starter Mod Added" main menu button
scripts/rename.{sh,ps1}  renames the ModId everywhere
```

## Assets / .pck

Localization and Godot resources go in a `.pck` built with **Godot 4.5.1 (.NET)**
exported as a resource pack. Drop `<ModId>.pck` in the repo root and set `"has_pck": true`;
the build stages it automatically. Not needed for code-only mods.

## Useful places in the game code

- `MegaCrit.Sts2.Core.Modding.ModHelper` – content pools, run/combat hook subscriptions
- `MegaCrit.Sts2.Core.Hooks` – game event hooks
- `MegaCrit.Sts2.Core.AutoSlay` – the game's built-in automated play
- Existing Workshop mods (`steamapps/workshop/content/2868840/`) decompile cleanly and are
  good examples; `BaseLib` is a community helper library.
