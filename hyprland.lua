----------------
--- MONITORS ---
----------------

hl.monitor({
    output = "eDP-1",
    mode = "2880x1800@120",
    position = "0x0",
    scale = "auto",
})

hl.monitor({
    output = "DP-1",
    mode = "2560x1440@120",
    position = "auto-up",
    scale = 1.33,
})

-------------------
--- MY PROGRAMS ---
-------------------

local terminal = "foot"
local browser = "/opt/zen/zen -P"
local notes = "joplin"
local menu = "rofi -show drun"
local editor = "/usr/sbin/code --ozone-platform=wayland --unity-launch %F"
local explorer = "/usr/bin/thunar"
local volume = "/usr/bin/pavucontrol"
local workspace_overview = "/home/antonio/.config/hypr/scripts/workspace-overview.py"
local apply_plugin_config
local PLUGIN_CONFIG_RETRY_DELAY_MS = 500
local PLUGIN_CONFIG_MAX_ATTEMPTS = 20
local portal_environment_variables = table.concat({
    "WAYLAND_DISPLAY",
    "XDG_CURRENT_DESKTOP",
    "XDG_SESSION_DESKTOP",
    "XDG_SESSION_TYPE",
    "HYPRLAND_INSTANCE_SIGNATURE",
    "MOZ_ENABLE_WAYLAND",
    "ELECTRON_OZONE_PLATFORM_HINT",
}, " ")

-----------------
--- AUTOSTART ---
-----------------

hl.on("hyprland.start", function()
    hl.exec_cmd("systemctl --user import-environment " .. portal_environment_variables)
    hl.exec_cmd("dbus-update-activation-environment --systemd " .. portal_environment_variables)
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("pass-secret-service &")
    hl.exec_cmd("hyprpm reload")
    hl.timer(function()
        apply_plugin_config(1)
    end, { timeout = PLUGIN_CONFIG_RETRY_DELAY_MS, type = "oneshot" })
    hl.exec_cmd("swayosd-server")
    hl.exec_cmd('mpvpaper -o "no-audio --loop-playlist" DP-1 /home/antonio/Pictures/Wallpapers/luffy-kid-pirate-ship-one-piece-moewalls-com.mp4')
end)

-----------------------------
--- ENVIRONMENT VARIABLES ---
-----------------------------

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")

-----------------
--- KEYBINDS  ---
-----------------

local mainMod = "SUPER"

hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + SUPER_L", hl.dsp.exec_cmd("pkill rofi || " .. menu))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd(editor))
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd(volume))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(explorer))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd(notes))
hl.bind(mainMod .. " + Tab", hl.dsp.exec_cmd(workspace_overview))

hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + ESCAPE", hl.dsp.exit())
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ action = "toggle" }))

-- Allow resizing portal dialog
hl.bind("ALT + L", hl.dsp.window.resize({ x = 20, y = 0, relative = true }))
hl.bind("ALT + H", hl.dsp.window.resize({ x = -20, y = 0, relative = true }))
hl.bind("ALT + J", hl.dsp.window.resize({ x = 0, y = 20, relative = true }))
hl.bind("ALT + K", hl.dsp.window.resize({ x = 0, y = -20, relative = true }))

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

-- Swap the focused window with its neighbor.
hl.bind(mainMod .. " + CTRL + H", hl.dsp.window.swap({ direction = "l" }))
hl.bind(mainMod .. " + CTRL + J", hl.dsp.window.swap({ direction = "d" }))
hl.bind(mainMod .. " + CTRL + K", hl.dsp.window.swap({ direction = "u" }))
hl.bind(mainMod .. " + CTRL + L", hl.dsp.window.swap({ direction = "r" }))
hl.bind(mainMod .. " + CTRL + left", hl.dsp.window.swap({ direction = "l" }))
hl.bind(mainMod .. " + CTRL + down", hl.dsp.window.swap({ direction = "d" }))
hl.bind(mainMod .. " + CTRL + up", hl.dsp.window.swap({ direction = "u" }))
hl.bind(mainMod .. " + CTRL + right", hl.dsp.window.swap({ direction = "r" }))

