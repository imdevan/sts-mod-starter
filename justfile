# Works on Linux, macOS and Windows. Paths to the game are resolved by MSBuild
# (build/Sts2.targets); the recipes here only add OS-specific launch/log helpers.

set windows-shell := ["powershell.exe", "-NoLogo", "-NoProfile", "-Command"]

mod_id   := "StsModStarter"
steam_id := "2868840"
log_file := data_directory() / "SlayTheSpire2" / "logs" / "godot.log"

default:
    @just --list

# Build into dist/<ModId>/
build:
    dotnet build -c Release

# Build and copy into the game's mods/ folder
deploy:
    dotnet build -c Release -p:Deploy=true

# Remove the mod from the game's mods/ folder
undeploy:
    dotnet msbuild -t:Undeploy -nologo -v:m

# Show detected game folder, version, and mods folder
info:
    dotnet msbuild -t:Sts2Info -nologo -v:m

# Decompile the game into ./decompiled for browsing (needs ilspycmd)
decompile:
    dotnet msbuild -t:Decompile -nologo -v:m

# Launch the game through Steam
[linux]
run:
    xdg-open steam://rungameid/{{steam_id}} >/dev/null 2>&1 &

[macos]
run:
    open steam://rungameid/{{steam_id}}

[windows]
run:
    Start-Process steam://rungameid/{{steam_id}}

# Deploy, then launch
dev: deploy run

# Follow the game log, filtered to this mod and mod-loader lines
[unix]
logs:
    tail -n 200 -F "{{log_file}}" | grep --line-buffered -iE "{{mod_id}}|mod|harmony|exception"

[windows]
logs:
    Get-Content -Wait -Tail 200 "{{log_file}}" | Select-String -Pattern "{{mod_id}}|mod|harmony|exception"

# Rename this template: just rename MyMod
[unix]
rename new_id:
    ./scripts/rename.sh "{{new_id}}"

[windows]
rename new_id:
    ./scripts/rename.ps1 "{{new_id}}"

clean:
    dotnet clean -nologo -v:q
    {{ if os_family() == "windows" { "Remove-Item -Recurse -Force -ErrorAction SilentlyContinue bin, obj, dist" } else { "rm -rf bin obj dist" } }}
