{inputs, ...}: let
  inherit (inputs.nixpkgs) lib;
  inventory = import ../inventory.nix;
in
  lib.mapAttrs (name: host:
    lib.nixosSystem {
      inherit (host) system;
      specialArgs = {inherit inputs;};
      modules =
        [
          ./base.nix
          (./. + "/${name}/configuration.nix")
          (./. + "/${name}/hardware.nix")
        ]
        ++ host.profiles
        ++ lib.optional host.bluetooth ../modules/services/blueman.nix;
    })
  inventory
