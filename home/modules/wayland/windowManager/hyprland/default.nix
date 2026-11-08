{
  imports = [
    ./config

    # launcher
    # ./programs/wofi.nix

    # bar
    ./programs/waybar.nix

    # notifications daemon
    # ./services/dunst.nix
    ./services/swaync.nix
    # ./services/wayvnc.nix

    # hypr utils
    ./services/hypridle.nix
    ./services/hyprlock.nix
    ./services/hyprpaper.nix
    ./services/cliphist.nix
  ];

  wayland.windowManager.hyprland = {
    enable = true;

    # UWSM owns compositor startup and graphical-session.target.
    systemd.enable = false;
  };
}
