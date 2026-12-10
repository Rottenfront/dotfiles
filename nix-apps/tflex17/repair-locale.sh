#!/usr/bin/env bash
set -euo pipefail
# Close CAD and DOCs first: the final step stops only this prefix's wineserver.
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
bash "$script_dir/prepare-locale.sh"
prefix="${TFLEX_PREFIX:-$HOME/Games/tflex-cad17}"
proton="${TFLEX_PROTON_PATH:-$HOME/.steam/steam/compatibilitytools.d/GE-Proton11-17-x86_64}"
launcher="$HOME/.local/bin/tflex17"
backup="$prefix/setup-backups/locale"
mkdir -p "$backup"
if [[ ! -f "$backup/nls.reg" ]]; then
    "$launcher" run reg export 'HKLM\SYSTEM\CurrentControlSet\Control\Nls' "$backup/nls.reg" /y
    "$launcher" run reg export 'HKCU\Control Panel\International' "$backup/international.reg" /y
fi
for setting in 'ACP 1251' 'OEMCP 866' 'MACCP 10007'; do
    read -r name value <<<"$setting"
    "$launcher" run reg add 'HKLM\SYSTEM\CurrentControlSet\Control\Nls\CodePage' /v "$name" /t REG_SZ /d "$value" /f
done
for name in Default InstallLanguage; do
    "$launcher" run reg add 'HKLM\SYSTEM\CurrentControlSet\Control\Nls\Language' /v "$name" /t REG_SZ /d 0419 /f
done
"$launcher" run reg add 'HKLM\SYSTEM\CurrentControlSet\Control\Nls\Locale' /ve /t REG_SZ /d 00000419 /f
"$launcher" run reg add 'HKCU\Control Panel\International' /v Locale /t REG_SZ /d 00000419 /f
"$launcher" run reg add 'HKCU\Control Panel\International' /v LocaleName /t REG_SZ /d ru-RU /f
status=0
steam-run env WINEPREFIX="$prefix" "$proton/files/bin/wineserver" -k || status=$?
# wineserver -k returns 1 when the last Wine process already exited.
if (( status > 1 )); then exit "$status"; fi
printf 'Russian system locale configured. Original values: %s\n' "$backup"
