{
  config,
  pkgs,
  ...
}: let
  # Single kitty process (like Safari): new terminals open as OS windows of the
  # running instance, so cmd+` cycles them and cmd+1..9 switches tabs.
  # The first launch goes through `open` so LaunchServices (not skhd) owns kitty.
  # New windows take half the focused screen's width, centered, at full height
  # (below the menu bar). kitty only takes pixel sizes/positions, so compute them here.
  kitty1 = pkgs.writeShellScript "kitty1" ''
    geom=$(osascript -l JavaScript -e '
      ObjC.import("AppKit");
      const primary = $.NSScreen.screens.objectAtIndex(0).frame;
      const v = $.NSScreen.mainScreen.visibleFrame;
      const w = Math.round(v.size.width / 2), h = Math.round(v.size.height);
      const x = Math.round(v.origin.x + (v.size.width - w) / 2);
      const y = Math.round(primary.size.height - (v.origin.y + v.size.height));
      `-o initial_window_width=''${w} -o initial_window_height=''${h} --position ''${x}x''${y}`;
    ')
    if pgrep -qx kitty; then
      exec kitty -1 -d ~ $geom "$@"
    else
      exec open -na kitty --args -1 -d ~ $geom "$@"
    fi
  '';
in {
  imports = [./yabai.nix];

  # Use the same yabai package as the Home Manager LaunchAgent.
  launchd.agents.skhd.config.EnvironmentVariables.PATH = "${pkgs.yabai}/bin:${config.home.profileDirectory}/bin:/usr/bin:/bin:/usr/sbin:/sbin";

  # skhd watches the resolved store path of skhdrc, so it never notices a switch on its own
  xdg.configFile."skhd/skhdrc".onChange = "${config.services.skhd.package}/bin/skhd --reload || true";

  services.skhd = {
    enable = true;

    config = ''
      # ── Navigation ──────────────────────────────────────────────────────────────
      # alt - h : skhd -k "left"
      ctrl + alt - h : skhd -k "ctrl - left"
      # alt - l : skhd -k "right"
      ctrl + alt - l : skhd -k "ctrl - right"
      alt - j : skhd -k "down"
      alt - k : skhd -k "up"
      alt - b : skhd -k "home"
      alt - n : skhd -k "end"

      alt - return : skhd -k "alt - return"
      alt - space  : skhd -k "return"
      alt - x      : skhd -k "backspace"
      ctrl + alt - x : skhd -k "alt - backspace"

      # alt - r : skhd -k "shift - 2"             # @
      alt - q : skhd -k "0x27"                  # '
      alt - w : skhd -k "shift - 0x27"          # "
      alt - e : skhd -k "0x18"                  # =
      alt - p : skhd -k "shift - 0x18"          # +
      alt - m : skhd -k "0x1B"                  # -
      alt - f : skhd -k "alt - f"                  # -
      alt + shift - f : skhd -k "shift - 0x1B"  # _

      alt - 1 : skhd -k "shift - 9"    # (
      alt - 2 : skhd -k "shift - 0"    # )
      alt - 3 : skhd -k "shift - 0x21"    # {
      alt - 4 : skhd -k "shift - 0x1E"    # }
      # alt - a : skhd -k "alt - a"            # [
      # alt - d : skhd -k "0x1E"            # ]
      # alt - s : skhd -k "0x2C"            # /

      # ── Copy, paste, cut, save, find ──────────────────────────────────────────────────────────────
      ctrl - backspace : skhd -k "alt - backspace"
      ctrl - left : skhd -k "alt - left"
      ctrl - right : skhd -k "alt - right"
      ctrl - x : skhd -k "cmd - x"
      ctrl + shift - c : skhd -k "cmd - c"
      ctrl + shift - v : skhd -k "cmd - v"
      ctrl - z : skhd -k "cmd - z"
      ctrl - f : skhd -k "cmd - f"
      alt - c : skhd -k "cmd - c"
      alt - v : skhd -k "cmd - v"
      ctrl - a : skhd -k "cmd - a"
      ctrl - b : skhd -k "cmd - b"
      ctrl - t : skhd -k "cmd - t"

      # ── Compositor / WM commands ──────────────────────────────────────────────────────────────
      ctrl + shift - f : yabai -m window --toggle float; yabai -m window --grid 4:4:1:1:2:2
      cmd + shift - f  : yabai -m window --toggle zoom-fullscreen

      # ── Focus ──────────────────────────────────────────────────────────────
      # cmd - g     : si=$(yabai -m query --windows --window | jq '.["stack-index"]'); if [ "$si" -gt 0 ]; then yabai -m window --warp east 2>/dev/null || yabai -m window --warp west 2>/dev/null || yabai -m window --warp south 2>/dev/null || yabai -m window --warp north 2>/dev/null; else yabai -m window --stack east 2>/dev/null || yabai -m window --stack west 2>/dev/null || yabai -m window --stack south 2>/dev/null || yabai -m window --stack north 2>/dev/null; fi
      # cmd - h     : yabai -m window --focus west  || yabai -m display --focus west
      # cmd - l   : yabai -m window --focus east  || yabai -m display --focus east
      # cmd - k     : yabai -m window --focus north || yabai -m display --focus north
      # cmd - j   : yabai -m window --focus south || yabai -m display --focus south
      # cmd - left  : yabai -m window --focus west  || yabai -m display --focus west
      # cmd - right : yabai -m window --focus east  || yabai -m display --focus east
      # cmd - up    : yabai -m window --focus north || yabai -m display --focus north
      # cmd - down  : yabai -m window --focus south || yabai -m display --focus south

      # ── Tab cycling ──────────────────────────────────────────────────────────────
      # cmd - tab  : yabai -m window --focus stack.next  || yabai -m window --focus stack.first || yabai -m window --focus next || yabai -m window --focus first

      # ── Workspaces cycling ──────────────────────────────────────────────────────────────
      cmd + shift - tab : yabai -m space --focus next || yabai -m space --focus first

      # ── Move windows ──────────────────────────────────────────────────────────────
      cmd + shift - h     : yabai -m window --warp west
      cmd + shift - l     : yabai -m window --warp east
      cmd + shift - k     : yabai -m window --warp north
      cmd + shift - j     : yabai -m window --warp south
      cmd + shift - left  : yabai -m window --warp west
      cmd + shift - right : yabai -m window --warp east
      cmd + shift - up    : yabai -m window --warp north
      cmd + shift - down  : yabai -m window --warp south

      # ── Workspaces 1–10 ──────────────────────────────────────────────────────────────
      # cmd - 1 : yabai -m space --focus 1
      # cmd - 2 : yabai -m space --focus 2
      # cmd - 3 : yabai -m space --focus 3
      # cmd - 4 : yabai -m space --focus 4
      # cmd - 5 : yabai -m space --focus 5
      # cmd - 6 : yabai -m space --focus 6
      # cmd - 7 : yabai -m space --focus 7
      # cmd - 8 : yabai -m space --focus 8
      # cmd - 9 : yabai -m space --focus 9
      # cmd - 0 : yabai -m space --focus 10

      # ── Move window to space (follow) ──────────────────────────────────────────────────────────────
      # cmd + shift - 1 : yabai -m window --space 1;  yabai -m space --focus 1
      # cmd + shift - 2 : yabai -m window --space 2;  yabai -m space --focus 2
      # cmd + shift - 3 : yabai -m window --space 3;  yabai -m space --focus 3
      # cmd + shift - 4 : yabai -m window --space 4;  yabai -m space --focus 4
      # cmd + shift - 5 : yabai -m window --space 5;  yabai -m space --focus 5
      # cmd + shift - 6 : yabai -m window --space 6;  yabai -m space --focus 6
      # cmd + shift - 7 : yabai -m window --space 7;  yabai -m space --focus 7
      # cmd + shift - 8 : yabai -m window --space 8;  yabai -m space --focus 8
      # cmd + shift - 9 : yabai -m window --space 9;  yabai -m space --focus 9
      # cmd + shift - 0 : yabai -m window --space 10; yabai -m space --focus 10

      # ── Move window to space (silent) ──────────────────────────────────────────────────────────────
      shift + alt - 1 : yabai -m window --space 1
      shift + alt - 2 : yabai -m window --space 2
      shift + alt - 3 : yabai -m window --space 3
      shift + alt - 4 : yabai -m window --space 4
      shift + alt - 5 : yabai -m window --space 5
      shift + alt - 6 : yabai -m window --space 6
      shift + alt - 7 : yabai -m window --space 7
      shift + alt - 8 : yabai -m window --space 8
      shift + alt - 9 : yabai -m window --space 9
      shift + alt - 0 : yabai -m window --space 10

      # ── Send window to monitor ──────────────────────────────────────────────────────────────
      shift + ctrl + alt - 0x1A : yabai -m window --display prev; yabai -m display --focus prev
      shift + ctrl + alt - 0x1B : yabai -m window --display next; yabai -m display --focus next

      # ── Layout toggles ──────────────────────────────────────────────────────────────
      cmd + shift - s : yabai -m window --toggle split
      cmd + shift - g : yabai -m window --toggle sticky

      # ── App launchers ──────────────────────────────────────────────────────────────
      cmd - return         : ${kitty1}
      cmd + shift - return : ${kitty1} nvim -c 'terminal' -c 'startinsert'
      cmd - n              : ${kitty1} zsh -i -c nvim
      cmd - f1             : ${kitty1} lazysql

      # ── Screenshots ──────────────────────────────────────────────────────────────
      cmd - f10       : screencapture -i -c
      cmd + ctrl - f10 : screencapture -T 2 -i -c
      cmd - 0x69       : screencapture -i -c

      # ── Volume ──────────────────────────────────────────────────────────────
      cmd - f11 : osascript -e 'set volume output volume (output volume of (get volume settings) - 5)'
      cmd - f12 : osascript -e 'set volume output volume (output volume of (get volume settings) + 5)'
    '';
  };
}
