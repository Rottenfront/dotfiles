# Dotfiles

This is a repo with my configuration of Linux (to be precise, CachyOS/Arch) environment.
It is not designed to be installed. I just provide it so you can use source code for your own purpose, and also as archive of my settings.


## Standalone configuration

- Link `hypr/hyprland.lua` to `~/.config/hypr/hyprland.lua`.
- Link `fish/config.fish` to `~/.config/fish/config.fish`.

These files are maintained separately from Home Manager and are not linked automatically.
Nix still provides packages, services, session variables, and the custom XKB layouts.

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

## Structure

There are:
- `.config` - config files, can be linked into `~/.config` for convenience
    - `fastfetch` - can be linked as directory
    - `fish` - only `fish/config.fish` should be linked (as file)
    - `hypr` - can be linked as directory
    - `mpd` - only `mpd/mpd.conf` should be linked (as file)
    - `nvim` - can be linked as directory
    - `quickshell` - can be linked as directory
    - `rmpc` - can be linked as directory
    - `rofi` - can be linked as directory
- `Pictures/wallpapers` - wallpapers
- `scripts` - miscellaneous


## Required packages:

- hyprland - compositor
- xdg-desktop-portal-gtk, xdg-desktop-portal-hyprland, hyprpolkitagent - desktop services
- quickshell, rofi, awww - shell, launcher, wallpapers
- kitty - terminal
- mpd, mpc, rmpc - music


## Selected applications

- librewolf - browser
- thunar - file manager
- pwvucontrol - audio manager
- neovide - neovim shell

## Fonts

- ttf-paratype - main system fonts
- ttf-sofia-sans - nice cyrillic
- ttf-cascadia-code - monospace
- noto-fonts noto-fonts-cjk noto-fonts-emoji noto-fonts-extra - extra fonts
