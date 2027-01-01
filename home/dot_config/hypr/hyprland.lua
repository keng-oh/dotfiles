-- Hyprland 設定(Lua)
-- 0.57.0 で hyprlang(hyprland.conf)のサポートが削除されたため、
-- 旧 hyprland.conf をそのまま移植したもの。
-- API: /usr/share/hypr/stubs/hl.meta.lua / https://wiki.hypr.land/configuring/

----------------
--- MONITORS ---
----------------

local mon_laptop = "desc:Sharp Corporation 0x15C3"
local mon_side   = "desc:Stargate Technology IPS28UHDRC65W demoset-1"
local mon_top    = "desc:IPS Inc. (Intellectual Property Solutions Inc.) 28I144UR-C65W"

hl.monitor({ output = mon_laptop, mode = "1920x1200@120", position = "0x1000",   scale = 1.2 })
hl.monitor({ output = mon_top,    mode = "3840x2160@60",  position = "1600x560", scale = 1.5 })
hl.monitor({ output = mon_side,   mode = "3840x2160@60",  position = "4160x0",   scale = 1.5, transform = 3 })
hl.monitor({ output = "",         mode = "preferred",     position = "auto",     scale = 1 })

------------------------
--- CATPPUCCIN MOCHA ---
------------------------

local c = {
    mauve    = "rgba(cba6f7ff)",
    blue     = "rgba(89b4faff)",
    surface1 = "rgba(45475aff)",
}

-------------------
--- ENVIRONMENT ---
-------------------

local runtime = os.getenv("XDG_RUNTIME_DIR")
hl.env("GNOME_KEYRING_CONTROL", runtime .. "/keyring")
hl.env("SSH_AUTH_SOCK", runtime .. "/keyring/ssh")

-- デスクトップ用の環境変数はここで定義する(ターミナルのシェルにも引き継がれる)。
-- LC_ALL を設定しない理由は dot_zshenv.tmpl を参照
hl.env("LANG", "ja_JP.UTF-8")

-- 日本語入力(fcitx5)
hl.env("GTK_IM_MODULE", "fcitx")
hl.env("QT_IM_MODULE", "fcitx")
hl.env("XMODIFIERS", "@im=fcitx")
hl.env("SDL_IM_MODULE", "fcitx")
hl.env("GLFW_IM_MODULE", "ibus")
hl.env("XCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Adwaita")
hl.env("GTK_THEME", "adw-gtk3-dark")
hl.env("COLOR_SCHEME", "prefer-dark")
hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("QT_QPA_PLATFORMTHEME", "gtk3")
-- Electronアプリ(Discord等)をネイティブWaylandで起動させる
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

-----------------
--- AUTOSTART ---
-----------------

hl.on("hyprland.start", function()
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets,pkcs11,ssh")
    hl.exec_cmd("waybar")
    hl.exec_cmd("swaync")
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("~/.config/hypr/scripts/set-wallpapers.sh")
    hl.exec_cmd("fcitx5 -d")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd("1password --silent")
    -- rootで動くGUI(rpi-imager等、pkexecで昇格するもの)がXWaylandに
    -- 接続できるよう許可する。無いと「Authorization required」で起動しない
    hl.exec_cmd("xhost +si:localuser:root")
end)

---------------------
--- LOOK AND FEEL ---
---------------------

hl.config({
    general = {
        gaps_in     = 5,
        gaps_out    = 6,
        border_size = 2,
        col = {
            active_border   = { colors = { c.mauve, c.blue }, angle = 45 },
            inactive_border = c.surface1,
        },
        resize_on_border = true,
        layout = "dwindle",
    },

    decoration = {
        rounding         = 12,
        active_opacity   = 1.0,
        inactive_opacity = 0.92,

        shadow = {
            enabled        = true,
            range          = 20,
            render_power   = 3,
            color          = "rgba(1e1e2ecc)",
            color_inactive = "rgba(1e1e2e88)",
        },

        blur = {
            enabled           = true,
            size              = 8,
            passes            = 2,
            new_optimizations = true,
            xray              = false,
            ignore_opacity    = true,
        },
    },

    animations = {
        enabled = true,
    },

    dwindle = {
        preserve_split = true,
        smart_split    = true,
    },

    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        mouse_move_enables_dpms  = true,
        key_press_enables_dpms   = true,
        focus_on_activate        = true,
    },

    -- XWaylandアプリ(Spotify等)がフラクショナルスケーリングでガビガビになるのを防ぐ
    xwayland = {
        force_zero_scaling = true,
    },

    input = {
        kb_layout    = "us",
        kb_options   = "altwin:swap_alt_win,ctrl:nocaps",
        follow_mouse = 1,
        sensitivity  = 0,

        touchpad = {
            natural_scroll = true,
            tap_to_click   = true,
            drag_lock      = true,
            scroll_factor  = 0.8,
        },
    },
})

