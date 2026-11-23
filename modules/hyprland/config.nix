{ pkgs, osConfig, ... }:
let
  # Main modifier from the host (my.modKey). When it is ALT, binds that used ALT as a
  # second modifier use SUPER instead, so the two swap roles and no binds collide.
  mod = osConfig.my.modKey;
  alt = if mod == "ALT" then "SUPER" else "ALT";
  # Alt+Shift switches keyboard layout, which would fire on every mod+Shift bind when the
  # modifier is ALT. Switch with both Shift keys instead.
  layoutToggle = if mod == "ALT" then "grp:shifts_toggle" else "grp:alt_shift_toggle";
in
{
  wayland.windowManager.hyprland.extraConfig = ''
    local home = os.getenv("HOME")
    local bin = home .. "/.local/share/bin/"
    local mod = "${mod}"
    local alt = "${alt}"

    local exec = hl.dsp.exec_cmd
    local function keys(...)
      return table.concat({ ... }, " + ")
    end
    local function bind(k, dispatcher, opts)
      hl.bind(k, dispatcher, opts)
    end

    -- Optional per-machine Lua files, e.g. monitor layout
    local function load_optional(path)
      local f = io.open(path, "r")
      if f then
        f:close()
        dofile(path)
      end
    end

    ---------------------------------------------------------------- startup
    hl.on("hyprland.start", function()
      hl.exec_cmd("${pkgs.awww}/bin/awww-daemon")
      hl.exec_cmd("nm-applet --indicator")
      -- after a short wait so awww-daemon is up
      hl.exec_cmd("sleep 1; " .. bin .. "set-wallpaper.sh current")
      hl.exec_cmd("${pkgs.pyprland}/bin/pypr")
    end)

    hl.env("PATH", (os.getenv("PATH") or "") .. ":" .. home .. "/.local/share/bin")

    ---------------------------------------------------------------- monitors
    hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
    load_optional(home .. "/.config/hypr/monitors.lua")
    load_optional(home .. "/.config/hypr/workspaces.lua")

    ---------------------------------------------------------------- options
    hl.config({
      input = {
        kb_layout = "us,us",
        kb_variant = ",dvorak",
        kb_options = "${layoutToggle}",
        follow_mouse = 1,
        sensitivity = 0,
        force_no_accel = true,
        numlock_by_default = true,
        touchpad = { natural_scroll = false },
      },
      dwindle = { preserve_split = true },
      layout = { single_window_aspect_ratio = { 1, 1 } },
      master = { new_status = "master" },
      general = {
        gaps_in = 2,
        gaps_out = 4,
        border_size = 2,
      },
      decoration = {
        active_opacity = 0.98,
        inactive_opacity = 0.80,
        fullscreen_opacity = 1.0,
        rounding = 0,
        blur = { enabled = false, size = 6, passes = 4 },
      },
      animations = { enabled = true },
      misc = {
        vrr = 0,
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0,
      },
      xwayland = { force_zero_scaling = true },
    })

    hl.device({ name = "epic-mouse-v1", sensitivity = -0.5 })

    -- Border colors from the wallpaper (matugen, see modules/misc/matugen)
    local ok, colors = pcall(dofile, home .. "/.cache/matugen/hyprland.lua")
    if ok and type(colors) == "table" then
      hl.config({ general = { col = { active_border = colors.active_border, inactive_border = colors.inactive_border } } })
    end

    ---------------------------------------------------------------- animations
    hl.curve("myBezier", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
    hl.curve("dropdownCurve", { type = "bezier", points = { { 0.34, 1.56 }, { 0.64, 1 } } })
    hl.animation({ leaf = "windows", enabled = true, speed = 3, bezier = "myBezier" })
    hl.animation({ leaf = "border", enabled = true, speed = 10, bezier = "default" })
    hl.animation({ leaf = "fade", enabled = true, speed = 10, bezier = "default" })
    hl.animation({ leaf = "workspaces", enabled = true, speed = 2, bezier = "default" })
    hl.animation({ leaf = "windowsMove", enabled = true, speed = 2, bezier = "dropdownCurve" })

    ---------------------------------------------------------------- mouse binds
    bind(keys(mod, "mouse:272"), hl.dsp.window.drag(), { mouse = true })
    bind(keys(mod, "Z"), hl.dsp.window.drag(), { mouse = true })
    bind(keys(mod, "X"), hl.dsp.window.resize(), { mouse = true })

    ---------------------------------------------------------------- windows & session
    bind(keys(mod, "Q"), exec(bin .. "dontkillsteam.sh"))
    bind(keys(alt, "F4"), exec(bin .. "dontkillsteam.sh"))
    bind(keys(mod, "Delete"), hl.dsp.exit())
    bind(keys(mod, "W"), hl.dsp.window.float({ action = "toggle" }))
    bind(keys(mod, "G"), hl.dsp.group.toggle())
    bind(keys(alt, "Return"), hl.dsp.window.fullscreen())
    bind(keys(mod, "L"), exec("hyprlock"))
    bind(keys(mod, "SHIFT", "F"), exec(bin .. "windowpin.sh"))
    bind(keys(mod, "Backspace"), exec("wlogout"))
    bind(keys(mod, "CTRL", alt, "Backspace"), exec(bin .. "center-window.sh"))

    ---------------------------------------------------------------- apps
    bind(keys(mod, "T"), exec("kitty"))
    bind(keys(mod, "Return"), exec("kitty"))
    bind(keys(mod, "E"), exec("kitty -e yazi"))
    bind(keys(mod, "C"), exec("kitty -e nvim"))
    bind(keys(mod, "F"), exec("firefox"))
    bind(keys(mod, alt, "T"), exec("pypr toggle term"))

    bind(keys(mod, "A"), exec("pkill -x rofi || " .. bin .. "rofilaunch.sh d"))
    bind(keys(mod, "Tab"), exec("pkill -x rofi || " .. bin .. "rofilaunch.sh w"))
    bind(keys(mod, "SHIFT", "E"), exec("pkill -x rofi || " .. bin .. "rofilaunch.sh f"))

    bind(keys(mod, "V"), exec(home .. "/.dotfiles/scripts/cliphist-paste.sh"))
    bind(keys("CTRL", "SHIFT", "Escape"), exec("kitty -e btop -t"))
    bind(keys(mod, "B"), exec("sh -c 'systemctl --user is-active waybar && systemctl --user stop waybar || systemctl --user start waybar'"))
    bind(keys(mod, "K"), exec(bin .. "keybinds_hint.sh"))
    bind(keys(mod, alt, "A"), exec("android-emulator"))
    bind(keys(mod, "N"), exec("swaync-client -t"))

    ---------------------------------------------------------------- media & hardware keys
    bind("F10", exec(bin .. "volumecontrol.sh -o m"))
    bind("F11", exec(bin .. "volumecontrol.sh -o d"))
    bind("F12", exec(bin .. "volumecontrol.sh -o i"))
    bind("XF86AudioMute", exec(bin .. "volumecontrol.sh -o m"))
    bind("XF86AudioLowerVolume", exec(bin .. "volumecontrol.sh -o d"))
    bind("XF86AudioRaiseVolume", exec(bin .. "volumecontrol.sh -o i"))
    bind("XF86AudioPlay", exec("playerctl play-pause"))
    bind("XF86AudioNext", exec("playerctl next"))
    bind("XF86AudioPrev", exec("playerctl previous"))
    bind("XF86MonBrightnessUp", exec(bin .. "brightnesscontrol.sh i"))
    bind("XF86MonBrightnessDown", exec(bin .. "brightnesscontrol.sh d"))

    ---------------------------------------------------------------- screenshots, wallpaper, gamemode
    bind(keys(mod, "P"), exec(bin .. "screenshot.sh s"))
    bind(keys(mod, "CTRL", "P"), exec(bin .. "screenshot.sh sf"))
    bind(keys(mod, alt, "P"), exec(bin .. "screenshot.sh m"))
    bind("Print", exec(bin .. "screenshot.sh p"))

    bind(keys(mod, alt, "G"), exec(bin .. "gamemode.sh"))
    bind(keys(mod, alt, "Right"), exec(bin .. "set-wallpaper.sh next"))
    bind(keys(mod, alt, "Left"), exec(bin .. "set-wallpaper.sh prev"))
    bind(keys(mod, "SHIFT", "W"), exec(bin .. "set-wallpaper.sh rofi"))

    ---------------------------------------------------------------- focus, resize, move
    bind(keys(mod, "Left"), hl.dsp.focus({ direction = "left" }))
    bind(keys(mod, "Right"), hl.dsp.focus({ direction = "right" }))
    bind(keys(mod, "Up"), hl.dsp.focus({ direction = "up" }))
    bind(keys(mod, "Down"), hl.dsp.focus({ direction = "down" }))
    bind(keys(alt, "Tab"), hl.dsp.focus({ direction = "down" }))

    bind(keys(mod, "CTRL", "Down"), hl.dsp.focus({ workspace = "empty" }))

    bind(keys(mod, "SHIFT", "Right"), hl.dsp.window.resize({ x = 30, y = 0, relative = true }))
    bind(keys(mod, "SHIFT", "Left"), hl.dsp.window.resize({ x = -30, y = 0, relative = true }))
    bind(keys(mod, "SHIFT", "Up"), hl.dsp.window.resize({ x = 0, y = -30, relative = true }))
    bind(keys(mod, "SHIFT", "Down"), hl.dsp.window.resize({ x = 0, y = 30, relative = true }))

    -- Grow or shrink the active window by a fraction of its size
    local function resize_by(fraction)
      return function()
        local w = hl.get_active_window()
        if not w then
          return
        end
        local sx, sy = w.size.x or w.size[1], w.size.y or w.size[2]
        hl.dispatch(hl.dsp.window.resize({
          x = math.floor(sx * fraction),
          y = math.floor(sy * fraction),
          relative = true,
        }))
      end
    end
    bind(keys(mod, "SHIFT", "minus"), resize_by(-0.3))
    bind(keys(mod, "SHIFT", "equal"), resize_by(0.3))

    for dir, arg in pairs({ Left = "l", Right = "r", Up = "u", Down = "d" }) do
      bind(keys(mod, "SHIFT", "CTRL", dir), exec(bin .. "move-floating.sh " .. arg))
    end

    ---------------------------------------------------------------- workspaces
    for i = 1, 10 do
      local key = tostring(i % 10)
      bind(keys(mod, key), hl.dsp.focus({ workspace = i }))
      bind(keys(mod, "SHIFT", key), hl.dsp.window.move({ workspace = i }))
      bind(keys(mod, alt, key), hl.dsp.window.move({ workspace = i, follow = false }))
    end

    bind(keys(mod, alt, "S"), hl.dsp.window.move({ workspace = "special", follow = false }))
    bind(keys(mod, "S"), hl.dsp.workspace.toggle_special())
    bind(keys(mod, "J"), hl.dsp.layout("togglesplit"))
  '';

  systemd.user.services.cliphist-watcher = {
    Unit = {
      Description = "Wayland clipboard watcher for cliphist";
      PartOf = [ "hyprland-session.target" ];
      After = [ "hyprland-session.target" ];
    };

    Service = {
      ExecStart = "/run/current-system/sw/bin/wl-paste --watch /run/current-system/sw/bin/cliphist store";
      Restart = "always";
      RestartSec = 1;
    };

    Install.WantedBy = [ "hyprland-session.target" ];
  };
}
