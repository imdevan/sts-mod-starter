#!/usr/bin/env bash
# Rename the template mod (Linux/macOS): ./scripts/rename.sh NewModId
set -euo pipefail
cd "$(dirname "$0")/.."
new="${1:?usage: rename.sh NewModId}"
[[ "$new" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]] || { echo "ModId must be a valid C# identifier" >&2; exit 1; }
old="$(perl -ne 'print $1 and exit if m{<ModId>(.*)</ModId>}' ./*.csproj)"
[[ "$old" == "$new" ]] && { echo "already $new"; exit 0; }

# perl -pi works the same on GNU and BSD/macOS (unlike sed -i).
grep -rlF --exclude-dir=.git --exclude-dir=bin --exclude-dir=obj --exclude-dir=dist --exclude-dir=decompiled "$old" . \
  | while IFS= read -r f; do perl -pi -e "s/\Q$old\E/$new/g" "$f"; done
for ext in csproj json pck; do
  [[ -f "$old.$ext" ]] && mv "$old.$ext" "$new.$ext"
done
rm -rf bin obj dist
echo "Renamed $old -> $new. Now edit name/author/description in $new.json."
