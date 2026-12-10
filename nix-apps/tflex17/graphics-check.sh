#!/usr/bin/env bash
set -euo pipefail
prefix="${TFLEX_PREFIX:-$HOME/Games/tflex-cad17}"
launcher="$HOME/.local/bin/tflex17"
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
install -m 644 "$script_dir/gl-check.cs" "$prefix/drive_c/tflex17-gl-check.cs"
mkdir -p "$prefix/setup-logs"
"$launcher" run 'C:\windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe' /nologo /platform:x64 '/out:C:\tflex17-gl-check.exe' 'C:\tflex17-gl-check.cs' >"$prefix/setup-logs/gl-compile.log" 2>&1
status=0
"$launcher" run 'C:\tflex17-gl-check.exe' >"$prefix/setup-logs/gl-test.log" 2>&1 || status=$?
rg 'GL_VENDOR=|GL_RENDERER=|GL_VERSION=|GLSL_VERSION=|GL_ERROR=|PIXEL=|failed|Exception' "$prefix/setup-logs/gl-test.log" || true
exit "$status"
