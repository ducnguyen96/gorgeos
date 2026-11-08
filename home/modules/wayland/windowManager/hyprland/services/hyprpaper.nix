{osConfig, ...}: {
  services.hyprpaper = {
    enable = true;

    settings = {
      splash = false;

      preload = [
        "~/Pictures/Wallpapers/Clearnight.jpg"
        "~/Pictures/Wallpapers/tropic_island_night.jpg"
      ];

      wallpaper =
        map (display: {
          monitor = display.output;
          path = "~/Pictures/Wallpapers/tropic_island_night.jpg";
        })
        osConfig.gorgeos.displays;
    };
  };
}
