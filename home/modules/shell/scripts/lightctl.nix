{pkgs, ...}: let
  lightctl = let
    inherit (pkgs) libnotify brightnessctl;
  in
    pkgs.writeShellApplication {
      name = "lightctl";
      runtimeInputs = with pkgs; [brightnessctl libnotify];
      text = ''
        if [[ $# -ne 2 || ! $2 =~ ^[0-9]+$ || ( $1 != up && $1 != down ) ]]; then
          echo "Usage: lightctl up|down amount" >&2
          exit 2
        fi

          case "$1" in
          up)
            ${brightnessctl}/bin/brightnessctl -q s "$2"%+
            ;;
          down)
            ${brightnessctl}/bin/brightnessctl -q s "$2"%-
            ;;
          esac

          brightness_percentage=$((($(${brightnessctl}/bin/brightnessctl g) * 100) / $(${brightnessctl}/bin/brightnessctl m)))
          ${libnotify}/bin/notify-send -u normal -a "lightctl" "Brightness: $brightness_percentage%"  \
            -h string:x-canonical-private-synchronous:lightctl \
            -h int:value:"$brightness_percentage" \
            -i display-brightness-symbolic
      '';
    };
in {
  home.packages = [
    lightctl
  ];
}
