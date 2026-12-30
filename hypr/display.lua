local mods = require("modifiers")

local set_edp = function(disabled, resolution, scale)
    if disabled then
        hl.monitor({
            output   = "eDP-1",
            disabled = true,
        })
    else
        hl.monitor({
            output   = "eDP-1",
            disabled = false,
            mode     = resolution,
            bitdepth = 10,
            position = "0x0",
            scale    = scale,
        })
    end

    hl.monitor({
        output = "HDMI-A-1",
        mode = "2560x1440@144",
        bitdepth = 10,
        scale = "1"
    })

    -- hl.monitor({
    --     output   = "DP-3",
    --     mode     = "3440x1440@100",
    --     position = "0x0",
    --     scale    = "1",
    -- })
end

local hostname_file = io.open('/proc/sys/kernel/hostname', 'r')
local is_zenbook = hostname_file and hostname_file:read('*l') == 'zenbook'
if hostname_file then hostname_file:close() end

local restart_display_power = function()
    if is_zenbook then
        hl.exec_cmd(
            'systemctl --user import-environment HYPRLAND_INSTANCE_SIGNATURE WAYLAND_DISPLAY && systemctl --user restart zenbook-display-power.service')
    end
end

set_edp(false, '2880x1800@60', '1.5')

-- Reapply after a config reload or panel re-enable, including after docking.
hl.on('config.reloaded', restart_display_power)
hl.on('monitor.added', restart_display_power)

hl.config({
    decoration = {
        active_opacity = 1.0,
        blur = {
            enabled = true,
            new_optimizations = true,
            passes = 5,
            size = 3,
            vibrancy = 0.0
        },
        inactive_opacity = 1.0,
        rounding = 7,
        shadow = {
            enabled = false
        }
    },
    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0
    },
    xwayland = {
        force_zero_scaling = true
    }
})

hl.bind(mods.super .. mods.ctrl .. "F1", (function()
    set_edp(false, '2880x1800@60', '1.5')

    hl.exec_cmd('notify-send "eDP display resolution" "Display resolution: 2880x1800@60"')
end
))
hl.bind(mods.super .. mods.ctrl .. "F2", (function()
    set_edp(false, '2880x1800@120', '1.5')

    hl.exec_cmd('notify-send "eDP display resolution" "Display resolution: 2880x1800@120"')
end
))
hl.bind(mods.super .. mods.ctrl .. "F3", (function()
    set_edp(false, '1920x1200@120', '1')

    hl.exec_cmd('notify-send "eDP display resolution" "Display resolution: 1920x1200@120"')
end
))
hl.bind(mods.super .. mods.ctrl .. "F4", (function()
    set_edp(true, "", "")

    hl.exec_cmd('notify-send "eDP display disabled"')
end
))
hl.bind("XF86MonBrightnessUp", (hl.dsp.exec_cmd('brightnessctl s 5%+')), ({ locked = true }))
hl.bind("XF86MonBrightnessDown", (hl.dsp.exec_cmd('brightnessctl s 5%-')), ({ locked = true }))

return restart_display_power
