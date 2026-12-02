# Link manually to ~/.config/fish/config.fish.
# Resolve this file's symlink so sibling files can stay in the dotfiles checkout.
set -l config_dir (path dirname (path resolve (status filename)))
source "$config_dir/toolchain.fish"
source "$config_dir/terminal.fish"
source "$config_dir/media.fish"
source "$config_dir/nix.fish"

set -gx VISUAL nvim
set -gx EDITOR nvim

# format man pages
set -x MANROFFOPT -c
set -x MANPAGER "sh -c 'col -bx | bat -l man -p'"

any-nix-shell fish --info-right | source

if status is-interactive; and command -q zoxide
    # Track directory changes instead of running a hook at every prompt.
    zoxide init fish --hook pwd | source
    # Keep habitual cd typing while offering one-letter jumps with z.
    abbr --add -- cd z
end

# Machine-local environment overrides (ignored by Git).
if test -f "$config_dir/.env.fish"
    source "$config_dir/.env.fish"
end
