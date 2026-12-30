# Dotfiles

This is a repo with my configuration of Linux (to be precise, NixOS) environment.
It is not designed to be installed. I just provide it so you can use source code for your own purpose, and also as archive of my settings.


## Standalone configuration

- Link `hypr/hyprland.lua` to `~/.config/hypr/hyprland.lua`.
- Link `fish/config.fish` to `~/.config/fish/config.fish`.

These files are maintained separately from Home Manager and are not linked automatically.
Nix still provides packages, services, session variables, and the custom XKB layouts.

Hyprland's `hyprland.lua` resolves its symlink and loads the display, animation,
environment, window and workspace, and modifier modules from the same directory.

Fish's `config.fish` sources sibling files for toolchain paths (`toolchain.fish`),
media functions (`media.fish`), terminal aliases (`terminal.fish`), and Nix commands
(`nix.fish`). Only `config.fish` needs linking; it resolves its symlink to find them.

For local environment variables, create or edit `fish/.env.fish` (ignored by Git).
Use Fish syntax, for example `set -gx API_TOKEN "your-token"`. This optional file
loads last, so its values override defaults. Open a new Fish shell to load changes.

Run `nixos-prune-generations` to delete system profile generations older than
the running system, then `nix-purge-orphans` to reclaim unreferenced store paths.
Pruning removes old rollback entries. Other profiles and GC roots remain intact.

## Zenbook power

`nixos/zenbook.nix` uses asusd's Balanced profile with `BalancePower` CPU
preference on AC and Quiet with `Power` on battery. For light work, start with
these defaults, moderate panel brightness, and 60 Hz. The 80% charging limit
protects battery longevity; it does not reduce the power needed to run the laptop.

The Hyprland configuration starts `zenbook-display-power.service` on the Zenbook.
It listens to UPower events and selects 120 Hz on AC or 60 Hz on battery, including
at login and after configuration reloads. It preserves the internal panel's
current resolution and layout and leaves external displays alone. Existing
Super+Ctrl+F1/F2 refresh-rate shortcuts still work until the next power change,
reload, or monitor connection. A disabled internal panel stays disabled.
If the current resolution has no matching refresh-rate mode, it stays unchanged;
the panel's native 2880×1800 resolution supports both rates.

After rebuilding NixOS, run `hyprctl reload` to start the display service in the
current session. Inspect it with
`systemctl --user status zenbook-display-power.service`.

`scripts/zenbook_power.sh` provides manual CPU/power caps. Its `notes` mode requests
5 W and caps clocks at 1.2 GHz, so use it only if its responsiveness is acceptable.
Prefer comparing actual battery discharge over several minutes of the same
workload before deciding that a lower clock cap saves energy. asusd can replace
the script's CPU energy preference on a profile or power-source change.

## Local Qwen4 on the Zenbook

`llm/shell.nix` builds pinned llama.cpp and Zest sources against the same ggml
headers, with Vulkan, prebuilt NPU kernels, and a Nix-wrapped XRT 2.25 NPU runtime.
It does not change the system configuration. From this checkout:

```sh
nix-shell llm/shell.nix
./llm/run-qwen4.sh
```

The script also enters the shell automatically when run directly. The first
build compiles llama.cpp and Vulkan shaders; the first model launch downloads
Unsloth's Qwen4 `UD-Q2_K_XL` shards (about 27.7 GB). Downloads use llama.cpp's
normal cache; set `LLAMA_CACHE` to choose another directory.

Defaults are 300,000 context tokens, one slot, Q8 K/V cache, lazy SSD embeddings,
24 GPU layers, 512-token prompt chunks, and at most 2 GB of extra NPU weight
copies. The launcher passes `--no-mmproj` for text-only inference: otherwise
`-hf` automatically loads the vision projector, whose Vulkan warmup aborts on
this build/device. Context capacity includes both input and output tokens.
Override them:

