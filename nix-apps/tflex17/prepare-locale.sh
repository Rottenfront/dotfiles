#!/usr/bin/env bash
set -euo pipefail
data="$HOME/.local/share/tflex17"
mkdir -p "$data"
if [[ ! -r "$data/locales/lib/locale/locale-archive" ]]; then
    if [[ -n "${TFLEX_LOCALE_PACKAGE:-}" ]]; then
        nix-store --add-root "$data/locales" --indirect --realise "$TFLEX_LOCALE_PACKAGE"
    else
        nix build --out-link "$data/locales" nixpkgs#glibcLocales
    fi
fi
archive="$data/locales/lib/locale/locale-archive"
if ! env LC_ALL=C LOCALE_ARCHIVE="$archive" LOCALE_ARCHIVE_2_27="$archive" locale -a | rg -i '^ru_RU\.(utf8|UTF-8)$'; then
    printf 'The locale archive does not provide ru_RU.UTF-8.\n' >&2
    exit 1
fi
