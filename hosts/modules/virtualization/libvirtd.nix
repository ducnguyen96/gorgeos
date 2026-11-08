{
  users.users.duc.extraGroups = ["libvirtd"];
  virtualisation.libvirtd = {
    enable = true;
    qemu.runAsRoot = false;
  };
}
