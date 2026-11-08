{pkgs, ...}: {
  home = {
    username = "nix-on-droid";
    homeDirectory = "/data/data/com.termux.nix/files/home";

    packages = with pkgs; [gawk ncurses5 posting];
  };

  dev = {
    nix = {
      enable = true;
      useMasonLSP = false;
      asHomePkgs = true;
    };
    markdown = {
      enable = true;
      useMasonLSP = false;
      asHomePkgs = true;
    };
    typescript = {
      enable = true;
      useMasonLSP = false;
      asHomePkgs = true;
    };
  };

  manual = {
    html.enable = false;
    json.enable = false;
    manpages.enable = false;
  };

  programs.home-manager.enable = true;

  home.stateVersion = "26.05";
}
