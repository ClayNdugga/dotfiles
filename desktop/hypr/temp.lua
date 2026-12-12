-- -----------------------------------------------------------------------------
-- Minimal Hyprland Config (Lua Migration)
-- -----------------------------------------------------------------------------

-- Monitior Layout Definition: name, resolution, position, scale
hl.monitor("DP-1", "3840x2160@60", "0x0", 1)
hl.monitor("eDP-1", "1920x1200@59.95", "0x2160", 1)

-- Background Daemons & Initialization (exec-once / exec)
hl.exec_once("hyprpaper")
hl.exec_once("hyprsunset")
hl.exec_once("waybar &")
hl.exec_once("systemctl --user start hyprpolkitagent")
hl.exec("hyprshade auto")

-- -----------------------------------------------------------------------------
-- Core Window Rules & System Binds
-- -----------------------------------------------------------------------------

-- Applications & Launcher
hl.bind("SUPER", "Return", "exec", "alacritty")
hl.bind("SUPER", "SPACE", "exec", "hyprlauncher")

-- Window Actions
hl.bind("SUPER", "Q", "killactive")
hl.bind("SUPER", "F", "fullscreen", 1)
hl.bind("SUPER", "P", "pseudo")

-- Floating Window Management
hl.bind("SUPER", "V", "togglefloating")
hl.bindm("SUPER", "mouse:272", "movewindow")
hl.bindm("SUPER", "mouse:273", "resizewindow")
hl.bind("SUPER", "C", "centerwindow")

-- Switch Window Focus
hl.bind("SUPER", "H", "movefocus", "l")
hl.bind("SUPER", "J", "movefocus", "d")
hl.bind("SUPER", "K", "movefocus", "u")
hl.bind("SUPER", "L", "movefocus", "r")

-- Move Window Locations
hl.bind("SUPER SHIFT", "H", "movewindow", "l")
hl.bind("SUPER SHIFT", "J", "movewindow", "d")
hl.bind("SUPER SHIFT", "K", "movewindow", "u")
hl.bind("SUPER SHIFT", "L", "movewindow", "r")

-- -----------------------------------------------------------------------------
-- Workspace Configurations (1-9)
-- -----------------------------------------------------------------------------
for i = 1, 9 do
    hl.bind("SUPER", tostring(i), "workspace", i)
    hl.bind("SUPER SHIFT", tostring(i), "movetoworkspace", i)
end

-- Navigation & Exiting
hl.bind("SUPER", "grave", "togglespecialworkspace")
hl.bind("ALT", "Tab", "cyclenext")
hl.bind("SUPER", "ESC", "exit")

-- Hardware Control Hotkeys (Volume & Brightness)
hl.binde("", "XF86MonBrightnessUp", "exec", "brightnessctl set +5%")
hl.binde("", "XF86MonBrightnessDown", "exec", "brightnessctl set 5%-")
hl.binde("", "XF86AudioRaiseVolume", "exec", "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+")
hl.binde("", "XF86AudioLowerVolume", "exec", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-")
hl.binde("", "XF86AudioMute", "exec", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")

-- Touchpad Workspace Gestures
hl.gesture(3, "horizontal", "workspace")

-- -----------------------------------------------------------------------------
-- Visual Styles & Animation Engine
-- -----------------------------------------------------------------------------

hl.general = {
    -- Border configurations can be mapped dynamically here if needed
}

hl.input = {
    repeat_rate = 35,
    touchpad = {
        natural_scroll = true
    }
}

hl.decoration = {
    -- Transparency configs can be set directly within this table block
}

hl.animations = {
    enabled = true,
    
    -- Easing Curves Definition
    bezier = {
        expressiveFastSpatial = {0.42, 1.67, 0.21, 0.90},
        expressiveSlowSpatial = {0.39, 1.29, 0.35, 0.98},
        expressiveDefaultSpatial = {0.38, 1.21, 0.22, 1.00},
        emphasizedDecel = {0.05, 0.7, 0.1, 1},
        emphasizedAccel = {0.3, 0, 0.8, 0.15},
        standardDecel = {0, 0, 0, 1},
        menu_decel = {0.1, 1, 0, 1},
        menu_accel = {0.52, 0.03, 0.72, 0.08},
        stall = {1, -0.1, 0.7, 0.85}
    },
    
    -- Animation Profile Directives
    animation = {
        {"windowsIn", 1, 3, "emphasizedDecel", "popin 80%"},
        {"fadeIn", 1, 3, "emphasizedDecel"},
        {"windowsOut", 1, 2, "emphasizedDecel", "popin 90%"},
        {"fadeOut", 1, 2, "emphasizedDecel"},
        {"windowsMove", 1, 3, "emphasizedDecel", "slide"},
        {"border", 1, 10, "emphasizedDecel"},
        {"layersIn", 1, 2.7, "emphasizedDecel", "popin 93%"},
        {"layersOut", 1, 2.4, "menu_accel", "popin 94%"},
        {"fadeLayersIn", 1, 0.5, "menu_decel"},
        {"fadeLayersOut", 1, 2.7, "stall"},
        {"workspaces", 1, 7, "menu_decel", "slide"},
        {"specialWorkspaceIn", 1, 2.8, "emphasizedDecel", "slidevert"},
        {"specialWorkspaceOut", 1, 1.2, "emphasizedAccel", "slidevert"}
    }
}

