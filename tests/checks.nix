{
  self,
  pkgs,
  system,
}: let
  inherit (pkgs) lib;
  inventory = import ../hosts/inventory.nix;
  systems = lib.filterAttrs (_: host: host.system == system) inventory;
  homes = lib.filterAttrs (_: home: home.pkgs.stdenv.hostPlatform.system == system) self.homeConfigurations;
  scriptNames = ["clean" "clean-system" "lightctl" "run-as-service" "vcpctl" "volumectl" "winrdp" "wofi-firefox" "wofi-ollama" "wofi-power" "wofi-workspace-swap" "xrdp" "show-and-hide" "toggle-touchpad"];
  desktop =
    if system == "x86_64-linux"
    then "5560"
    else "mac";
  scripts = lib.filter (p: builtins.elem (lib.getName p) scriptNames) self.homeConfigurations."desktop@${desktop}".config.home.packages;
  secure = host: let
    c = self.nixosConfigurations.${host}.config;
  in
    c.networking.firewall.enable
    && c.security.sudo.wheelNeedsPassword
    && c.services.openssh.settings.PermitRootLogin == "no"
    && !c.services.openssh.settings.PasswordAuthentication
    && c.users.users.duc.initialPassword == null
    && c.users.users.root.openssh.authorizedKeys.keys == []
    && !(builtins.elem "@wheel" c.nix.settings.trusted-users);
  homePolicy = name: home: let
    c = home.config;
    names = map lib.getName c.home.packages;
    desktopHome = lib.hasPrefix "desktop@" name;
    host = lib.removePrefix "desktop@" name;
  in
    !(c.dev ? php)
    && !(builtins.elem "php" names)
    && !(builtins.elem "intelephense" names)
    && (name != "mac"
      || (
        builtins.elem "yabai" names
        && c.launchd.agents.yabai.enable
        && lib.hasPrefix "${home.pkgs.yabai}/bin:" c.launchd.agents.skhd.config.EnvironmentVariables.PATH
        && !self.darwinConfigurations.silicon.config.services.yabai.enable
        && !self.darwinConfigurations.silicon.config.services.skhd.enable
      ))
    && (!desktopHome
      || (
        !c.wayland.windowManager.hyprland.systemd.enable
        && c.programs.waybar.systemd.targets == ["graphical-session.target"]
        && (builtins.elem "blender-nvidia" names) == self.nixosConfigurations.${host}.config.hardware.nvidia.prime.offload.enable
      ));
  policy =
    builtins.all secure (builtins.attrNames systems)
    && builtins.all (name: homePolicy name homes.${name}) (builtins.attrNames homes);
  outputs =
    (lib.mapAttrs' (name: _: lib.nameValuePair "nixos-${name}" self.nixosConfigurations.${name}.config.system.build.toplevel.drvPath) systems)
    // (lib.mapAttrs' (name: home: lib.nameValuePair "home-${name}" home.activationPackage.drvPath) homes)
    // lib.optionalAttrs (system == "aarch64-darwin") {darwin = self.darwinConfigurations.silicon.system.drvPath;};
in
  {
    # Force every native output, including homes, without building all host closures.
    evaluation = assert policy; pkgs.writeText "evaluated-outputs.json" (builtins.unsafeDiscardStringContext (builtins.toJSON outputs));
    helper-tests = pkgs.runCommand "helper-tests" {nativeBuildInputs = [pkgs.python3 pkgs.bash pkgs.coreutils pkgs.gnused];} ''
      python3 ${../.}/tests/scripts.py
      touch "$out"
    '';
  }
  // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
    # Building these executes writeShellApplication's Bash syntax and ShellCheck checks.
    shell-helpers = pkgs.linkFarmFromDrvs "shell-helpers" scripts;
  }
