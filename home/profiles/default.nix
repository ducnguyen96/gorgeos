{
  inputs,
  self,
  ...
}: let
  sharedModules = [
    ../modules/dev

    ../modules/programs/kitty.nix
    ../modules/programs/lazysql.nix
    ../modules/programs/neovim
    ../modules/programs/firefox.nix

    ../modules/shell/programs
    ../modules/shell/services/ssh.nix
    ../modules/shell/utils.nix
  ];

  desktopModules =
    [
      ./desktop/configuration.nix

      ../modules/gtk.nix
      ../modules/themes

      ../modules/shell
      ../modules/programs/fcitx5.nix
      ../modules/programs/rofi
      ../modules/programs/media

      ../modules/wayland/wayland.nix
      ../modules/wayland/windowManager/hyprland
    ]
    ++ sharedModules;

  macModules = [./mac/configuration.nix] ++ sharedModules;

  droidModules = [
    ./droid/configuration.nix

    ../modules/dev

    ../modules/programs/neovim
    ../modules/shell/programs
    ../modules/shell/services/ssh.nix
  ];

  mkHome = {
    hostname,
    modules,
    systemConfigurations,
    homeManagerInput ? inputs.home-manager,
    osConfig ? systemConfigurations.${hostname}.config,
  }: let
    inherit (systemConfigurations.${hostname}) pkgs;

    nixConfigModule = {
      nix.package = osConfig.nix.package;
      # silence deprecation warnings from the old nixos-22.05 nixpkgs used for php74
      nix.settings.extra-deprecated-features = [
        "or-as-identifier"
        "rec-set-dynamic-attrs"
        "broken-string-indentation"
        "broken-string-escape"
      ];
    };
  in
    homeManagerInput.lib.homeManagerConfiguration {
      extraSpecialArgs = {inherit osConfig inputs self;};
      modules = [nixConfigModule] ++ modules;
      inherit pkgs;
    };

  mkDesktop = hostname:
    mkHome {
      inherit hostname;
      modules = desktopModules;
      systemConfigurations = self.nixosConfigurations;
    };

  mkMac = hostname:
    mkHome {
      inherit hostname;
      modules = macModules;
      systemConfigurations = self.darwinConfigurations;
    };

  mkDroid = hostname:
    mkHome {
      inherit hostname;
      modules = droidModules;
      systemConfigurations = self.nixOnDroidConfigurations;
      osConfig = {};
    };
in {
  mac = mkMac "silicon";

  "desktop@e14g2" = mkDesktop "e14g2";
  "desktop@5560" = mkDesktop "5560";
  "desktop@rtx2070" = mkDesktop "rtx2070";
  "desktop@mac" = mkDesktop "mac";
  "desktop@utm" = mkDesktop "utm";

  droid = mkDroid "default";
}
