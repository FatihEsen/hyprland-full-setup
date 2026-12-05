local home = os.getenv("HOME")
package.path = package.path .. ";" .. home .. "/.config/hypr/?.lua"
local mocha = require("mocha")

-- Compatibility for IPC commands (Waybar / hyprctl / hypridle)
workspace = function(arg)
    return hl.dsp.focus({ workspace = tostring(arg) })
end

dpms = function(arg)
    local action = "off"
    local mon = nil
    if type(arg) == "table" then
        action = arg.action or arg.state or arg[1] or "off"
        mon = arg.monitor or arg[2]
    elseif type(arg) == "boolean" then
        action = arg and "on" or "off"
    elseif arg ~= nil then
        action = tostring(arg):lower()
    end
    local opts = { action = action }
    if mon then opts.monitor = mon end
    return hl.dsp.dpms(opts)
end

-- Değişkenler
local mainMod = "SUPER"
local browser = "firefox"
local fileManager = "thunar"
local terminal = "kitty"
local menu = "wofi --show drun -I"
local screenshotDir = home .. "/Resimler/Screenshots"

-- Monitör
hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = 1,
})

-- Ortam Değişkenleri (Environment Variables)
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("HYPRCURSOR_SIZE", "24")

-- Ana Yapılandırma (Core Config)
hl.config({
    debug = {
        disable_logs = false,
    },
    input = {
        kb_layout = "tr",
        follow_mouse = 1,
        sensitivity = 0,
        numlock_by_default = true,
        touchpad = {
            natural_scroll = true,
        },
    },
    general = {
        gaps_in = 4,
        gaps_out = 6,
        border_size = 2,
        col = {
            active_border = mocha.mauve,
            inactive_border = mocha.surface0,
        },
        layout = "dwindle",
        allow_tearing = false,
    },
    decoration = {
        rounding = 8,
        active_opacity = 1.0,
        inactive_opacity = 0.92,
        dim_inactive = true,
        dim_strength = 0.1,
        blur = {
            enabled = true,
            size = 6,
            passes = 3,
            xray = true,
            popups = true,
        },
        shadow = {
            enabled = true,
            range = 25,
            render_power = 3,
            color = "rgba(1a1a1aee)",
        },
    },
    animations = {
        enabled = true,
    },
    dwindle = {
        preserve_split = true,
    },
    misc = {
        disable_hyprland_logo = false,
        force_default_wallpaper = 0,
        vrr = 1,
        key_press_enables_dpms = true,
        mouse_move_enables_dpms = true,
    },
})

-- Jestler (Gestures)
hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace",
})

hl.gesture({
    fingers = 3,
    direction = "up",
    action = function()
        hl.exec_cmd(home .. "/.local/bin/scratchpad")
    end,
})

-- Animasyon Eğrileri
hl.curve("mainCurve", { type = "bezier", points = { {0.05, 0.9}, {0.1, 1.05} } })
hl.curve("easeOutExpo", { type = "bezier", points = { {0.16, 1}, {0.3, 1} } })
hl.curve("overshot", { type = "bezier", points = { {0.13, 0.99}, {0.29, 1.1} } })

hl.animation({ leaf = "windows", enabled = true, speed = 5, bezier = "overshot", style = "popin 80%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 5, bezier = "easeOutExpo", style = "popin 80%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 5, bezier = "mainCurve" })
hl.animation({ leaf = "border", enabled = true, speed = 8, bezier = "default" })
hl.animation({ leaf = "fade", enabled = true, speed = 5, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "mainCurve", style = "slide" })

-- Mouse Kısayolları (Mouse Binds)
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "m+1" }), { mouse = true })
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "m-1" }), { mouse = true })
hl.bind("mouse:280", hl.dsp.exec_cmd(home .. "/.config/hypr/scripts/autoclick.sh"))

-- Uygulama ve Kısayol Bağlantıları (Keybinds)
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + G", hl.dsp.exec_cmd("google-chrome-stable"))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = 0 }))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + Y", hl.dsp.window.pin())
hl.bind(mainMod .. " + X", hl.dsp.exec_cmd(home .. "/.local/bin/hyprlock-wrapper"))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("swaync-client -t"))
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd("kitty --class quicknotes -e nvim ~/quicknotes.md"))
hl.bind(mainMod .. " + H", hl.dsp.exec_cmd("cliphist list | wofi --dmenu | cliphist decode | wl-copy"))
hl.bind(mainMod .. " + U", hl.dsp.exec_cmd(home .. "/.local/bin/scratchpad"))

