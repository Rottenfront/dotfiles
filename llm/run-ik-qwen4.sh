#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
if [[ ${1:-} == --help ]]; then
  cat <<'HELP'
Run the cached Qwen4 UD-Q2_K_XL with ik_llama.cpp.
Usage: ./llm/run-ik-qwen4.sh [additional ik-llama-server arguments]

QWEN_MODEL        Local GGUF first shard; otherwise find existing HF cache
IK_CONTEXT       Context capacity including output (default: 32768)
IK_GPU_LAYERS    GPU offload layers (default: 0; Vulkan is experimental)
IK_THREADS       CPU threads (default: 12)
IK_BATCH         Prompt batch and microbatch (default: 512)
IK_PORT          Local server port (default: 8080)

The model is not downloaded or converted automatically. This uses ik's
--defer-ple option to read the embedding table on demand. Zest is not used.
KV and recurrent caches stay on CPU, including when GPU layers are enabled,
to avoid unsupported Vulkan cache operations in this revision.
HELP
  exit 0
fi

if [[ ${IK_LLAMA_SHELL:-} != 1 ]]; then
  printf -v launch '%q ' "$script_dir/run-ik-qwen4.sh" "$@"
  exec nix-shell "$script_dir/ik-shell.nix" --run "exec $launch"
fi

model=${QWEN_MODEL:-}
if [[ -z $model ]]; then
  hf_cache=${HF_HUB_CACHE:-${HF_HOME:-${XDG_CACHE_HOME:-$HOME/.cache}/huggingface}/hub}
  repo="$hf_cache/models--unsloth--Qwen4-35B-A3B-GGUF"
  shard='UD-Q2_K_XL/Qwen4-35B-A3B-UD-Q2_K_XL-00001-of-00002.gguf'
  if [[ -f $repo/refs/main ]]; then
    revision=$(< "$repo/refs/main")
    [[ ! -f $repo/snapshots/$revision/$shard ]] || model="$repo/snapshots/$revision/$shard"
  fi
  if [[ -z $model ]]; then
    for candidate in "$repo"/snapshots/*/"$shard"; do
      if [[ -f $candidate ]]; then model=$candidate; break; fi
    done
  fi
fi
if [[ ! -f $model ]]; then
  echo 'Set QWEN_MODEL to a local GGUF first shard (all shards must be adjacent).' >&2
  exit 1
fi

exec ik-llama-server -m "$model" \
  -ngl "${IK_GPU_LAYERS:-0}" \
  -c "${IK_CONTEXT:-32768}" -np 1 \
  -t "${IK_THREADS:-12}" -tb "${IK_THREADS:-12}" \
  -b "${IK_BATCH:-512}" -ub "${IK_BATCH:-512}" \
  -ctk q8_0 -ctv q8_0 -fa on --defer-ple --no-kv-offload \
  --jinja --alias qwen4 \
  --host 127.0.0.1 --port "${IK_PORT:-8080}" \
  --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0 \
  "$@"
