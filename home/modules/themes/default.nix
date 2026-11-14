{
  inputs,
  pkgs,
  ...
}: {
  imports = [
    inputs.catppuccin.homeModules.catppuccin
  ];

  config.catppuccin = {
    enable = true;
    # The NixOS daemon owns caches and signing keys; user-level keys are restricted.
    cache.enable = false;
    autoEnable = false; # Enrolls all supported apps/ports automatically

    # Use Hydra's cursor outputs instead of rebuilding every variant in the port.
    sources.cursors = pkgs.catppuccin-cursors;

    nvim.enable = false;
    kitty.enable = false;
    cursors = {
      enable = true;
      accent = "light";
    };
    waybar.enable = true;
    rofi.enable = true;
    swaync.enable = true;
    gtk = {
      icon.enable = true;
    };
  };
}