hl.bind(mainMod .. " + SHIFT + N", hl.dsp.exec_cmd("swaync-client -C"))
hl.bind(mainMod .. " + SHIFT + H", hl.dsp.exec_cmd('cliphist wipe && notify-send "Pano Geçmişi Silindi"'))
hl.bind(mainMod .. " + SHIFT + U", hl.dsp.exec_cmd("kitty --class scratchpad"))
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd(home .. "/.local/bin/launch-waybar.sh"))

-- Pencere Taşıma ve Odaklama
hl.bind(mainMod .. " + SHIFT + left", hl.dsp.exec_raw("movewindow l"))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.exec_raw("movewindow r"))
hl.bind(mainMod .. " + SHIFT + up", hl.dsp.exec_raw("movewindow u"))
hl.bind(mainMod .. " + SHIFT + down", hl.dsp.exec_raw("movewindow d"))

hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "l" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "r" }))
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "u" }))
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "d" }))

hl.bind(mainMod .. " + Tab", hl.dsp.focus({ workspace = "m+1" }))
hl.bind(mainMod .. " + SHIFT + Tab", hl.dsp.focus({ workspace = "m-1" }))

-- Çalışma Alanları (Workspaces)
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.exec_cmd(home .. "/.local/bin/hypr-silent-move.py " .. i))
end

-- Ekran Görüntüsü Kısayolları
hl.bind("Print", hl.dsp.exec_cmd('mkdir -p "' .. screenshotDir .. '" && grim - | tee "' .. screenshotDir .. '/$(date +\'%Y%m%d_%H%M%S.png\')" | wl-copy && notify-send "Tam Ekran Kaydedildi"'))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd('mkdir -p "' .. screenshotDir .. '" && grim -g "$(slurp)" - | tee "' .. screenshotDir .. '/$(date +\'%Y%m%d_%H%M%S.png\')" | wl-copy && notify-send "Seçili Alan Kaydedildi"'))

-- Medya ve Ses Tuşları
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"), { repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set +5%"), { repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), { repeating = true })

hl.bind("XF86ScreenSaver", hl.dsp.exec_cmd(home .. "/.local/bin/hyprlock-wrapper"), { locked = true })
hl.bind("switch:on:Lid Switch", hl.dsp.exec_cmd(home .. "/.local/bin/hyprlock-wrapper"), { locked = true })
hl.bind("XF86PowerOff", hl.dsp.exec_cmd(home .. "/.local/bin/hyprlock-wrapper"), { locked = true })

hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

hl.bind("SUPER + M", hl.dsp.exec_cmd(home .. "/.local/bin/toggle-lock-music"), { locked = true })

-- Güç Menüsü
hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd(home .. "/.local/bin/powermenu"))

-- Window Rules
hl.window_rule({
    match = { class = "^thunar$" },
    float = true,
    size = "75% 85%",
    center = true,
})

hl.window_rule({
    match = { class = "^pavucontrol$" },
    float = true,
})

hl.window_rule({
    match = { class = "^blueman-manager$" },
    float = true,
})

hl.window_rule({
    match = { class = "^quicknotes$" },
    float = true,
    size = "60% 70%",
    center = true,
})

hl.window_rule({
    match = { class = "^scratchpad$" },
    workspace = "special:scratchpad",
    float = true,
    size = "80% 80%",
    center = true,
})

-- Otomatik Başlatma (Autostart)
hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP=Hyprland")
    hl.exec_cmd(home .. "/.local/bin/set-gtk-theme.sh")
    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
    hl.exec_cmd("swaync")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("libinput-gestures")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("wl-clip-persist --clipboard regular")
    hl.exec_cmd(home .. "/.local/bin/launch-waybar.sh")
    hl.exec_cmd("python3 " .. home .. "/.config/swaync/scripts/status_monitor.py")
    hl.exec_cmd("ydotoold")
    -- Güç tuşunu logind'in kapatma davranışından alıp Hyprland'e bırak (kısa basış = kilit)
    hl.exec_cmd("systemd-inhibit --what=handle-power-key --who=hyprland --why='Güç tuşu yönetimi Hyprland için ayrıldı' --mode=block sleep infinity")
    hl.exec_cmd(home .. "/.local/bin/blender-filedlg-fix")
    hl.exec_cmd(home .. "/.local/bin/bt-autoconnect.sh --startup")
end)
