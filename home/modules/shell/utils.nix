{pkgs, ...}: {
  home.packages = with pkgs; [
    bc
    curl
    numbat
    wget
    jq
    zip
    unzip
    # Keep the unrar command using a free implementation available in the binary cache.
    unrar-wrapper
    fastfetch
    bemoji
    libnotify
    dotenv-cli
    # pass-wayland
    # gnupg
    # gpg-tui
    # ncurses
    # pinentry-curses
    github-cli
  ];
}
