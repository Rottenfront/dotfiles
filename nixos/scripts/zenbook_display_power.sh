#!/usr/bin/env bash
set -euo pipefail

# Run inside the graphical user session; asusd owns CPU/platform policy.
last_online=""
apply_refresh_rate() {
    local online refresh mode
    online=$(cat /sys/class/power_supply/AC0/online)
    [[ "$online" != "$last_online" ]] || return 0
    if [[ "$online" == 1 ]]; then
        refresh=120
    else
        refresh=60
    fi

    # Select a supported mode at the current resolution. Disabled panels are
    # excluded, and lower-resolution modes may not offer 60 Hz.
    mode=$(hyprctl -j monitors | jq -r --argjson refresh "$refresh" '
        [.[] | select(.name == "eDP-1" and .disabled != true)
         | . as $monitor | .availableModes[]
         | select(startswith("\($monitor.width)x\($monitor.height)@"))
         | rtrimstr("Hz")
         | select((split("@")[1] | tonumber) as $rate
                  | ($rate - $refresh | fabs) < 1)] | first // empty')
    if [[ -n "$mode" ]]; then
        # A partial rule preserves the panel's layout and color settings.
        hyprctl eval "hl.monitor({output = 'eDP-1', mode = '$mode'})"
    else
        echo "No active eDP-1 mode at $refresh Hz for the current resolution; leaving it unchanged."
    fi
    last_online=$online
}

apply_refresh_rate
# UPower emits events for AC changes and after resume. Read sysfs for the
# actual supply state, and avoid modesets on unrelated battery updates.
stdbuf -oL upower --monitor | while IFS= read -r _event; do
    apply_refresh_rate
done
