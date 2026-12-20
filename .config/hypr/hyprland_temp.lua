local mainMod = "SUPER"
local terminal = "kitty"
local fileManager = "dolphin"
local menu = "rofi -show drun"
local nav = "brave"

hl.config({
    monitor = {
        "eDP-1,1920x1080@144.02,0x0,1",
        "HDMI-A-1,1920x1080@59.94,1920x0,1"
    },
    env = {
        "XCURSOR_SIZE,24",
        "HYPRCURSOR_THEME,catppucin-latte-pink-cursors",
        "HYPRCURSOR_SIZE,24"
    },
    general = {
        gaps_in = 6.5,
        gaps_out = 13,
        border_size = 2,
        ["col.active_border"] = "rgba(d895b1ee) rgba(d895b1ee) 45deg",
        ["col.inactive_border"] = "rgba(595959aa)",
        resize_on_border = false,
        allow_tearing = false,
        layout = "dwindle"
    },
    decoration = {
        rounding = 2,
        rounding_power = 4,
        active_opacity = 1.0,
        inactive_opacity = 0.9,
        shadow = {
            enabled = true,
            range = 4,
            render_power = 3,
            color = "rgba(1a1a1aee)"
        },
        blur = {
            enabled = false,
            size = 3,
            passes = 1,
            vibrancy = 0.1696
        }
    },
    animations = {
        enabled = true,
        bezier = {
            "easeOutQuint,0.23,1,0.32,1",
            "easeInOutCubic,0.65,0.05,0.36,1",
            "linear,0,0,1,1",
            "almostLinear,0.5,0.5,0.75,1.0",
            "quick,0.15,0,0.1,1"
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
            "workspacesOut, 1, 1.94, almostLinear, fade"
        }
    },
    master = {
        new_status = "master"
    },
    misc = {
        force_default_wallpaper = -1,
        disable_hyprland_logo = true
    },
    input = {
        kb_layout = "fr",
        follow_mouse = 1,
        sensitivity = -0.5,
        touchpad = {
            natural_scroll = true
        }
    },
    gestures = {
        gesture = "3, horizontal, workspace",
        workspace_swipe_invert = true,
        workspace_swipe_forever = true,
        workspace_swipe_create_new = true
    },
    device = {
        {
            name = "glorious-model-d",
            sensitivity = -0.5
        },
        {
            name = "syna0001:00-06cb:cefe-touchpad",
            sensitivity = 0.1
        }
    }
})

hl.on("hyprland.start", function()
    hl.exec_cmd("dunst & hyprpaper")
    hl.exec_cmd("waybar")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'")
end)

hl.bind(mainMod, "Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod, "C", hl.dsp.dispatch("killactive"))
hl.bind(mainMod, "M", hl.dsp.dispatch("exit"))
hl.bind(mainMod, "E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod, "V", hl.dsp.dispatch("togglefloating"))
hl.bind(mainMod, "R", hl.dsp.exec_cmd(menu))
hl.bind(mainMod, "N", hl.dsp.exec_cmd(nav))
hl.bind(mainMod, "P", hl.dsp.exec_cmd("flatpak run com.saivert.pwvucontrol"))
hl.bind(mainMod, "T", hl.dsp.exec_cmd("code"))
hl.bind(mainMod, "W", hl.dsp.exec_cmd("~/.config/waybar/scripts/update.sh"))
hl.bind(mainMod .. " SHIFT", "S", hl.dsp.exec_cmd("~/scripts/screenarea.sh"))
hl.bind(mainMod .. " SHIFT", "T", hl.dsp.exec_cmd("[float; size 800 500] kitty"))
hl.bind(mainMod, "O", hl.dsp.exec_cmd("code"))

hl.bind(mainMod, "left", hl.dsp.dispatch("movefocus", "l"))
hl.bind(mainMod, "right", hl.dsp.dispatch("movefocus", "r"))
hl.bind(mainMod, "up", hl.dsp.dispatch("movefocus", "u"))
hl.bind(mainMod, "down", hl.dsp.dispatch("movefocus", "d"))

hl.bind(mainMod .. " SHIFT", "left", hl.dsp.dispatch("movewindow", "l"))
hl.bind(mainMod .. " SHIFT", "right", hl.dsp.dispatch("movewindow", "r"))
hl.bind(mainMod .. " SHIFT", "up", hl.dsp.dispatch("movewindow", "u"))
hl.bind(mainMod .. " SHIFT", "down", hl.dsp.dispatch("movewindow", "d"))

for i = 1, 10 do
    hl.bind(mainMod, "code:" .. (i + 9), hl.dsp.dispatch("workspace", tostring(i)))
    hl.bind(mainMod .. " SHIFT", "code:" .. (i + 9), hl.dsp.dispatch("movetoworkspace", tostring(i)))
end

hl.bind(mainMod, "S", hl.dsp.dispatch("togglespecialworkspace", "magic"))

hl.bind(mainMod, "mouse_down", hl.dsp.dispatch("workspace", "e+1"))
hl.bind(mainMod, "mouse_up", hl.dsp.dispatch("workspace", "e-1"))

hl.bind(mainMod, "mouse:272", hl.dsp.dispatch("movewindow"))
hl.bind(mainMod, "mouse:273", hl.dsp.dispatch("resizewindow"))

hl.bind("", "XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"))
hl.bind("", "XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"))
hl.bind("", "XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))
hl.bind("", "XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"))
hl.bind("", "XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"))
hl.bind("", "XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"))

hl.bind("", "XF86AudioNext", hl.dsp.exec_cmd("playerctl next"))
hl.bind("", "XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"))
hl.bind("", "XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"))
hl.bind("", "XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"))
hl.bind("SUPER", "F", hl.dsp.dispatch("fullscreen"))