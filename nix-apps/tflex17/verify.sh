#!/usr/bin/env bash
set -euo pipefail
prefix="${TFLEX_PREFIX:-$HOME/Games/tflex-cad17}"
trap 'status=$?; printf "Verification failed; see %s/setup-logs/clr-*.log\n" "$prefix" >&2; exit "$status"' ERR
launcher="$HOME/.local/bin/tflex17"
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
install -m 644 "$script_dir/check.cs" "$prefix/drive_c/tflex17-check.cs"
for arch in x64 x86; do
    "$launcher" run 'C:\windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe' /nologo "/platform:$arch" "/out:C:\tflex17-check-$arch.exe" 'C:\tflex17-check.cs' >"$prefix/setup-logs/clr-compile-$arch.log" 2>&1
    "$launcher" run "C:\tflex17-check-$arch.exe" >"$prefix/setup-logs/clr-test-$arch.log" 2>&1
    rg 'CLR=|ADODB.Connection=|UIAutomationCore=' "$prefix/setup-logs/clr-test-$arch.log"
done
curl -fsS --max-time 5 http://127.0.0.1:1947/ -o "$prefix/setup-logs/license-manager.html"
printf 'Sentinel HTTP=OK\n'
if [[ "${1:-}" == --dependencies-only ]]; then
    exit 0
fi
python3 - <<'PY'
from pathlib import Path
import subprocess, time, json
home=Path.home()
for app in ['cad', 'docs']:
    subprocess.Popen([str(home/'.local/bin/tflex17'), app], start_new_session=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    time.sleep(4)
clients=json.loads(subprocess.check_output(['hyprctl','clients','-j']))
for c in clients:
    if c.get('xwayland') and any(s in (c.get('class','')+' '+c.get('title','')).lower() for s in ['t-flex','tflex','wine','exception','steam_app_0']):
        print({k:c.get(k) for k in ['class','title','mapped','xwayland','pid']})
PY
