{
  services.gnome = {
    gnome-keyring.enable = true;
    # Home Manager already runs ssh-agent.
    gcr-ssh-agent.enable = false;
  };
}
