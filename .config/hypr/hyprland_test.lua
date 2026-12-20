-- Updated Hyprland configuration in Lua format
-- This file mirrors the settings from the previous hyprland.conf
-- and follows the latest Hyprland Lua config conventions.

-- Monitors
local monitors = {
    "eDP-1,1920x1080@144.02,0x0,1",
    "HDMI-A-1,1920x1080@59.94,1920x0,1",
}
for _, m in ipairs(monitors) do
    monitor(m)
end

-- Environment variables
env("XCURSOR_SIZE", "24")
env("HYPRCURSOR_THEME", "catppucin-latte-pink-cursors")
env("HYPRCURSOR_SIZE", "24")

-- Programs (variables)
terminal = "kitty"
fileManager = "dolphin"
menu = "rofi -show drun"
nav = "brave"

-- Autostart applications
exec_once("dunst")
exec_once("hyprpaper")
exec_once("waybar")
exec("gsettings set org.gnome.desktop.interface color-scheme \"prefer-dark\"")

-- General settings
general = {
    gaps_in = 6.5,
    gaps_out = 13,
    border_size = 2,
    col_active_border = "rgba(d895b1ee) rgba(d895b1ee) 45deg",
    col_inactive_border = "rgba(595959aa)",
    resize_on_border = false,
    allow_tearing = false,
    layout = "dwindle",
}

-- Decoration settings
decoration = {
    rounding = 2,
    rounding_power = 4,
    active_opacity = 1.0,
    inactive_opacity = 0.9,
    shadow = {
        enabled = true,
        range = 4,
        render_power = 3,
        color = "rgba(1a1a1aee)",
    },
    blur = {
        enabled = false,
        size = 3,
        passes = 1,
        vibrancy = 0.1696,
    },
}

-- Animation settings
animations = {
    enabled = true,
    bezier = {
        "easeOutQuint,0.23,1,0.32,1",
        "easeInOutCubic,0.65,0.05,0.36,1",
        "linear,0,0,1,1",
        "almostLinear,0.5,0.5,0.75,1.0",
        "quick,0.15,0,0.1,1",
    },
    animation = {
        "global, 1, 10, default",
        "border, 1, 5.39, easeOutQuint",
        "windows, 1, 4.79, easeOutQuint",
        "windowsIn, 1, 4.1, easeOutQuint, popin 87%",
        "windowsOut, 1, 1.49, linear, popin 87%",
        "fadeIn, 1, 1.73, almostLinear",
        "fadeOut, 1, 1.46, almostLinear",
        "fade, 1, 3.03, quick",
        "layers, 1, 3.81, easeOutQuint",
        "layersIn, 1, 4, easeOutQuint, fade",
        "layersOut, 1, 1.5, linear, fade",
        "fadeLayersIn, 1, 1.79, almostLinear",
        "fadeLayersOut, 1, 1.39, almostLinear",
        "workspaces, 1, 1.94, almostLinear, fade",
        "workspacesIn, 1, 1.21, almostLinear, fade",
        "workspacesOut, 1, 1.94, almostLinear, fade",
    },
}

-- Misc settings
misc = {
    force_default_wallpaper = -1,
    disable_hyprland_logo = true,
}

-- Input settings
input = {
    kb_layout = "fr",
    kb_variant = "",
    kb_model = "",
    kb_options = "",
    kb_rules = "",
    follow_mouse = 1,
    sensitivity = -0.5,
    touchpad = {
        natural_scroll = true,
    },
}

gestures = {
    "gesture = 3, horizontal, workspace",
    workspace_swipe_invert = true,
    workspace_swipe_forever = true,
    workspace_swipe_create_new = true,
}

-- Per-device settings
device = {
    { name = "glorious-model-d", sensitivity = -0.5 },
    { name = "syna0001:00-06cb:cefe-touchpad", sensitivity = 0.1 },
}

-- Keybindings (using bind, bindm, bindel, bindl)
bind({"$mainMod", "Q", "exec", terminal})
bind({"$mainMod", "C", "killactive"})
bind({"$mainMod", "M", "exit"})
bind({"$mainMod", "E", "exec", fileManager})
bind({"$mainMod", "V", "togglefloating"})
bind({"$mainMod", "R", "exec", menu})
bind({"$mainMod", "N", "exec", nav})
bind({"$mainMod", "P", "exec", "flatpak run com.saivert.pwvucontrol"})
bind({"$mainMod", "T", "exec", "code"})
bind({"$mainMod", "W", "exec", "~/.config/waybar/scripts/update.sh"})
bind({"$mainMod SHIFT", "S", "exec", "~/scripts/screenarea.sh"})
bind({"$mainMod SHIFT", "T", "exec", "[float; size 800 500] kitty"})
bind({"$mainMod", "O", "exec", "code"})

-- Focus movement
bind({"$mainMod", "left", "movefocus", "l"})
bind({"$mainMod", "right", "movefocus", "r"})
bind({"$mainMod", "up", "movefocus", "u"})
bind({"$mainMod", "down", "movefocus", "d"})

-- Window movement
bind({"$mainMod SHIFT", "left", "movewindow", "l"})
bind({"$mainMod SHIFT", "right", "movewindow", "r"})
bind({"$mainMod SHIFT", "up", "movewindow", "u"})
bind({"$mainMod SHIFT", "down", "movewindow", "d"})

-- Workspace switching (code:10‑19 correspond to 1‑10)
local ws_map = {
    ["code:10"] = 1, ["code:11"] = 2, ["code:12"] = 3, ["code:13"] = 4,
    ["code:14"] = 5, ["code:15"] = 6, ["code:16"] = 7, ["code:17"] = 8,
    ["code:18"] = 9, ["code:19"] = 10,
}
for k, v in pairs(ws_map) do
    bind({"$mainMod", k, "workspace", tostring(v)})
    bind({"$mainMod SHIFT", k, "movetoworkspace", tostring(v)})
end

-- Special workspace
bind({"$mainMod", "S", "togglespecialworkspace", "magic"})

-- Scroll workspaces
bind({"$mainMod", "mouse_down", "workspace", "e+1"})
bind({"$mainMod", "mouse_up", "workspace", "e-1"})

-- Mouse bindings
bindm({"$mainMod", "mouse:272", "movewindow"})
bindm({"$mainMod", "mouse:273", "resizewindow"})

-- Multimedia keys
bindel({"", "XF86AudioRaiseVolume", "exec", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"})
bindel({"", "XF86AudioLowerVolume", "exec", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"})
bindel({"", "XF86AudioMute", "exec", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"})
bindel({"", "XF86AudioMicMute", "exec", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"})
bindel({"", "XF86MonBrightnessUp", "exec", "brightnessctl -e4 -n2 set 5%+"})
bindel({"", "XF86MonBrightnessDown", "exec", "brightnessctl -e4 -n2 set 5%-"})

-- Media player controls
bindl({"", "XF86AudioNext", "exec", "playerctl next"})
bindl({"", "XF86AudioPause", "exec", "playerctl play-pause"})
bindl({"", "XF86AudioPlay", "exec", "playerctl play-pause"})
bindl({"", "XF86AudioPrev", "exec", "playerctl previous"})

-- Fullscreen toggle
bind({"SUPER", "F", "fullscreen"})

-- End of configuration