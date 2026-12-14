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
    local function bind(k, desc, dispatcher, opts)
      local o = { description = desc }
      for name, v in pairs(opts or {}) do
        o[name] = v
      end
      hl.bind(k, dispatcher, o)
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

    -- Lid switch: closing the lid turns the laptop panel off (only when an external monitor
    -- is attached) and Hyprland moves its workspaces to the remaining monitor. Opening the
    -- lid re-applies the nwg-displays layout, which brings the panel and its workspaces back.
    local laptop = "eDP-1"
    local function has_external()
      local ok, mons = pcall(hl.get_monitors)
      if not ok or not mons then return false end
      for _, m in ipairs(mons) do
        if m.name ~= laptop then return true end
      end
      return false
    end
    bind("switch:on:Lid Switch", "Lid: Closed, disable the laptop screen when docked", function()
      if has_external() then hl.monitor({ output = laptop, disabled = true }) end
    end, { locked = true })
    bind("switch:off:Lid Switch", "Lid: Opened, re-enable the laptop screen", function()
      load_optional(home .. "/.config/hypr/monitors.lua")
    end, { locked = true })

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
      layout = { single_window_aspect_ratio = { 0, 0 } },
      master = { new_status = "master" },
      general = {
        gaps_in = 2,
        gaps_out = 4,
        border_size = 2,
      },
      decoration = {
        active_opacity = 0.8,
        inactive_opacity = 0.80,
        fullscreen_opacity = 1.0,
        rounding = 2,
        rounding_power = 4.0,
        blur = { enabled = true, size = 6, passes = 4 },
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

    -- Blur only the focused window. Blur only shows through translucent windows, so the
    -- active window is slightly see-through (active_opacity) and unfocused ones are not blurred.
    hl.window_rule({ name = "no-blur-unfocused", match = { class = ".*", focus = false }, no_blur = true })

    -- Zen is fully opaque here because Hyprland applies window opacity to its popups too.
    -- Zen makes its own main UI ~80% see-through instead, so extension popups stay solid
    -- (modules/zen).
    hl.window_rule({ name = "zen-opaque", match = { class = "^zen-beta$" }, opacity = "1.0 override 1.0 override" })

    -- Blur behind rofi menus (e.g. the see-through wallpaper picker band). ignore_alpha
    -- keeps fully transparent areas unblurred.
    hl.layer_rule({ name = "rofi-blur", match = { namespace = "^rofi$" }, blur = true, ignore_alpha = 0 })

    hl.device({ name = "epic-mouse-v1", sensitivity = -0.5 })

    -- Border colors from the wallpaper (matugen, see modules/misc/matugen)
    local ok, colors = pcall(dofile, home .. "/.cache/matugen/hyprland.lua")
    if ok and type(colors) == "table" then
      hl.config({
        general = {
          col = {
            active_border = colors.active_border,
            inactive_border = colors.inactive_border,
            -- pyprland scratchpads deny grouping, and Hyprland borders such windows with
            -- the nogroup colors (default pink), so theme those too
            nogroup_border = colors.inactive_border,
            nogroup_border_active = colors.active_border,
          },
        },
      })
    end

    ---------------------------------------------------------------- animations
    hl.curve("myBezier", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
    hl.curve("dropdownCurve", { type = "bezier", points = { { 0.34, 1.56 }, { 0.64, 1 } } })
    hl.animation({ leaf = "windows", enabled = true, speed = 3, bezier = "myBezier" })
    hl.animation({ leaf = "border", enabled = true, speed = 10, bezier = "default" })
    hl.animation({ leaf = "fade", enabled = true, speed = 10, bezier = "default" })
    hl.animation({ leaf = "workspaces", enabled = true, speed = 2, bezier = "default", style = "slidevert" })
    hl.animation({ leaf = "windowsMove", enabled = true, speed = 2, bezier = "dropdownCurve" })

    ---------------------------------------------------------------- mouse binds
    bind(keys(mod, "mouse:272"), "Mouse: Drag a window", hl.dsp.window.drag(), { mouse = true })
    bind(keys(mod, "Z"), "Mouse: Drag a window", hl.dsp.window.drag(), { mouse = true })
    bind(keys(mod, "X"), "Mouse: Resize a window", hl.dsp.window.resize(), { mouse = true })

    ---------------------------------------------------------------- windows & session
    bind(keys(mod, "Q"), "Windows: Close the window", exec(bin .. "dontkillsteam.sh"))
    bind(keys(alt, "F4"), "Windows: Close the window", exec(bin .. "dontkillsteam.sh"))
    bind(keys(mod, "Delete"), "Session: Exit Hyprland", hl.dsp.exit())
    bind(keys(mod, "W"), "Windows: Toggle floating", hl.dsp.window.float({ action = "toggle" }))
    bind(keys(mod, "G"), "Windows: Toggle window group (tabs)", hl.dsp.group.toggle())
    bind(keys(alt, "Return"), "Windows: Toggle fullscreen", hl.dsp.window.fullscreen())
    bind(keys(mod, "L"), "Session: Lock the screen", exec("hyprlock"))
    bind(keys(mod, "SHIFT", "F"), "Windows: Pin the window to all workspaces", exec(bin .. "windowpin.sh"))
    bind(keys(mod, "Backspace"), "Session: Power menu", exec("wlogout"))
    bind(keys(mod, "CTRL", alt, "Backspace"), "Windows: Center the floating window", exec(bin .. "center-window.sh"))

    ---------------------------------------------------------------- apps
    bind(keys(mod, "T"), "Apps: Terminal", exec("kitty"))
    bind(keys(mod, "Return"), "Apps: Terminal", exec("kitty"))
    bind(keys(mod, "E"), "Apps: File manager (yazi)", exec("kitty -e yazi"))
    bind(keys(mod, "C"), "Apps: Editor (nvim)", exec("kitty -e nvim"))
    bind(keys(mod, "F"), "Apps: Web browser (Zen)", exec("zen-beta"))
    bind(keys(mod, alt, "T"), "Apps: Floating scratchpad terminal", exec("pypr toggle term"))
    bind(keys(mod, alt, "Return"), "Apps: Floating scratchpad terminal", exec("pypr toggle term"))

    bind(keys(mod, "A"), "Apps: Application launcher", exec("pkill -x rofi || " .. bin .. "rofilaunch.sh d"))
    bind(keys(mod, "Tab"), "Apps: Window switcher", exec("pkill -x rofi || " .. bin .. "rofilaunch.sh w"))
    bind(keys(mod, "SHIFT", "E"), "Apps: File search", exec("pkill -x rofi || " .. bin .. "rofilaunch.sh f"))

    bind(keys(mod, "V"), "Apps: Clipboard history", exec(home .. "/.dotfiles/scripts/cliphist-paste.sh"))
    bind(keys("CTRL", "SHIFT", "Escape"), "Apps: System monitor (btop)", exec("kitty -e btop -t"))
    bind(keys(mod, "B"), "Apps: Toggle the status bar", exec("sh -c 'systemctl --user is-active waybar && systemctl --user stop waybar || systemctl --user start waybar'"))
    bind(keys(mod, "SHIFT", "B"), "Apps: Toggle the app dock", exec("sh -c 'systemctl --user is-active nwg-dock && systemctl --user stop nwg-dock || systemctl --user start nwg-dock'"))
    bind(keys(mod, "K"), "Apps: Show this keybind list", exec(bin .. "keybinds_hint.sh"))
    bind(keys(mod, alt, "A"), "Apps: Android emulator", exec("android-emulator"))
    bind(keys(mod, alt, "W"), "Apps: Windows 11 VM", exec("windows-vm"))
    bind(keys(mod, "N"), "Apps: Notification center", exec("swaync-client -t"))

    ---------------------------------------------------------------- media & hardware keys
    bind("F10", "Media: Mute / unmute volume", exec(bin .. "volumecontrol.sh -o m"))
    bind("F11", "Media: Volume down", exec(bin .. "volumecontrol.sh -o d"))
    bind("F12", "Media: Volume up", exec(bin .. "volumecontrol.sh -o i"))
    bind("XF86AudioMute", "Media: Mute / unmute volume", exec(bin .. "volumecontrol.sh -o m"))
    bind("XF86AudioLowerVolume", "Media: Volume down", exec(bin .. "volumecontrol.sh -o d"))
    bind("XF86AudioRaiseVolume", "Media: Volume up", exec(bin .. "volumecontrol.sh -o i"))
    bind("XF86AudioPlay", "Media: Play / pause", exec("playerctl play-pause"))
    bind("XF86AudioNext", "Media: Next track", exec("playerctl next"))
    bind("XF86AudioPrev", "Media: Previous track", exec("playerctl previous"))
    bind("XF86MonBrightnessUp", "Media: Brightness up", exec(bin .. "brightnesscontrol.sh i"))
    bind("XF86MonBrightnessDown", "Media: Brightness down", exec(bin .. "brightnesscontrol.sh d"))

    ---------------------------------------------------------------- screenshots, wallpaper, gamemode
    bind(keys(mod, "P"), "Screenshot: Select an area", exec(bin .. "screenshot.sh s"))
    bind(keys(mod, "CTRL", "P"), "Screenshot: Freeze screen, then select an area", exec(bin .. "screenshot.sh sf"))
    bind(keys(mod, alt, "P"), "Screenshot: Current monitor", exec(bin .. "screenshot.sh m"))
    bind("Print", "Screenshot: All monitors", exec(bin .. "screenshot.sh p"))

    bind(keys(mod, alt, "G"), "Session: Toggle game mode", exec(bin .. "gamemode.sh"))
    bind(keys(mod, alt, "Right"), "Wallpaper: Next wallpaper", exec(bin .. "set-wallpaper.sh next"))
    bind(keys(mod, alt, "Left"), "Wallpaper: Previous wallpaper", exec(bin .. "set-wallpaper.sh prev"))
    bind(keys(mod, "SHIFT", "W"), "Wallpaper: Pick a wallpaper", exec(bin .. "set-wallpaper.sh rofi"))

    ---------------------------------------------------------------- focus, resize, move
    bind(keys(mod, "Left"), "Focus: Move focus left", hl.dsp.focus({ direction = "left" }))
    bind(keys(mod, "Right"), "Focus: Move focus right", hl.dsp.focus({ direction = "right" }))
    bind(keys(mod, "Up"), "Focus: Move focus up", hl.dsp.focus({ direction = "up" }))
    bind(keys(mod, "Down"), "Focus: Move focus down", hl.dsp.focus({ direction = "down" }))
    bind(keys(alt, "Tab"), "Focus: Move focus down", hl.dsp.focus({ direction = "down" }))

    -- Swap the focused tiled window with its neighbour
    bind(keys(mod, "CTRL", "Left"), "Move: Move the window left", hl.dsp.window.move({ direction = "left" }))
    bind(keys(mod, "CTRL", "Right"), "Move: Move the window right", hl.dsp.window.move({ direction = "right" }))
    bind(keys(mod, "CTRL", "Up"), "Move: Move the window up", hl.dsp.window.move({ direction = "up" }))

    bind(keys(mod, "CTRL", "Down"), "Workspaces: Go to the first empty workspace", hl.dsp.focus({ workspace = "empty" }))

    -- repeating: holding the keys keeps resizing
    local hold = { repeating = true }
    bind(keys(mod, "SHIFT", "Right"), "Resize: Grow the window wider", hl.dsp.window.resize({ x = 30, y = 0, relative = true }), hold)
    bind(keys(mod, "SHIFT", "Left"), "Resize: Make the window narrower", hl.dsp.window.resize({ x = -30, y = 0, relative = true }), hold)
    bind(keys(mod, "SHIFT", "Up"), "Resize: Make the window shorter", hl.dsp.window.resize({ x = 0, y = -30, relative = true }), hold)
    bind(keys(mod, "SHIFT", "Down"), "Resize: Make the window taller", hl.dsp.window.resize({ x = 0, y = 30, relative = true }), hold)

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
    bind(keys(mod, "SHIFT", "minus"), "Resize: Shrink the window by 30%", resize_by(-0.3))
    bind(keys(mod, "SHIFT", "equal"), "Resize: Grow the window by 30%", resize_by(0.3))

    -- Nudge a floating window by 40px
    local nudge = {
      Left = { -40, 0, "left" },
      Right = { 40, 0, "right" },
      Up = { 0, -40, "up" },
      Down = { 0, 40, "down" },
    }
    for dir, n in pairs(nudge) do
      bind(
        keys(mod, "SHIFT", "CTRL", dir),
        "Move: Nudge the floating window " .. n[3],
        hl.dsp.window.move({ x = n[1], y = n[2], relative = true }),
        hold
      )
    end

    -- Hide / show the floating windows on the current workspace. Floating windows always draw
    -- above tiled ones, so this is how to get at a tiled window underneath. Hidden windows wait
    -- in a special workspace and return to the workspace they came from.
    local hidden_floats = {}
    local function toggle_floating_windows()
      local ws = hl.get_active_workspace()
      if not ws then
        return
      end
      local name = ws.name
      local saved = hidden_floats[name]
      if saved and #saved > 0 then
        for _, w in ipairs(saved) do
          pcall(function()
            hl.dispatch(hl.dsp.window.move({ workspace = name, follow = false, window = w }))
          end)
        end
        hidden_floats[name] = nil
        return
      end
      local found = {}
      for _, w in ipairs(hl.get_windows()) do
        if w.floating and w.workspace and w.workspace.name == name then
          found[#found + 1] = w
        end
      end
      for _, w in ipairs(found) do
        hl.dispatch(hl.dsp.window.move({ workspace = "special:floatstash", follow = false, window = w }))
      end
      if #found > 0 then
        hidden_floats[name] = found
      end
    end
    bind(keys(mod, "CTRL", "W"), "Windows: Hide / show floating windows", toggle_floating_windows)

    ---------------------------------------------------------------- workspaces
    for i = 1, 10 do
      local key = tostring(i % 10)
      bind(keys(mod, key), "Workspaces: Go to workspace " .. i, hl.dsp.focus({ workspace = i }))
      bind(keys(mod, "SHIFT", key), "Workspaces: Move the window to workspace " .. i, hl.dsp.window.move({ workspace = i }))
      bind(keys(mod, alt, key), "Workspaces: Send the window to workspace " .. i .. " (stay here)", hl.dsp.window.move({ workspace = i, follow = false }))
    end

    bind(keys(mod, alt, "S"), "Workspaces: Send the window to the special workspace", hl.dsp.window.move({ workspace = "special", follow = false }))
    bind(keys(mod, "S"), "Workspaces: Toggle the special workspace", hl.dsp.workspace.toggle_special())
    bind(keys(mod, "J"), "Windows: Toggle split direction", hl.dsp.layout("togglesplit"))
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
