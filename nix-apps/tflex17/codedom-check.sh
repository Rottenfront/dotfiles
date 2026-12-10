#!/usr/bin/env bash
set -euo pipefail
prefix="${TFLEX_PREFIX:-$HOME/Games/tflex-cad17}"
launcher="$HOME/.local/bin/tflex17"
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
install -m 644 "$script_dir/codedom-check.cs" "$prefix/drive_c/tflex17-codedom-check.cs"
"$launcher" run 'C:\windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe' /nologo /platform:x64 '/out:C:\tflex17-codedom-check.exe' 'C:\tflex17-codedom-check.cs' >"$prefix/setup-logs/codedom-compile.log" 2>&1
status=0
"$launcher" run 'C:\tflex17-codedom-check.exe' >"$prefix/setup-logs/codedom-test.log" 2>&1 || status=$?
tail -n 25 "$prefix/setup-logs/codedom-test.log"
exit "$status"