-- Move the focused window and follow it to adjacent workspaces, including empty ones.
-- Hyprland 0.55: r includes empty workspaces, while m only targets non-empty workspaces on the monitor.
hl.bind(mainMod .. " + CTRL + SHIFT + H", hl.dsp.window.move({ workspace = "r-1", follow = true }))
hl.bind(mainMod .. " + CTRL + SHIFT + K", hl.dsp.window.move({ workspace = "r-1", follow = true }))
hl.bind(mainMod .. " + CTRL + SHIFT + L", hl.dsp.window.move({ workspace = "r+1", follow = true }))
hl.bind(mainMod .. " + CTRL + SHIFT + left", hl.dsp.window.move({ workspace = "r-1", follow = true }))
hl.bind(mainMod .. " + CTRL + SHIFT + up", hl.dsp.window.move({ workspace = "r-1", follow = true }))
hl.bind(mainMod .. " + CTRL + SHIFT + down", hl.dsp.window.move({ workspace = "r+1", follow = true }))
hl.bind(mainMod .. " + CTRL + SHIFT + right", hl.dsp.window.move({ workspace = "r+1", follow = true }))

-- Move focus to adjacent workspaces, including empty ones, without moving the active window.
hl.bind(mainMod .. " + CTRL + ALT + H", hl.dsp.focus({ workspace = "r-1" }))
hl.bind(mainMod .. " + CTRL + ALT + K", hl.dsp.focus({ workspace = "r-1" }))
hl.bind(mainMod .. " + CTRL + ALT + J", hl.dsp.focus({ workspace = "r+1" }))
hl.bind(mainMod .. " + CTRL + ALT + L", hl.dsp.focus({ workspace = "r+1" }))
hl.bind(mainMod .. " + CTRL + ALT + left", hl.dsp.focus({ workspace = "r-1" }))
hl.bind(mainMod .. " + CTRL + ALT + up", hl.dsp.focus({ workspace = "r-1" }))
hl.bind(mainMod .. " + CTRL + ALT + down", hl.dsp.focus({ workspace = "r+1" }))
hl.bind(mainMod .. " + CTRL + ALT + right", hl.dsp.focus({ workspace = "r+1" }))

-- Jump to an empty workspace on the focused monitor.
hl.bind(mainMod .. " + CTRL + E", hl.dsp.focus({ workspace = "emptynm" }))
hl.bind(mainMod .. " + CTRL + SHIFT + E", hl.dsp.window.move({ workspace = "emptynm", follow = true }))

-- Toggle floating state
hl.bind(mainMod .. " + CTRL + V", hl.dsp.window.float({ action = "toggle" }))

-- Toggle split orientation
hl.bind(mainMod .. " + CTRL + SHIFT + J", hl.dsp.layout("togglesplit")) -- dwindle

-- Capture a region and save it to your default screenshots folder
hl.bind("F12", hl.dsp.exec_cmd('hyprshot -m region && notify-send "Screenshot" "Region captured successfully"'))
hl.bind("ALT + F12", hl.dsp.exec_cmd('hyprshot -m window && notify-send "Screenshot" "Window captured successfully"'))
hl.bind("SHIFT + F12", hl.dsp.exec_cmd('hyprshot -m output && notify-send "Screenshot" "Output captured successfully"'))

-- Volume controls
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+ && swayosd-client --output-volume raise"), { repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- && swayosd-client --output-volume lower"), { repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle && swayosd-client --output-volume mute-toggle"))
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle && swayosd-client --input-volume mute-toggle"))

-- Brightness controls
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set 5%+ && swayosd-client --brightness raise"), { repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%- && swayosd-client --brightness lower"), { repeating = true })

-- Media controls
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"))
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"))
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"))

-------------------
--- MOUSE BINDS ---
-------------------

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
hl.bind(mainMod .. " + X", hl.dsp.window.resize(), { mouse = true })

-----------------------
--- PLUGIN SETTINGS ---
-----------------------

local function has_config_key(key)
    local _, err = hl.get_config(key)
    return err == nil
end

local function notify_missing_plugin_config(missing_keys)
    hl.exec_cmd('notify-send "Hyprland" "Plugin config keys not available: ' .. table.concat(missing_keys, ", ") .. '"')
