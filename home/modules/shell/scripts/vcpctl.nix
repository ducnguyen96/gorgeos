{pkgs, ...}: {
  home.packages = [
    (pkgs.writeShellApplication {
      name = "vcpctl";
      runtimeInputs = with pkgs; [ddcutil hyprland jq gawk libnotify];
      text = ''
        if [[ $# -ne 2 || ! $2 =~ ^[0-9]+$ || ( $1 != up && $1 != down ) ]]; then
          echo "Usage: vcpctl up|down amount" >&2
          exit 2
        fi
        # Match the actual DRM connector; Hyprland IDs are not DDC display numbers.
        connector=$(hyprctl monitors -j | jq -er '.[] | select(.focused) | .name')
        bus=$(ddcutil detect --brief | awk -v connector="$connector" '
          /I2C bus:/ { bus=$NF }
          /DRM connector:/ && $NF ~ ("-" connector "$") { sub("/dev/i2c-", "", bus); print bus; exit }
        ')
        if [[ -z $bus ]]; then
          echo "No DDC display found for $connector" >&2
          exit 1
        fi
        read -r current maximum < <(ddcutil --bus "$bus" getvcp 10 --terse | awk '$1 == "VCP" && $3 == "C" {print $4, $5}')
        [[ $current =~ ^[0-9]+$ && $maximum =~ ^[0-9]+$ && $maximum -gt 0 ]] || exit 1
        step=$2
        [[ $1 == down ]] && step=$((-step))
        value=$((current + step))
        ((value < 0)) && value=0
        ((value > maximum)) && value=$maximum
        ddcutil --bus "$bus" setvcp 10 "$value"
        percentage=$((value * 100 / maximum))
        notify-send -a vcpctl -h string:x-canonical-private-synchronous:vcpctl \
          -h "int:value:$percentage" "Brightness: $percentage%"
      '';
    })
  ];
}
