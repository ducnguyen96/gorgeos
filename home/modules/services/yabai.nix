{
  config,
  lib,
  pkgs,
  ...
}: let
  yabai = lib.getExe pkgs.yabai;
  logDir = "${config.home.homeDirectory}/Library/Logs/yabai";
  yabairc = pkgs.writeShellScript "yabairc" ''
    export PATH="${pkgs.yabai}/bin:$PATH"

    yabai -m config window_gap 4 \
      top_padding 8 bottom_padding 8 left_padding 8 right_padding 8 \
      focus_follows_mouse autofocus mouse_follows_focus off \
      mouse_modifier cmd mouse_action1 move mouse_action2 resize mouse_drop_action swap

    for app in '^System Settings$' '^System Preferences$' '^Calculator$' \
      '^Archive Utility$' '^Activity Monitor$' '^Finder$' '^Alfred$' \
      '^Raycast$' '^Godot$' 'wine' '^Blender$' '^Ki' '^Imou' '^csgo' \
      '^Legend of Darkness'; do
      yabai -m rule --add app="$app" manage=off
    done
    yabai -m rule --apply
    yabai -m config layout bsp
  '';
in {
  home.packages = [pkgs.yabai];
  home.file."Library/Logs/yabai/.keep".text = "";

  launchd.agents.yabai = {
    enable = true;
    config = {
      ProgramArguments = [
        yabai
        "--config"
        "${yabairc}"
      ];
      KeepAlive = true;
      RunAtLoad = true;
      ProcessType = "Interactive";
      StandardErrorPath = "${logDir}/yabai.err.log";
      StandardOutPath = "${logDir}/yabai.out.log";
    };
  };
}
