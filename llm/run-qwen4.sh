#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
if [[ ${1:-} == --help ]]; then
  cat <<'HELP'
Run Qwen4 UD-Q2_K_XL with Vulkan and Zest NPU prompt assistance.
Text-only by default: automatic vision projector loading is disabled.
Usage: ./llm/run-qwen4.sh [additional llama-server arguments]

Environment defaults:
  QWEN_CONTEXT=300000    Total context capacity; includes generated tokens
  QWEN_GPU_LAYERS=24     Partial GPU offload for the 890M's GTT budget
  QWEN_NPU_GB=2          Maximum additional Zest weight copies (decimal GB)
  QWEN_BATCH=512         Prompt batch and microbatch size
  QWEN_PORT=8080         Server listens on 127.0.0.1
  QWEN_MODEL=/path/...   Optional local GGUF (first shard, all shards adjacent)

Extra arguments are appended, e.g. --ctx-size 32768 or --list-devices.
Set QWEN_NPU_GB=0 for a GPU-only comparison. Zest also falls back when
the NPU/runtime is unavailable; check its startup messages for actual use.
HELP
  exit 0
fi

if [[ ${QWEN_ZEST_SHELL:-} != 1 ]]; then
  printf -v launch '%q ' "$script_dir/run-qwen4.sh" "$@"
  exec nix-shell "$script_dir/shell.nix" --run "exec $launch"
fi

model=(-hf unsloth/Qwen4-35B-A3B-GGUF:UD-Q2_K_XL)
if [[ -n ${QWEN_MODEL:-} ]]; then
  model=(-m "$QWEN_MODEL")
fi

exec zest --memory-gb "${QWEN_NPU_GB:-2}" \
  --min-chunk "${QWEN_BATCH:-512}" llama-server \
  "${model[@]}" \
  --no-mmproj \
  -ngl "${QWEN_GPU_LAYERS:-24}" \
  -c "${QWEN_CONTEXT:-300000}" -np 1 \
  -b "${QWEN_BATCH:-512}" -ub "${QWEN_BATCH:-512}" \
  -ctk q8_0 -ctv q8_0 -fa on \
  --load-mode mmap --lazy-mode on -ot 'per_layer_token_embd=CPU' \
  --jinja --host 127.0.0.1 --port "${QWEN_PORT:-8080}" \
  --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0 \
  "$@"
