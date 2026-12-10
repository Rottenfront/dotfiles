#!/usr/bin/env bash
set -euo pipefail
prefix="${TFLEX_PREFIX:-$HOME/Games/tflex-cad17}"
launcher="$HOME/.local/bin/tflex17"
backup="$prefix/setup-backups/wpf-rendering"
mkdir -p "$backup"
if [[ ! -f "$backup/avalon.reg" && ! -f "$backup/key-was-absent" ]]; then
    if "$launcher" run reg query 'HKCU\Software\Microsoft\Avalon.Graphics' >/dev/null 2>&1; then
        "$launcher" run reg export 'HKCU\Software\Microsoft\Avalon.Graphics' "$backup/avalon.reg" /y
    else
        touch "$backup/key-was-absent"
    fi
fi
# This affects WPF UI rendering, not the native CAD OpenGL viewport.
"$launcher" run reg add 'HKCU\Software\Microsoft\Avalon.Graphics' /v DisableHWAcceleration /t REG_DWORD /d 1 /f
