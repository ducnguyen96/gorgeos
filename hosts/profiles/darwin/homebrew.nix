{
  homebrew = {
    enable = true;

    onActivation = {
      # autoUpdate = true; # Updates Homebrew itself during rebuild
      # upgrade = true; # Upgrades existing packages to the latest version
      # cleanup = "zap"; # Uninstalls packages NOT listed in your nix config
    };

    taps = [
      "atlassian/acli"
      "hugo-dz/tap"
    ];

    brews = [
      "atlassian/acli/acli"
      "assimp"
      "cmake"
      "colima"
      "docker"
      "docker-compose"
      "ffmpeg-full"
      "fluid-synth"
      "heroku"
      "hugo-dz/tap/spritefusion-pixel-snapper"
      "just"
      "ninja"
      "openjdk@17"
      "qt@5"
      "railway"
      "scons"
      "tbb"
      "vineflower"
      "yt-dlp"
    ];

    casks = [
      {name = "android-commandlinetools";}
      {name = "android-platform-tools";}
      {name = "antigravity";}
      {name = "blender";}
      {name = "bruno";}
      {name = "chatgpt";}
      {name = "claude";}
      {name = "cursor";}
      {name = "firefox";}
      {name = "font-jetbrains-mono-nerd-font";}
      {name = "godot";}
      {name = "google-chrome";}
      {name = "homebrew-app";}
      {name = "krita";}
      {name = "monitorcontrol";}
      {name = "obsidian";}
      {name = "slack@beta";}
      {name = "visual-studio-code";}
      {name = "vlc";}
      {name = "zalo";}
    ];
  };
}
