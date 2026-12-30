# Repository Guidelines

## Project Structure

This repository tracks a personal NixOS environment. The flake in `nixos/` defines the `aorus` and `zenbook` hosts and integrates Home Manager. Put machine-specific settings in the host files, shared system settings in `nixos/system/`, and user settings in `nixos/home/`.

Fish and Hyprland use standalone entry points in `fish/config.fish` and `hypr/hyprland.lua`. Neovim starts at `nvim/init.lua`, with modules under `nvim/lua/`. Quickshell starts at `quickshell/shell.qml` and keeps reusable components, desktop modules, and services in separate subdirectories. Fonts and wallpapers live in `nixos/sofia-sans/` and `wallpapers/`. Local packages, model launchers, and utilities live in `nix-apps/`, `llm/`, and `scripts/`, respectively.

## Build and Local Validation

- From `nixos/`, run `nixos-rebuild build --flake "path:$PWD#aorus"` to build without activating. Substitute `zenbook` for laptop changes and build both hosts when changing shared modules or flake inputs. The `path:` reference includes the ignored, machine-local `hardware-configuration.nix`.
- From the repository root in a Hyprland session, run `qs -p quickshell/shell.qml` to exercise the shell or `QS_LOCK_PREVIEW=1 qs -p quickshell/Lock.qml` to preview the lock screen in a regular window.
- Use targeted smoke checks. There is no repository-wide test suite or coverage target. Run `bash -n path/to/script.sh` or `fish -n fish/config.fish` for syntax checks, then exercise the changed behavior. For T-FLEX packaging, follow the diagnostics in `nix-apps/tflex17/README.md`.

## Style and Local Configuration

Use two spaces for Nix and format changed Nix files with `nixfmt`. Use four spaces for Lua, Python, and QML. Follow `quickshell/.qmlformat.ini` and name reusable QML types in PascalCase, such as `PowerMenu.qml`. Keep local credentials in the ignored `fish/.env.fish` and commit the flake lockfile when updating inputs.

## Commits and Pull Requests

Recent commits use short, informal subjects. Prefer a specific summary such as `Fix Zenbook refresh rate on battery`. In pull requests, describe the affected host or component, report the checks you ran, link relevant issues, and include screenshots for visible desktop changes.
