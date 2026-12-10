#!/usr/bin/env bash
set -euo pipefail
prefix="${TFLEX_PREFIX:-$HOME/Games/tflex-cad17}"
source_dir="$prefix/setup-sources/netfx40"
if [[ ! -f "$source_dir/UIAutomationCore_amd64.dll" || ! -f "$source_dir/UIAutomationCore_x86.dll" ]]; then
    "${TFLEX_CABEXTRACT:-cabextract}" -q -F 'UIAutomationCore_*.dll' -d "$source_dir" "$source_dir/netfx_Core.mzz"
fi
install -m 644 "$source_dir/UIAutomationCore_amd64.dll" "$prefix/drive_c/windows/system32/uiautomationcore.dll"
install -m 644 "$source_dir/UIAutomationCore_x86.dll" "$prefix/drive_c/windows/syswow64/uiautomationcore.dll"
"$HOME/.local/bin/tflex17" run reg add 'HKCU\Software\Wine\DllOverrides' /v uiautomationcore /t REG_SZ /d native /f
