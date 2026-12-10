#!/usr/bin/env bash
set -euo pipefail
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
bash "$script_dir/prepare.sh"
bash "$script_dir/prepare-locale.sh"
bash "$script_dir/setup.sh"
bash "$script_dir/postinstall.sh"
printf 'Installed. Verify with: bash %q/verify.sh\n' "$script_dir"
