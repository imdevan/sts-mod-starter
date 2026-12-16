#!/usr/bin/env bash
# Rename the template mod: ./scripts/rename.sh NewModId
set -euo pipefail
cd "$(dirname "$0")/.."
new="${1:?usage: rename.sh NewModId}"
[[ "$new" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]] || { echo "ModId must be a valid C# identifier" >&2; exit 1; }
old="$(sed -n 's:.*<ModId>\(.*\)</ModId>.*:\1:p' ./*.csproj | head -1)"
[[ "$old" == "$new" ]] && { echo "already $new"; exit 0; }

grep -rlF --exclude-dir={.git,bin,obj,dist,decompiled} "$old" . | xargs sed -i "s/$old/$new/g"
for ext in csproj json pck; do
  [[ -f "$old.$ext" ]] && mv "$old.$ext" "$new.$ext"
done
rm -rf bin obj dist
echo "Renamed $old -> $new. Now edit name/author/description in $new.json."
