#!/usr/bin/env bash
set -euo pipefail
export TFLEX_PREFIX="${TFLEX_PREFIX:-$HOME/Games/tflex-cad17}"
launcher="$HOME/.local/bin/tflex17"
proton="${TFLEX_PROTON_PATH:-$HOME/.steam/steam/compatibilitytools.d/GE-Proton11-17-x86_64}"
backup="$TFLEX_PREFIX/setup-backups/msxml"
mkdir -p "$backup"
if [[ ! -f "$backup/dlloverrides.reg" ]]; then
    "$launcher" run reg export 'HKCU\Software\Wine\DllOverrides' "$backup/dlloverrides.reg" /y
fi
python3 - <<'PY'
from pathlib import Path
import os, shutil, json
prefix=Path(os.environ['TFLEX_PREFIX'])
source=prefix/'setup-sources/Components/Windows/System32'
target=prefix/'drive_c/windows/system32'
backup=prefix/'setup-backups/msxml'
metadata={}
# The Windows 7 MSXML6 from this bundle fails its initialization under this
# Proton build. Undo an earlier trial before installing MSXML6 SP2 below.
six=target/'msxml6.dll'
if (backup/'msxml6.dll').exists() and six.exists() and six.read_bytes()==(source/'msxml6.dll').read_bytes():
    staged=six.with_name('msxml6.dll.tflex-restore')
    shutil.copyfile(backup/'msxml6.dll',staged)
    staged.chmod(0o644)
    staged.replace(six)
for name in ['msxml3.dll', 'msxml3r.dll']:
    src=source/name
    dst=target/name
    if not src.exists():
        if name == 'msxml3r.dll':
            continue
        raise FileNotFoundError(src)
    if dst.exists() and not (backup/name).exists():
        shutil.copy2(dst, backup/name)
    metadata[name]={'symlink':str(dst.readlink()) if dst.is_symlink() else None}
    staged=dst.with_name(name+'.tflex-native')
    shutil.copyfile(src, staged)
    staged.chmod(0o644)
    staged.replace(dst) # Replace the link, never write into the Proton runner.
if not (backup/'originals.json').exists():
    (backup/'originals.json').write_text(json.dumps(metadata,indent=2))
PY
for dll in msxml3; do
    "$launcher" run reg add 'HKCU\Software\Wine\DllOverrides' /v "$dll" /t REG_SZ /d native,builtin /f
    "$launcher" run 'C:\windows\system32\regsvr32.exe' /s "C:\\windows\\system32\\$dll.dll"
done
# Wine's builtin MSXML6 forwards its factory to MSXML3. Once MSXML3 is native,
# use the compatible MSXML6 SP2 redistributable selected by Winetricks as well.
chmod u+x "$proton/protonfixes/winetricks" "$proton"/protonfixes/files/bin/*
env WINETRICKS_CACHE="$TFLEX_PREFIX/setup-cache" UMU_LOG=1 "$launcher" run winetricks msxml6
"$launcher" run 'C:\windows\system32\regsvr32.exe' /s 'C:\windows\system32\msxml6.dll'
printf 'Native MSXML3 and MSXML6 SP2 installed. Previous DLLs and overrides are in %s\n' "$backup"
