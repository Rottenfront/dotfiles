#!/usr/bin/env bash
set -euo pipefail
prefix="${TFLEX_PREFIX:-$HOME/Games/tflex-cad17}"
launcher="$HOME/.local/bin/tflex17"
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
install -m 644 "$script_dir/d3d-check.cs" "$prefix/drive_c/tflex17-d3d-check.cs"
"$launcher" run 'C:\windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe' /nologo /platform:x64 '/out:C:\tflex17-d3d-check.exe' 'C:\tflex17-d3d-check.cs' >"$prefix/setup-logs/d3d-compile.log" 2>&1
status=0
"$launcher" run 'C:\tflex17-d3d-check.exe' >"$prefix/setup-logs/d3d-test.log" 2>&1 || status=$?
rg 'D3D11_HRESULT=|D3D_FEATURE_LEVEL=|D3DCOMPILE_HRESULT=|Exception' "$prefix/setup-logs/d3d-test.log" || true
exit "$status"
