local mods = require("modifiers")

hl.config({
    dwindle = {
        preserve_split = true
    },
    general = {
        allow_tearing = true,
        border_size = 1,
        col = {
            active_border = "#889392",
            inactive_border = "#0e1514"
        },
        gaps_in = 3,
        gaps_out = 3,
        layout = "dwindle",
        resize_on_border = false
    },
    master = {
        new_status = "master"
    },
    scrolling = {
        fullscreen_on_one_column = true
    },
})

hl.gesture({
    action = "workspace",
    direction = "horiz",
    fingers = 3
})

for workspace = 1, 10 do
    local key = tostring(workspace % 10)
    hl.bind(mods.super .. key, hl.dsp.focus({ workspace = workspace }))
    hl.bind(mods.super .. mods.shift .. key, hl.dsp.window.move({ workspace = workspace }))
end

hl.bind(mods.super .. "G", (hl.dsp.workspace.toggle_special('music')))
hl.bind(mods.super .. mods.shift .. "G", (hl.dsp.window.move({ workspace = 'special:music' })))
hl.bind(mods.super .. "D", (hl.dsp.workspace.toggle_special('magic')))
hl.bind(mods.super .. mods.shift .. "D", (hl.dsp.window.move({ workspace = 'special:magic' })))

hl.bind(mods.super .. "SEMICOLON", (function()
    local current, _ = hl.get_config('general:layout')
    if current == 'dwindle' then
        hl.config({ general = { layout = 'scrolling' } })
    else
        hl.config({ general = { layout = 'dwindle' } })
    end
end
))
hl.bind(mods.super .. mods.shift .. "SEMICOLON", (function()
    hl.config({ general = { layout = 'dwindle' } })
end
))
hl.bind(mods.super .. "F", (hl.dsp.window.float({ action = 'toggle' })))
hl.bind(mods.super .. "U", (hl.dsp.window.fullscreen({ action = 'toggle' })))
hl.bind(mods.super .. mods.shift .. "C", (hl.dsp.window.close()))
hl.bind(mods.super .. "H", (hl.dsp.focus({ direction = 'left' })))
hl.bind(mods.super .. "L", (hl.dsp.focus({ direction = 'right' })))
hl.bind(mods.super .. "K", (hl.dsp.focus({ direction = 'up' })))
hl.bind(mods.super .. "J", (hl.dsp.focus({ direction = 'down' })))
hl.bind(mods.super .. mods.shift .. "H", (hl.dsp.window.move({ direction = 'left' })))
hl.bind(mods.super .. mods.shift .. "L", (hl.dsp.window.move({ direction = 'right' })))
hl.bind(mods.super .. mods.shift .. "K", (hl.dsp.window.move({ direction = 'up' })))
hl.bind(mods.super .. mods.shift .. "J", (hl.dsp.window.move({ direction = 'down' })))
hl.bind(mods.super .. mods.alt .. "H", (hl.dsp.window.resize({ x = -10, y = 0, relative = true })), ({ repeating = true }))
hl.bind(mods.super .. mods.alt .. "L", (hl.dsp.window.resize({ x = 10, y = 0, relative = true })), ({ repeating = true }))
hl.bind(mods.super .. mods.alt .. "K", (hl.dsp.window.resize({ x = 0, y = -20, relative = true })), ({ repeating = true }))
hl.bind(mods.super .. mods.alt .. "J", (hl.dsp.window.resize({ x = 0, y = 20, relative = true })), ({ repeating = true }))
hl.bind(mods.super .. "mouse:272", (hl.dsp.window.drag()), ({ mouse = true }))
hl.bind(mods.super .. "mouse:273", (hl.dsp.window.resize()), ({ mouse = true }))
hl.bind(mods.super .. "O", (hl.dsp.layout('togglesplit')))

hl.window_rule({
    match = {
        class = ".*"
    },
    name = "suppress-maximize-events",
    suppress_event = "maximize"
})
hl.window_rule({
    match = {
        class = "^$",
        float = true,
        fullscreen = false,
        pin = false,
        title = "^$",
        xwayland = true
    },
    name = "fix-xwayland-drags",
    no_focus = true
})

hl.window_rule({
    name = "overwatch-tearing",
    match = { class = "steam_app_2357570" },
    immediate = true,
    no_anim = true,
    no_shadow = true,
    rounding = 0,
    fullscreen = true,
    border_size = 0,
})

hl.window_rule({
    float = true,
    match = {
        class = "hyprland-run"
    },
    move = "20 monitor_h-120",
    name = "move-hyprland-run"
})
hl.window_rule({
    border_size = 0,
    match = {
        float = false,
        workspace = "w[tv1]"
    }
})
hl.window_rule({
    border_size = 0,
    match = {
        float = false,
        workspace = "f[1]"
    }
})
hl.window_rule({
    float = true,
    match = {
        class = "naps2"
    },
    name = "naps"
})
hl.window_rule({
    center = true,
    float = true,
    match = {
        class = "xdg-desktop-portal.*"
    },
    name = "xdg",
    size = {
        "(monitor_w*0.5)",
        "(monitor_h*0.6)"
    }
})
hl.window_rule({
    float = true,
    match = {
        title = "Picture-in-Picture"
    },
    name = "picture in picture"
})
hl.window_rule({
    float = true,
    match = {
        title = "(Rename .*)|(File Operation Progress)"
    },
    name = "thunar utilities"
})
hl.window_rule({
    float = true,
    match = {
        class = "PortProton"
    },
    name = "portproton"
})
hl.window_rule({
    match = {
        class = "(org.kde.easyeffects)|(com.saivert.pwvucontrol)"
    },
    name = "audio stuff",
    workspace = 9
})
