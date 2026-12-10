#!/usr/bin/env bash
set -euo pipefail
prefix="${TFLEX_PREFIX:-$HOME/Games/tflex-cad17}"
components="$prefix/setup-sources/Components"
launcher="$HOME/.local/bin/tflex17"
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
python3 "$script_dir/finalize.py" --license-only
# .NET 4.8 updates the CLR but expects the native OS loader to exist already.
# Restore that loader from Microsoft's .NET 4 redistributable in T-FLEX's bundle.
install -m 644 "$prefix/setup-sources/netfx40/"_003_mscoree_dll_amd64 "$prefix/drive_c/windows/system32/mscoree.dll"
install -m 644 "$prefix/setup-sources/netfx40/"_003_mscoree_dll_x86 "$prefix/drive_c/windows/syswow64/mscoree.dll"
mkdir -p "$prefix/drive_c/Program Files/Common Files/System" "$prefix/drive_c/Program Files (x86)/Common Files/System"
cp -r "$components/Program Files/Common Files/System/." "$prefix/drive_c/Program Files/Common Files/System/"
cp -r "$components/Program Files (x86)/Common Files/System/." "$prefix/drive_c/Program Files (x86)/Common Files/System/"
"$launcher" run reg import "$components/ado-32.reg" /reg:32
"$launcher" run reg import "$components/ado-64.reg" /reg:64
bash "$script_dir/dotnet-registry.sh"
bash "$script_dir/repair-uia.sh"
bash "$script_dir/repair-msxml.sh"
bash "$script_dir/repair-wpf-rendering.sh"
"$launcher" run reg add 'HKCU\Software\Top Systems\T-FLEX CAD 3D 17\Rus\Profiles\[Current]\Options' /v USED_COMMON_3D_IMPORT_MULTIPROCESS /t REG_DWORD /d 0 /f
python3 "$script_dir/finalize.py"
curl -fsS --max-time 5 http://127.0.0.1:1947/ -o "$prefix/setup-logs/license-manager.html"
printf 'Sentinel web interface responds on http://localhost:1947/\n'