hl.curve("easeOut",   { type = "bezier", points = { { 0.16, 1 },   { 0.3, 1 } } })
hl.curve("easeInOut", { type = "bezier", points = { { 0.87, 0 },   { 0.13, 1 } } })
hl.curve("overshot",  { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.curve("linear",    { type = "bezier", points = { { 0.0, 0.0 },  { 1.0, 1.0 } } })

hl.animation({ leaf = "windows",          enabled = true, speed = 4,  bezier = "overshot" })
hl.animation({ leaf = "windowsIn",        enabled = true, speed = 4,  bezier = "easeOut",   style = "slide" })
hl.animation({ leaf = "windowsOut",       enabled = true, speed = 3,  bezier = "easeInOut", style = "popin 80%" })
hl.animation({ leaf = "windowsMove",      enabled = true, speed = 3,  bezier = "easeOut" })
hl.animation({ leaf = "border",           enabled = true, speed = 6,  bezier = "linear" })
hl.animation({ leaf = "borderangle",      enabled = true, speed = 60, bezier = "linear",    style = "loop" })
hl.animation({ leaf = "fade",             enabled = true, speed = 4,  bezier = "easeOut" })
hl.animation({ leaf = "workspaces",       enabled = true, speed = 4,  bezier = "easeOut",   style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 4,  bezier = "easeOut",   style = "slide" })

-------------------
--- KEYBINDINGS ---
-------------------

local mod = "SUPER"
local terminal = "wezterm"
-- ランチャーは起動時IME-OFF、Super+Spaceで日本語切替可(スクリプト内コメント参照)
local launcher = "~/.config/hypr/scripts/launcher.sh"
local browser = "google-chrome-stable"
local filemanager = "dolphin"

local function key(k, mods)
    return (mods and (mods .. " + ") or "") .. k
end
local M       = mod
local MS      = mod .. " + SHIFT"
local MC      = mod .. " + CTRL"
local MA      = mod .. " + ALT"

-- description は cheatsheet.sh(Super+/ と縦バーの ? ボタン)の一覧に出る

-- アプリ起動
hl.bind(key("Return", M), hl.dsp.exec_cmd(terminal), { description = "ターミナル" })
hl.bind(key("R", M), hl.dsp.exec_cmd(launcher), { description = "ランチャー" })
hl.bind(key("B", M), hl.dsp.exec_cmd(browser), { description = "ブラウザ" })
hl.bind(key("E", M), hl.dsp.exec_cmd(filemanager), { description = "ファイルマネージャ" })
hl.bind(key("Q", M), hl.dsp.window.close(), { description = "ウィンドウを閉じる" })
hl.bind(key("M", M), hl.dsp.exit(), { description = "Hyprland を終了(ログアウト)" })
hl.bind(key("F", M), hl.dsp.window.fullscreen(), { description = "全画面" })
hl.bind(key("F", MS), hl.dsp.window.float({ action = "toggle" }), { description = "フローティング切替" })
hl.bind(key("P", M), hl.dsp.window.pseudo(), { description = "疑似タイル切替" })          -- dwindle
hl.bind(key("X", M), hl.dsp.layout("togglesplit"), { description = "分割方向を反転(横⇔縦)" })
hl.bind(key("S", M), hl.dsp.workspace.toggle_special("magic"), { description = "特殊ワークスペースを開閉" })
hl.bind(key("S", MS), hl.dsp.window.move({ workspace = "special:magic" }), { description = "特殊ワークスペースへ移す" })

-- クリップボード履歴
hl.bind(key("V", M), hl.dsp.exec_cmd("~/.config/hypr/scripts/clipboard-history.sh"), { description = "クリップボード履歴" })

-- ショートカット一覧 / AIチャット(縦バーのボタンと同じもの)
hl.bind(key("slash", M), hl.dsp.exec_cmd("~/.config/hypr/scripts/cheatsheet.sh"), { description = "ショートカット一覧" })
hl.bind(key("A", M), hl.dsp.exec_cmd("~/.config/hypr/scripts/ai-toggle.sh desktop"), { description = "AIチャット(Claude Desktop)" })
hl.bind(key("A", MS), hl.dsp.exec_cmd("~/.config/hypr/scripts/ai-toggle.sh code"), { description = "AIチャット(Claude Code)" })

-- vim キーの方向
local dirs = { H = "left", L = "right", K = "up", J = "down" }
local dir_names = { left = "左", right = "右", up = "上", down = "下" }

-- フォーカス移動 / ウィンドウ移動
for k, d in pairs(dirs) do
    hl.bind(key(k, M), hl.dsp.focus({ direction = d }), { description = dir_names[d] .. "のウィンドウへ" })
    hl.bind(key(k, MS), hl.dsp.window.move({ direction = d }), { description = "ウィンドウを" .. dir_names[d] .. "へ移動" })
end

-- ウィンドウを前後のワークスペースへ移動
hl.bind(key("H", MC), hl.dsp.window.move({ workspace = "-1" }), { description = "前のワークスペースへ移す" })
hl.bind(key("L", MC), hl.dsp.window.move({ workspace = "+1" }), { description = "次のワークスペースへ移す" })

-- ウィンドウリサイズ(リピート可)
hl.bind(key("H", MA), hl.dsp.window.resize({ x = -30, y = 0,   relative = true }), { repeating = true, description = "幅を縮める" })
hl.bind(key("L", MA), hl.dsp.window.resize({ x = 30,  y = 0,   relative = true }), { repeating = true, description = "幅を広げる" })
hl.bind(key("K", MA), hl.dsp.window.resize({ x = 0,   y = -30, relative = true }), { repeating = true, description = "高さを縮める" })
hl.bind(key("J", MA), hl.dsp.window.resize({ x = 0,   y = 30,  relative = true }), { repeating = true, description = "高さを広げる" })

-- ワークスペース切替(直前のワークスペースへ)
-- kb_optionsでAlt/Superを入れ替えているため、$mod(SUPER)はスペース左隣の物理キー。
-- Tabはウィンドウ切替に使うので、こちらはその真上のグレイヴキーに置く(Macの⌘`相当)
hl.bind(key("grave", M), hl.dsp.focus({ workspace = "previous" }), { description = "直前のワークスペースへ" })

-- ウィンドウ切替(ワークスペースをまたいで固定順に巡回)
-- 標準のcycle_nextは同一ワークスペース内しか回らないためスクリプトを使う
hl.bind(key("Tab", M), hl.dsp.exec_cmd("~/.config/hypr/scripts/alttab.sh next"), { description = "次のウィンドウ" })
hl.bind(key("Tab", MS), hl.dsp.exec_cmd("~/.config/hypr/scripts/alttab.sh prev"), { description = "前のウィンドウ" })

-- ウィンドウ一覧を中央に出して選択する(目で探したいとき用)
hl.bind(key("Tab", MC), hl.dsp.exec_cmd("~/.config/hypr/scripts/window-switcher.sh"), { description = "ウィンドウ一覧" })

-- ワークスペース切替 / ウィンドウをワークスペースへ移動(0 は 10)
for i = 1, 10 do
    local k = tostring(i % 10)
    hl.bind(key(k, M), hl.dsp.focus({ workspace = i }), { description = "ワークスペース " .. i .. " へ" })
    hl.bind(key(k, MS), hl.dsp.window.move({ workspace = i }), { description = "ワークスペース " .. i .. " へ移す" })
end

-- スクロールでワークスペース移動
hl.bind(key("mouse_down", M), hl.dsp.focus({ workspace = "e+1" }), { description = "次のワークスペースへ(スクロール)" })
hl.bind(key("mouse_up", M), hl.dsp.focus({ workspace = "e-1" }), { description = "前のワークスペースへ(スクロール)" })

-- マウスでウィンドウ操作
hl.bind(key("mouse:272", M), hl.dsp.window.drag(), { mouse = true, description = "ウィンドウを移動(左ドラッグ)" })
hl.bind(key("mouse:273", M), hl.dsp.window.resize(), { mouse = true, description = "ウィンドウをリサイズ(右ドラッグ)" })

-- wofi のメニュー(ランチャー・クリップボード履歴など)を、外側のクリックで閉じる。
-- wofi はキーボードフォーカスを占有するので、外をクリックしてもフォーカスが外れず、
-- wofi 自身の close_on_focus_loss は効かない。
-- 普段のクリックに影響しないよう、wofi が出ている間だけ有効にする
local wofi_click = hl.bind("mouse:272", function()
    local pos = hl.get_cursor_pos()
    if not pos then return end
    for _, l in ipairs(hl.get_layers({ namespace = "wofi" })) do
        local inside = pos.x >= l.x and pos.x < l.x + l.w and pos.y >= l.y and pos.y < l.y + l.h
        if not inside then hl.exec_cmd("kill " .. l.pid) end
    end
end, { non_consuming = true })
wofi_click:set_enabled(false)
hl.on("layer.opened", function(l)
    if l.namespace == "wofi" then wofi_click:set_enabled(true) end
end)
hl.on("layer.closed", function(l)
    if l.namespace == "wofi" then wofi_click:set_enabled(false) end
end)

-- スクリーンショット
local shot = "~/Pictures/Screenshots/$(date +%Y%m%d_%H%M%S).png"
hl.bind("Print", hl.dsp.exec_cmd("grimblast copysave area " .. shot), { description = "スクショ: 範囲選択" })
hl.bind(key("Print", M), hl.dsp.exec_cmd("grimblast copysave active " .. shot), { description = "スクショ: アクティブウィンドウ" })
hl.bind(key("Print", MS), hl.dsp.exec_cmd("grimblast copysave screen " .. shot), { description = "スクショ: 画面全体" })

-- 音量
local function el(desc)
    return { locked = true, repeating = true, description = desc }
end
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"), el("音量を上げる"))
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), el("音量を下げる"))
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { description = "ミュート切替" })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { description = "マイクのミュート切替" })
hl.bind("XF86AudioPlay",        hl.dsp.exec_cmd("playerctl play-pause"), { description = "再生 / 一時停止" })
hl.bind("XF86AudioNext",        hl.dsp.exec_cmd("playerctl next"), { description = "次の曲" })
hl.bind("XF86AudioPrev",        hl.dsp.exec_cmd("playerctl previous"), { description = "前の曲" })

-- 輝度
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set 5%+"), el("画面を明るく"))
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), el("画面を暗く"))

-- AIチャットは下の画面が見えるよう、余白を広く取って重ねる
for _, ws in ipairs({ "special:ai", "special:ai-code" }) do
    hl.workspace_rule({ workspace = ws, gaps_out = 100 })
end

--------------------
--- WINDOW RULES ---
--------------------

-- フローティング固定サイズ
hl.window_rule({ name = "float-nm-editor", match = { class = "^(nm-connection-editor)$" }, float = true })
hl.window_rule({ name = "float-blueman",   match = { class = "^(blueman-manager)$" },      float = true })
hl.window_rule({ name = "float-pavucontrol", match = { class = "^(pavucontrol)$" },        float = true })
hl.window_rule({ name = "pip", match = { title = "^(Picture-in-Picture)$" }, float = true, pin = true })

-- ダイアログ系
hl.window_rule({ name = "portal-gtk", match = { class = "^(xdg-desktop-portal-gtk)$" }, float = true, center = true })

-- polkit認証ダイアログ(rpi-imager等のroot権限要求時に出る)を
-- 見逃さないよう中央にフローティング表示する
hl.window_rule({
    name  = "polkit-dialog",
    match = { class = "^(polkit-gnome-authentication-agent-1)$" },
    float = true, center = true,
})
