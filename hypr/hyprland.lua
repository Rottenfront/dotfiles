-- Resolve the entry point so require can find modules beside a symlink target.
local config_path = debug.getinfo(1, "S").source:sub(2)
local escaped_path = config_path:gsub("'", "'\\''")
local readlink = assert(io.popen("readlink -f -- '" .. escaped_path .. "'"))
local resolved_path = readlink:read("*l")
readlink:close()
assert(resolved_path, "Could not resolve " .. config_path)

local module_path = resolved_path:match("^.*/") .. "?.lua;"
if package.path:sub(1, #module_path) ~= module_path then
    package.path = module_path .. package.path
end

require("environment")
local restart_display_power = require("display")
require("animations")
require("windows")

local mods = require("modifiers")

hl.on("hyprland.start", (function()
    --- Software
    hl.exec_cmd("qs")
    hl.exec_cmd('vicinae server')
    hl.exec_cmd("Throne")
    hl.exec_cmd(
        "systemctl --user import-environment WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE DISPLAY XDG_CURRENT_DESKTOP && systemctl --user restart cliphist.service cliphist-images.service")
    restart_display_power()
end
))

hl.config({
    ecosystem = {
        enforce_permissions = false,
        no_update_news = true
    },
    input = {
        accel_profile = "flat",
        follow_mouse = 1,
        kb_layout = "en_custom,ru_custom",
        kb_model = "",
        kb_options = "grp:caps_toggle,grp:win_space_toggle",
        kb_rules = "",
        kb_variant = "colemak,rulemak",
        touchpad = {
            natural_scroll = true
        }
    },
})

hl.bind(mods.super .. "C", (hl.dsp.exec_cmd('vicinae open')))
hl.bind(mods.super .. "B", (hl.dsp.exec_cmd('qs ipc call bar toggle')))
hl.bind(mods.super .. "P", (hl.dsp.exec_cmd('qs ipc call ctrl toggle')))
hl.bind(mods.super .. mods.shift .. "V", (hl.dsp.exec_cmd('qs ipc call musicVis toggle')))
hl.bind(mods.super .. "V", (hl.dsp.exec_cmd('qs ipc call clipboard toggle')))
hl.bind(mods.super .. "N", (hl.dsp.exec_cmd('qs ipc call notifications toggle')))
hl.bind(mods.super .. mods.shift .. "N", (hl.dsp.exec_cmd('qs ipc call routes toggle')))
hl.bind(mods.super .. "M", (hl.dsp.exec_cmd('qs ipc call music toggle')))
hl.bind(mods.super .. mods.ctrl .. "L", (hl.dsp.exec_cmd('qs --no-duplicate -p ~/.config/quickshell/Lock.qml')))
hl.bind(mods.super .. "T", (hl.dsp.exec_cmd('ghostty')))
hl.bind(mods.super .. mods.shift .. "T", (hl.dsp.exec_cmd('dolphin')))
hl.bind(mods.super .. mods.shift .. "E", (hl.dsp.exec_cmd('throne')))
hl.bind(mods.super .. mods.shift .. "B", (hl.dsp.exec_cmd('helium')))
hl.bind(mods.super .. mods.shift .. "I", (hl.dsp.exec_cmd('chrome')))
hl.bind(mods.super .. mods.ctrl .. "G", (hl.dsp.exec_cmd('cintec')))
hl.bind(mods.super .. mods.shift .. "P", (hl.dsp.exec_cmd('pwvucontrol')))

hl.bind("XF86AudioRaiseVolume", (hl.dsp.exec_cmd('wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+')),
    ({ locked = true, repeating = true }))
hl.bind("XF86AudioLowerVolume", (hl.dsp.exec_cmd('wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-')),
    ({ locked = true, repeating = true }))
hl.bind("XF86AudioMute", (hl.dsp.exec_cmd('wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle')),
    ({ locked = true, repeating = true }))
hl.bind("XF86AudioMicMute", (hl.dsp.exec_cmd('wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle')),
    ({ locked = true, repeating = true }))
hl.bind("XF86AudioPause", (hl.dsp.exec_cmd('playerctl pause')), ({ locked = true }))
hl.bind("XF86AudioNext", (hl.dsp.exec_cmd('playerctl next')), ({ locked = true }))
hl.bind("XF86AudioPlay", (hl.dsp.exec_cmd('playerctl play-pause')), ({ locked = true }))
hl.bind("XF86AudioPrev", (hl.dsp.exec_cmd('playerctl previous')), ({ locked = true }))
hl.bind(mods.super .. "F1", (hl.dsp.exec_cmd('playerctl previous')))
hl.bind(mods.super .. "F2", (hl.dsp.exec_cmd('playerctl play-pause')))
hl.bind(mods.super .. "F3", (hl.dsp.exec_cmd('playerctl next')))
hl.bind(mods.super .. mods.shift .. "COMMA", (hl.dsp.exec_cmd('hl.dsp.exit()')))
hl.bind(mods.super .. mods.shift .. "S", (hl.dsp.exec_cmd('hyprscreenshot')))
