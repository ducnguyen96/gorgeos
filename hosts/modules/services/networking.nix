{
  networking = {
    firewall.enable = true;
    networkmanager = {
      enable = true;
    };
  };

  systemd.services.NetworkManager-wait-online.enable = false;
}
