# sts-mod-starter

Minimal template for **Slay the Spire 2** mods (Godot 4.5 + C# / .NET 9 + Harmony 2.4).

> StS2 is not StS1: there is no ModTheSpire/BaseMod/Java. The game ships its own mod
> loader (`MegaCrit.Sts2.Core.Modding.ModManager`) and Harmony, so a mod is just a
> .NET 9 DLL plus a JSON manifest.

## Requirements

| Tool | How |
|---|---|
| .NET 9 SDK | `mise install` (pinned in `mise.toml`) |
| just | `mise install` |
| ilspycmd (optional, for `just decompile`) | `dotnet tool install -g ilspycmd --version 9.1.0.7988` |
| Slay the Spire 2 | Steam; mods enabled in the in-game settings |

The game path defaults to `~/.local/share/Steam/steamapps/common/Slay the Spire 2`.
Override it by copying `Local.props.example` to `Local.props` (and `STS2_DIR` for the justfile).

## Usage

```sh
just rename MyMod   # once, right after copying the template
just build          # -> dist/MyMod/{MyMod.dll, MyMod.json}
just deploy         # build + copy into <game>/mods/MyMod/
just run            # launch through Steam
just logs           # tail the game log, filtered
just decompile      # decompile sts2.dll into ./decompiled (gitignored) to read game code
just undeploy       # remove from the game's mods folder
```

After launch, check `~/.local/share/SlayTheSpire2/logs/godot.log` for:

```
[INFO] [StsModStarter] loaded; 1 method(s) patched.
[INFO] [StsModStarter] added main menu button 'starter mod added'
```

## How the game loads mods

Learned from the decompiled `ModManager` (game v0.111.1):

- Scans `<game>/mods/` (recursively) and Steam Workshop folders for `*.json` manifests.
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
StsModStarter.csproj   ModId, game references (not copied), stage/deploy targets
StsModStarter.json     mod manifest (copied next to the DLL)
Directory.Build.props  Sts2Dir / Sts2DataDir / Sts2ModsDir defaults
src/ModEntry.cs        [ModInitializer] entry point, Harmony.PatchAll
src/Patches/           example Harmony patch: inert "starter mod added" main menu button
scripts/rename.sh      renames the ModId everywhere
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
