-- ----------------------
-- Minimal Hyprland Config (Lua, for Hyprland 0.57+)
-- Converted from hyprland.conf
-- ----------------------

local mainMod = "SUPER"

---------------------------------------------------------------------
-- Monitors
---------------------------------------------------------------------
-- Auto detect:
-- hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- hl.monitor({ output = "DP-3", mode = "3840x2160@120", position = "0x0", scale = 1 })
hl.monitor({ output = "DP-1",  mode = "3840x2160@60",    position = "0x0",    scale = 1 })
hl.monitor({ output = "eDP-1", mode = "1920x1200@59.95", position = "0x2160", scale = 1 })

---------------------------------------------------------------------
-- Autostart
---------------------------------------------------------------------
-- exec-once equivalents: run once when Hyprland starts
hl.on("hyprland.start", function()
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("hyprsunset")
    hl.exec_cmd("waybar")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
end)

-- `exec` equivalent: top-level code runs on every config load/reload
hl.exec_cmd("hyprshade auto")

---------------------------------------------------------------------
-- Keybinds
---------------------------------------------------------------------
-- Terminal / launcher
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd("alacritty"))
hl.bind(mainMod .. " + SPACE",  hl.dsp.exec_cmd("hyprlauncher"))

-- Window control
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
-- hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
-- hl.bind(mainMod .. " + S", hl.dsp.layout("togglesplit"))

-- Floating windows
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
hl.bind(mainMod .. " + C", hl.dsp.window.center())

-- Switch window focus (vim keys)
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))

-- Move window
hl.bind(mainMod .. " + SHIFT + H", hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.window.move({ direction = "down" }))
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.window.move({ direction = "right" }))

-- Workspaces 1-9 (replaces the 18 separate bind lines)
for i = 1, 9 do
    hl.bind(mainMod .. " + " .. i,           hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. i,   hl.dsp.window.move({ workspace = i }))
end

-- Special workspace / window cycling
hl.bind(mainMod .. " + grave", hl.dsp.workspace.toggle_special())
hl.bind("ALT + Tab", hl.dsp.window.cycle_next())

-- -- Tabbed mode (groups)
-- hl.bind(mainMod .. " + T", hl.dsp.group.toggle())
-- hl.bind("ALT + Tab", hl.dsp.group.next())
-- hl.bind("ALT + SHIFT + Tab", hl.dsp.group.prev())

-- -- Screenshots
-- hl.bind("Print", hl.dsp.exec_cmd("grim ~/Pictures/screenshot_$(date +%F_%H-%M-%S).png"))
-- hl.bind("CTRL + Print", hl.dsp.exec_cmd('grim -g "$(slurp)" ~/Pictures/screenshot_$(date +%F_%H-%M-%S).png'))

-- Quit Hyprland
hl.bind(mainMod .. " + ESCAPE", hl.dsp.exit())

-- Brightness + volume (binde -> repeating = true)
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set +5%"), { repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), { repeating = true })

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+"), { repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),        { repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),       { repeating = true })

---------------------------------------------------------------------
-- Gestures
---------------------------------------------------------------------
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

---------------------------------------------------------------------
-- Animations
---------------------------------------------------------------------
hl.config({ animations = { enabled = true } })

local function bezier(name, x0, y0, x1, y1)
    hl.curve(name, { type = "bezier", points = { { x0, y0 }, { x1, y1 } } })
end

bezier("expressiveFastSpatial",    0.42, 1.67, 0.21, 0.90)
bezier("expressiveSlowSpatial",    0.39, 1.29, 0.35, 0.98)
bezier("expressiveDefaultSpatial", 0.38, 1.21, 0.22, 1.00)
bezier("emphasizedDecel",          0.05, 0.7,  0.1,  1)
bezier("emphasizedAccel",          0.3,  0,    0.8,  0.15)
bezier("standardDecel",            0,    0,    0,    1)
bezier("menu_decel",               0.1,  1,    0,    1)
bezier("menu_accel",               0.52, 0.03, 0.72, 0.08)
bezier("stall",                    1,   -0.1,  0.7,  0.85)

local function anim(leaf, speed, curve, style)
    hl.animation({ leaf = leaf, enabled = true, speed = speed, bezier = curve, style = style })
end

-- windows
anim("windowsIn",   3, "emphasizedDecel", "popin 80%")
anim("fadeIn",      3, "emphasizedDecel")
anim("windowsOut",  2, "emphasizedDecel", "popin 90%")
anim("fadeOut",     2, "emphasizedDecel")
anim("windowsMove", 3, "emphasizedDecel", "slide")
anim("border",     10, "emphasizedDecel")
-- layers
anim("layersIn",  2.7, "emphasizedDecel", "popin 93%")
anim("layersOut", 2.4, "menu_accel",      "popin 94%")
-- fade
anim("fadeLayersIn",  0.5, "menu_decel")
anim("fadeLayersOut", 2.7, "stall")
-- workspaces
anim("workspaces", 7, "menu_decel", "slide")
-- special workspace
anim("specialWorkspaceIn",  2.8, "emphasizedDecel", "slidevert")
anim("specialWorkspaceOut", 1.2, "emphasizedAccel", "slidevert")

---------------------------------------------------------------------
-- General / input / decoration
---------------------------------------------------------------------
hl.config({
    general = {
        border_size = 1,
        -- very faint sky-blue outline (alpha 0x38 = ~22%); inactive is nearly invisible
        ["col.active_border"]   = "rgba(3d8fe838)",
        ["col.inactive_border"] = "rgba(3d8fe812)",
    },

    misc = {
        disable_splash_rendering = true, -- no splash text on the default background
        disable_hyprland_logo    = true,
    },

    input = {
        repeat_rate = 35, -- default: 25
        touchpad = {
            natural_scroll = true,
        },
    },

    decoration = {
        rounding = 12, -- corner radius in px (was 0)
        -- faint blue glow around windows
        shadow = {
            enabled      = true,
            range        = 18,
            render_power = 3,
            color        = "rgba(3d8fe833)",
        },
        -- active_opacity = 0.8, -- 0 - 1.0
    },
})
