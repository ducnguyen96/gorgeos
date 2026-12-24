{inputs, ...}: {
  imports = [inputs.nix-index-database.homeModules.nix-index];

  # `, <command>` runs a program from nixpkgs without installing it.
  programs.nix-index-database.comma.enable = true;
}
