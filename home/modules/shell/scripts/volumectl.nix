{
  lib,
  pkgs,
  ...
}: let
  _ = lib.getExe;

  volumectl = let
    inherit (pkgs) libnotify pamixer libcanberra-gtk3;
  in
    pkgs.writeShellApplication {
      name = "volumectl";
      runtimeInputs = with pkgs; [];
      text = ''
        if [[ ''${1:-} != toggle-mute ]] && [[ $# -ne 2 || ! $2 =~ ^[0-9]+$ || ( $1 != up && $1 != down ) ]]; then
          echo "Usage: volumectl up|down amount | toggle-mute" >&2
          exit 2
        fi

          case "$1" in
          up)
            ${_ pamixer} -i "$2"
            ;;
          down)
            ${_ pamixer} -d "$2"
            ;;
          toggle-mute)
            ${_ pamixer} -t
            ;;
          esac

          volume_percentage="$(${_ pamixer} --get-volume)"
          isMuted="$(${_ pamixer} --get-mute || true)"

          if [ "$isMuted" = "true" ]; then
            ${libnotify}/bin/notify-send --transient \
              -u normal \
              -a "volumectl" \
              -i audio-volume-muted-symbolic \
              "Volume Muted"
          else
            ${libnotify}/bin/notify-send --transient \
              -u normal \
              -a "volumectl" \
              -h string:x-canonical-private-synchronous:volumectl \
              -h int:value:"$volume_percentage" \
              -i audio-volume-high-symbolic \
              "Volume: $volume_percentage%"

            ${libcanberra-gtk3}/bin/canberra-gtk-play -i audio-volume-change -d "volumectl"
          fi
      '';
    };
in {
  home.packages = with pkgs; [
    volumectl
  ];
}
