{config, ...}: {
  virtualisation.docker = {
    enable = true;
  };
  # Membership grants root-equivalent access; selected by the development profile.
  users.users.duc.extraGroups = ["docker"];
  hardware.nvidia-container-toolkit.enable =
    builtins.any (
      driver: driver == "nvidia"
    )
    config.services.xserver.videoDrivers;
}
