{
  inputs,
  self,
  ...
}: let
  sharedModules = [
    ../modules/dev
    ./development.nix

    ../modules/programs/claude
    ../modules/programs/kitty.nix
    ../modules/programs/neovim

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

    ../modules/programs/claude
    ../modules/programs/neovim
    ../modules/shell/programs
    ../modules/shell/services/ssh.nix
  ];

  mkHome = systemConfig: modules:
    inputs.home-manager.lib.homeManagerConfiguration {
      inherit (systemConfig) pkgs;
      extraSpecialArgs =
        {inherit inputs;}
        // inputs.nixpkgs.lib.optionalAttrs systemConfig.pkgs.stdenv.hostPlatform.isLinux {
          osConfig = systemConfig.config;
        };
      modules = [{nix.package = systemConfig.config.nix.package;}] ++ modules;
    };
  inventory = import ../../hosts/inventory.nix;

  # Modules only some desktops use.
  hostModules = {
    e14g2 = [../modules/programs/claude-desktop];
  };
in
  inputs.nixpkgs.lib.mapAttrs' (name: _: {
    name = "desktop@${name}";
    value = mkHome self.nixosConfigurations.${name} (desktopModules ++ hostModules.${name} or []);
  })
  inventory
  // {
    mac = mkHome self.darwinConfigurations.silicon macModules;
    droid = inputs.home-manager.lib.homeManagerConfiguration {
      inherit (self.nixOnDroidConfigurations.default) pkgs;
      extraSpecialArgs = {inherit inputs;};
      modules = droidModules;
    };
  }
