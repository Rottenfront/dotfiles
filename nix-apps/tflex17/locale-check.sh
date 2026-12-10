#!/usr/bin/env bash
set -euo pipefail
prefix="${TFLEX_PREFIX:-$HOME/Games/tflex-cad17}"
launcher="$HOME/.local/bin/tflex17"
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
install -m 644 "$script_dir/locale-check.cs" "$prefix/drive_c/tflex17-locale-check.cs"
"$launcher" run 'C:\windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe' /nologo "/platform:${TFLEX_TEST_ARCH:-x64}" '/out:C:\tflex17-locale-check.exe' 'C:\tflex17-locale-check.cs' >"$prefix/setup-logs/locale-compile.log" 2>&1
status=0
"$launcher" run 'C:\tflex17-locale-check.exe' >"$prefix/setup-logs/locale-test.log" 2>&1 || status=$?
rg 'ACP=|OEMCP=|SYSTEM_LCID=|USER_LCID=|CULTURE=|DEFAULT_ENCODING=|CP1251_ANSI_MATCH=' "$prefix/setup-logs/locale-test.log" || true
exit "$status"
