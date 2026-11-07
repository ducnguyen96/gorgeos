{inputs, ...}: {
  imports = [
    inputs.nixos-hardware.nixosModules.dell-precision-5560
    ./hardware-configuration.nix
  ];
  hardware = {
    i2c.enable = true;
    graphics = {
      enable = true;
      enable32Bit = true;
    };
  };
  # Hybrid Intel + NVIDIA: Intel drives the display, NVIDIA on demand via `nvidia-offload <app>`
  hardware.nvidia.prime.offload = {
    enable = true;
    enableOffloadCmd = true;
  };
  powerManagement.enable = true;
}
