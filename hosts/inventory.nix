# One entry per real NixOS host; home outputs are derived from these names.
{
  "5560" = {
    system = "x86_64-linux";
    profiles = [./profiles/desktop.nix ./profiles/development.nix];
    bluetooth = true;
  };
  e14g2 = {
    system = "x86_64-linux";
    profiles = [./profiles/desktop.nix ./profiles/development.nix];
    bluetooth = true;
  };
  rtx2070 = {
    system = "x86_64-linux";
    profiles = [./profiles/desktop.nix ./profiles/development.nix];
    bluetooth = true;
  };
  mac = {
    system = "aarch64-linux";
    profiles = [./profiles/desktop.nix ./profiles/development.nix];
    bluetooth = false;
  };
}
