set dotenv-load := false

game_dir := env("STS2_DIR", env("HOME") / ".local/share/Steam/steamapps/common/Slay the Spire 2")
data_dir := game_dir / "data_sts2_linuxbsd_x86_64"
mod_id   := `sed -n 's:.*<ModId>\(.*\)</ModId>.*:\1:p' *.csproj | head -1`
log_file := env("HOME") / ".local/share/SlayTheSpire2/logs/godot.log"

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
    rm -rf "{{game_dir}}/mods/{{mod_id}}"

# Launch the game through Steam
run:
    xdg-open steam://rungameid/2868840 >/dev/null 2>&1 &

# Deploy, then launch
dev: deploy run

# Follow the game log, filtered to this mod and mod-loader lines
logs:
    tail -n 200 -F "{{log_file}}" | grep --line-buffered -iE "{{mod_id}}|mod|harmony|exception"

# Decompile the game into ./decompiled for browsing (needs ilspycmd)
decompile:
    DOTNET_ROLL_FORWARD=Major "${HOME}/.dotnet/tools/ilspycmd" -p -o decompiled "{{data_dir}}/sts2.dll"

# Rename this template: just rename MyMod
rename new_id:
    ./scripts/rename.sh "{{new_id}}"

clean:
    rm -rf bin obj dist
