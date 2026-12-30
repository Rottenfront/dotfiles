hl.config({
    animations = {
        enabled = true
    },
})

-- Brief, purposeful motion inspired by Apple's HIG (timings are local choices):
-- https://developer.apple.com/design/human-interface-guidelines/motion
-- 1 = normal, 2 = twice as fast, 0.5 = half speed; must be positive.
local animationSpeed = 2.5
assert(animationSpeed > 0, "animationSpeed must be positive")

hl.curve("motion", { type = "bezier", points = { { 0.42, 0 }, { 0.58, 1 } } })

-- Hyprland's speed field is a duration in deciseconds, so divide by the multiplier.
local animate = function(leaf, durationMs, style)
    hl.animation({
        leaf = leaf,
        enabled = true,
        speed = durationMs / (100 * animationSpeed),
        bezier = "motion",
        style = style,
    })
end

animate("global", 200)
animate("border", 150)
animate("windows", 200)
animate("windowsIn", 200, "popin 95%")
animate("windowsOut", 200, "popin 95%")
animate("windowsMove", 200)
animate("fade", 150)
animate("fadeIn", 150)
animate("fadeOut", 150)
animate("layers", 200, "fade")
animate("layersIn", 200, "fade")
animate("layersOut", 200, "fade")
animate("fadeLayersIn", 150)
animate("fadeLayersOut", 150)
animate("workspaces", 250, "slide")
animate("specialWorkspace", 250, "slidevert")
animate("zoomFactor", 200)