end

function apply_plugin_config(attempt)
    attempt = attempt or 1
    local missing_keys = {}

    -- Plugin config keys only exist after the plugin has loaded.
    if has_config_key("plugin:hyprsplit:num_workspaces") then
        hl.config({
            ["plugin:hyprsplit:num_workspaces"] = 10,
        })
    else
        table.insert(missing_keys, "plugin:hyprsplit:num_workspaces")
    end

    if #missing_keys == 0 then
        return
    end

    if attempt >= PLUGIN_CONFIG_MAX_ATTEMPTS then
        notify_missing_plugin_config(missing_keys)
        return
    end

    hl.timer(function()
        apply_plugin_config(attempt + 1)
    end, { timeout = PLUGIN_CONFIG_RETRY_DELAY_MS, type = "oneshot" })
end

hl.on("config.reloaded", function()
    apply_plugin_config(1)
end)

---------------------
--- LOOK AND FEEL ---
---------------------

hl.config({
    general = {
        gaps_in = 2,
        gaps_out = 8,

        border_size = 0,

        -- Colori più soft e pastello
        col = {
            active_border = { colors = { "rgba(88ccffaa)", "rgba(99eeddaa)" }, angle = 45 },
            inactive_border = "rgba(44444466)",
        },

        resize_on_border = true,
        allow_tearing = false,
        layout = "dwindle",
    },

    decoration = {
        rounding = 12,

        active_opacity = 0.9,
        inactive_opacity = 0.5,

        shadow = {
            enabled = true,
            range = 8,
            render_power = 2,
            color = "rgba(00000044)",
            offset = { 0, 2 },
        },

        blur = {
            enabled = true,
            size = 5,
            passes = 2,
            vibrancy = 0.2,
            brightness = 1.0,
            noise = 0.02,
        },
    },

    animations = {
        enabled = false,
    },
})

hl.curve("easeOut", { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })
hl.curve("easeInOut", { type = "bezier", points = { { 0.42, 0 }, { 0.58, 1 } } })
hl.curve("softOut", { type = "bezier", points = { { 0.25, 0.46 }, { 0.45, 0.94 } } })
hl.curve("comfortable", { type = "bezier", points = { { 0.33, 0.85 }, { 0.56, 1 } } })

hl.animation({ leaf = "global", enabled = true, speed = 8, bezier = "comfortable" })
hl.animation({ leaf = "border", enabled = true, speed = 8, bezier = "easeOut" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 100, bezier = "comfortable", style = "loop" })

hl.animation({ leaf = "windows", enabled = true, speed = 6, bezier = "comfortable", style = "slide" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 10, bezier = "softOut", style = "popin 90%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 8, bezier = "easeInOut", style = "popin 90%" })

hl.animation({ leaf = "fadeIn", enabled = true, speed = 4, bezier = "easeOut" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 3, bezier = "easeInOut" })
hl.animation({ leaf = "fade", enabled = true, speed = 5, bezier = "comfortable" })

hl.animation({ leaf = "layers", enabled = true, speed = 5, bezier = "softOut" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "easeOut", style = "slide" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 3, bezier = "easeInOut", style = "slide" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 3, bezier = "easeOut" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 2, bezier = "easeInOut" })

hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "comfortable", style = "slide" })
hl.animation({ leaf = "workspacesIn", enabled = true, speed = 4, bezier = "softOut", style = "slidefade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 4, bezier = "easeInOut", style = "slidefade" })

hl.config({
    dwindle = {
        preserve_split = true,
    },

    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo = true,
    },
})

-------------
--- INPUT ---
-------------

hl.config({
    input = {
        kb_layout = "us",
        kb_variant = "",
        kb_model = "",
        kb_options = "caps:swapescape",
        kb_rules = "",

        follow_mouse = 1,

        sensitivity = 0,

        touchpad = {
            natural_scroll = true,
        },
    },
})

-- Hyprland 0.51+ gestures: right to next (n+1), left to previous (n-1), cycles within existing workspaces
hl.config({
    gestures = {
        workspace_swipe_distance = 20,
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace",
})