```sh
QWEN_CONTEXT=32768 QWEN_GPU_LAYERS=28 ./llm/run-qwen4.sh
QWEN_NPU_GB=0 ./llm/run-qwen4.sh            # GPU-only comparison
ZEST_TRACE=1 ./llm/run-qwen4.sh             # NPU execution timings
./llm/run-qwen4.sh --help
```

The server listens on `127.0.0.1:8080` and exposes the OpenAI-compatible API.
Check `zest llama-server --list-devices` inside the shell and Zest's startup
messages: unavailable NPU support falls back to GPU. Zest assists supported
prompt operations; MoE expert operations and token generation stay on the GPU
or CPU. Qwen4 NPU quality and speed require local validation.

The host needs working `amdgpu`/Mesa and `amdxdna` drivers, NPU firmware, and
access to `/dev/dri/renderD128` and `/dev/accel/accel0`. If Zest reports a memlock
failure, check `ulimit -Hl`: the shell cannot raise the session's hard limit.
An 8 MiB hard limit prevents XRT's initial 64 MiB mapping. Add this to
`nixos/zenbook.nix`, rebuild, and log in again:

```nix
security.pam.loginLimits = [
  { domain = "rtfr"; type = "soft"; item = "memlock"; value = "unlimited"; }
  { domain = "rtfr"; type = "hard"; item = "memlock"; value = "unlimited"; }
];
```

Check `ulimit -Hl` in the new session. NPU weight copies use additional shared
RAM; reduce context, offload, or `QWEN_NPU_GB` if allocations fail.

## ik_llama.cpp on the Zenbook

`llm/ik-shell.nix` builds ik_llama.cpp at `22b378f`, targeting the HX 370's
Zen 5 CPU and AVX-512 instructions, with experimental Vulkan support. It is
separate from the upstream llama.cpp/Zest shell:

```sh
nix-shell llm/ik-shell.nix
./llm/run-ik-qwen4.sh
```

The script enters its shell automatically when run directly. It finds the
existing Unsloth `UD-Q2_K_XL` shards in the Hugging Face cache, or accepts
`QWEN_MODEL=/path/to/first-shard.gguf`. ik's optional HTTP downloader is disabled;
this setup does not download or convert model weights.

Defaults are CPU inference, 12 threads, 32,768 context tokens, one slot,
Q8 K/V cache, 512-token batches, and `--defer-ple` for sparse embedding-table
reads from disk. KV and recurrent caches always stay on CPU: placing them on
Vulkan triggers an unsupported-operation assertion in this revision. Stop the
other model server before memory-heavy tests.

```sh
IK_CONTEXT=4096 ./llm/run-ik-qwen4.sh
IK_CONTEXT=300000 IK_PORT=8080 ./llm/run-ik-qwen4.sh
./llm/run-ik-qwen4.sh --help
```

The OpenAI-compatible API is at `http://127.0.0.1:8081/v1`, with model ID
`qwen4`. Point Kimi Code's local provider there, or use `IK_PORT=8080` after
stopping the original server. The shell also provides `ik-llama-cli`,
`ik-llama-bench`, and `ik-llama-quantize`.

ik_llama.cpp's maintained backends are CPU and CUDA. Vulkan on the 890M is
experimental, and the project's README warns that some Unsloth `_XL` files
are incompatible. The cached Q2 file passed a CPU chat smoke test. With caches
on CPU, four GPU layers also returned a correct answer at 4k context, but were
slower in that short test. A 24-layer run loaded at 32k context but did not
complete its test answer within 90 seconds; Vulkan is not the recommended
acceleration path for this setup. To reproduce the small GPU experiment:

```sh
IK_CONTEXT=4096 IK_BATCH=128 IK_GPU_LAYERS=4 ./llm/run-ik-qwen4.sh
```

These are startup and short-generation checks, not coding-quality or
long-context benchmarks. This engine does not use Zest or the NPU. ik's
command-line options differ from upstream llama.cpp; consult
`ik-llama-server --help` and `ik-llama-bench --help` before reusing commands.
