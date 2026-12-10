#!/usr/bin/env bash
set -euo pipefail
umask 077
prefix="${TFLEX_PREFIX:-$HOME/Games/tflex-cad17}"
sources="$prefix/setup-sources"
archive="${TFLEX_COMPONENTS_ARCHIVE:-$HOME/.cache/tflex17/Prerequisites_T-FLEX_Linux.zip}"
cad="${TFLEX_CAD_ARCHIVE:-$HOME/Downloads/T-FLEX CAD 17.zip}"
docs="${TFLEX_DOCS_ARCHIVE:-$HOME/Downloads/T-FLEX DOCs 17 Client.zip}"
cabextract="${TFLEX_CABEXTRACT:-cabextract}"
for tool in curl python3 7z "$cabextract" umu-run; do
    command -v "$tool" >/dev/null || { printf 'Missing dependency: %s\n' "$tool" >&2; exit 1; }
done
for file in "$cad" "$docs"; do
    [[ -f "$file" ]] || { printf 'Installer archive not found: %s\n' "$file" >&2; exit 1; }
done
mkdir -p "$sources" "$(dirname "$archive")"
if [[ ! -f "$archive" ]]; then
    curl -fL --retry 2 -o "$archive.part" https://tflex.ru/downloads/Prerequisites_T-FLEX_Linux.zip
    mv "$archive.part" "$archive"
fi
expected_hash="${TFLEX_COMPONENTS_SHA256:-8ee2768114b53b880eb9f38e13c24f5053dd023408c7f6b8621827a785b131be}"
actual_hash="$(sha256sum "$archive")"
if [[ "${actual_hash%% *}" != "$expected_hash" ]]; then
    printf 'T-FLEX component archive differs from the tested bundle. Check its version before changing TFLEX_COMPONENTS_SHA256.\n' >&2
    exit 1
fi
python3 - "$sources" "$archive" "$cad" "$docs" <<'PY'
from pathlib import Path
import sys, zipfile
destination = Path(sys.argv[1]).resolve()
for filename in sys.argv[2:]:
    with zipfile.ZipFile(filename) as archive:
        for item in archive.infolist():
            target = destination / item.filename
            if not target.resolve().is_relative_to(destination):
                raise ValueError(f'Unsafe archive path: {item.filename}')
        archive.extractall(destination)
PY
# Keep sources in the home directory: Nix's umu FHS wrapper has a private /tmp.
mkdir -p "$sources/netfx40"
7z e -y "-o$sources/netfx40" "$sources/winetricks/dotnet40/dotNetFx40_Full_x86_x64.exe" netfx_Core.mzz >"$sources/netfx40/extract.log"
"$cabextract" -q -F '_003_mscoree_dll_*' -d "$sources/netfx40" "$sources/netfx40/netfx_Core.mzz"
"$cabextract" -q -F 'UIAutomationCore_*.dll' -d "$sources/netfx40" "$sources/netfx40/netfx_Core.mzz"
printf 'Prepared sources in %s\n' "$sources"
