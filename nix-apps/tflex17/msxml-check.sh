#!/usr/bin/env bash
set -euo pipefail
prefix="${TFLEX_PREFIX:-$HOME/Games/tflex-cad17}"
launcher="$HOME/.local/bin/tflex17"
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
install -m 644 "$script_dir/msxml-check.cs" "$prefix/drive_c/tflex17-msxml-check.cs"
"$launcher" run 'C:\windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe' /nologo "/platform:${TFLEX_TEST_ARCH:-x64}" '/out:C:\tflex17-msxml-check.exe' 'C:\tflex17-msxml-check.cs' >"$prefix/setup-logs/msxml-compile.log" 2>&1
status=0
"$launcher" run 'C:\tflex17-msxml-check.exe' >"$prefix/setup-logs/msxml-test.log" 2>&1 || status=$?
rg 'MSXML_|Exception' "$prefix/setup-logs/msxml-test.log" || true
exit "$status"
