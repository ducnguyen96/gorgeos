{
  pkgs,
  config,
  lib,
  ...
}: {
  users.users.duc = {
    isNormalUser = true;
    shell = pkgs.zsh;
    uid = 1000;

    extraGroups =
      ["wheel"]
      ++ lib.optional config.networking.networkmanager.enable "networkmanager"
      ++ lib.optional config.hardware.i2c.enable "i2c";
  };
}
