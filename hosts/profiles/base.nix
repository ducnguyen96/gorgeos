{
  imports = [
    ../modules/config
    ../modules/environment
    ../modules/programs/bash.nix
    ../modules/programs/zsh.nix
    ../modules/security
    ../modules/services/networking.nix
    ../modules/services/openssh.nix
    ../modules/services/tailscale.nix
  ];
}
