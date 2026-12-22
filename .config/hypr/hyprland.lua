-- ~/.config/hypr/hyprland.lua

----------------
--- MONITORS ---
----------------
hl.monitor({ output = "eDP-1", mode = "1920x1080@144.02", position = "0x0", scale = 1 })
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@59.94", position = "1920x0", scale = 1 })

-------------------
--- MY PROGRAMS ---
-------------------
local terminal = "kitty"
local fileManager = "nautilus --new-window"
local menu = "qs ipc call launcher toggle"
local nav = "librewolf"

-----------------
--- AUTOSTART ---
-----------------
hl.on("hyprland.start", function()
    hl.exec_cmd("~/scripts/wallpaper.sh")
    hl.exec_cmd("qs")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("command -v cliphist && wl-paste --type text --watch cliphist store")
    hl.exec_cmd("command -v cliphist && wl-paste --type image --watch cliphist store")
    hl.exec_cmd("~/scripts/spotify-notify.sh")
end)

hl.exec_cmd("~/scripts/theme.sh")

-----------------------------
--- ENVIRONMENT VARIABLES ---
-----------------------------
hl.env("XCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "catppuccin-latte-pink-cursors")
hl.env("HYPRCURSOR_THEME", "catppuccin-latte-pink-cursors")
hl.env("HYPRCURSOR_SIZE", "24")

---------------------
--- LOOK AND FEEL ---
---------------------
hl.config({
    general = {
        gaps_in = 6.5,
        gaps_out = 13,
        border_size = 2,
        resize_on_border = false,
        allow_tearing = false,
        layout = "dwindle",
        col = {
        active_border = {
            colors = {"rgba(d895b1ee)"},
        },
        inactive_border = "rgba(595959aa)",
    },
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
            color = "rgba(1a1a1aee)",
        },

        blur = {
            enabled = true,
            size = 6,
            passes = 2,
            vibrancy = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },

    master = {
        new_status = "master",
    },

    misc = {
        force_default_wallpaper = -1,
        disable_hyprland_logo = true,
    },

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
    },

    gestures = {
        workspace_swipe_invert = true,
        workspace_swipe_forever = true,
        workspace_swipe_create_new = true,
    },
})

------------------
--- ANIMATIONS ---
------------------
hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1.0 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })

hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows", enabled = true, speed = 4.79, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.1, bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.49, bezier = "linear", style = "popin 87%" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade", enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers", enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.5, bezier = "linear", style = "fade" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 4, bezier = "easeOutQuint", style = "slidevert" })
hl.animation({ leaf = "workspacesIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "slide bottom" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 4, bezier = "easeOutQuint", style = "slide bottom" })

-- Panneaux (overview, launcher, notifications) : fondu
hl.curve("cuteBounce", { type = "bezier", points = { { 0.34, 1.4 }, { 0.64, 1 } } })
hl.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "cuteBounce", style = "fade" })

----------------
--- GESTURES ---
----------------
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

---------------
--- DEVICES ---
---------------
hl.device({
    name = "glorious-model-d",
    sensitivity = -0.5,
})

hl.device({
    name = "syna0001:00-06cb:cefe-touchpad",
    sensitivity = 0.1,
})

-------------------
--- KEYBINDINGS ---
-------------------
local mainMod = "SUPER"

hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + M", hl.dsp.exit())
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd(nav))
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd("flatpak run com.saivert.pwvucontrol"))
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("code"))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("pkill -9 -x 'qs|quickshell'; qs -d")) -- -9 : un arrêt normal peut planter et relancer un doublon
hl.bind(mainMod .. " + Tab", hl.dsp.exec_cmd("qs ipc call overview toggle"))
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd("qs ipc call clipboard toggle"))
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd("qs ipc call wallpaper toggle"))
hl.bind(mainMod .. " + Z", hl.dsp.exec_cmd([[hyprctl dispatch 'hl.dsp.focus({ window = "class:spotatui" })' | grep -qx ok || kitty --class spotatui spotatui]]))
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("~/scripts/lock.sh"))
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd("qs ipc call controls toggle"))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("qs ipc call dev toggle"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("~/scripts/capture.sh zone"))
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd("qs ipc call capture toggle"))
hl.bind("Print", hl.dsp.exec_cmd("~/scripts/capture.sh ecran"))
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.exec_cmd("kitty", { float = true, size = { 800, 500 } }))
hl.bind("SUPER + F", hl.dsp.window.fullscreen())

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

-- Move windows with mainMod + SHIFT + arrow keys
hl.bind(mainMod .. " + SHIFT + left", hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + up", hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + down", hl.dsp.window.move({ direction = "down" }))

-- Switch workspaces with mainMod + [0-9]
for i = 1, 10 do
    --local key = i % 10 -- 10 maps to key 0
    local key = i -1
    hl.bind(mainMod .. " + code:1" .. key,             hl.dsp.focus({ workspace = i}))
    hl.bind(mainMod .. " + SHIFT + code:1" .. key,     hl.dsp.window.move({ workspace = i }))
end

-- Special workspace (scratchpad)
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))

-- Scroll through existing workspaces with mainMod + scroll

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("~/scripts/volume.sh up"), { repeating = true, locked = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("~/scripts/volume.sh down"), { repeating = true, locked = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("~/scripts/volume.sh mute"), { repeating = true, locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("~/scripts/volume.sh micmute"), { repeating = true, locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { repeating = true, locked = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { repeating = true, locked = true })

-- Playerctl
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })