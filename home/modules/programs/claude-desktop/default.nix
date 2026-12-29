# Anthropic only ships Claude Desktop as a .deb. Nix provides the FHS launcher;
# the app itself lives in ~/.local/share/claude-desktop and is updated by
# `claude-desktop-update` (or the daily timer) without a rebuild.
{
  config,
  lib,
  pkgs,
  ...
}: let
  dataDir = "${config.xdg.dataHome}/claude-desktop";

  # Fingerprint 31DD DE24 DDFA B679 F42D 7BD2 BAA9 29FF 1A7E CACE, as published in
  # https://code.claude.com/docs/en/desktop-linux
  keyring = pkgs.runCommand "claude-desktop-keyring.gpg" {nativeBuildInputs = [pkgs.gnupg];} ''
    GNUPGHOME=$(mktemp -d) gpg --dearmor < ${./archive-key.asc} > "$out"
  '';

  update = pkgs.writeShellApplication {
    name = "claude-desktop-update";
    runtimeInputs = with pkgs; [coreutils curl dpkg findutils gawk gnupg gnused gnutar util-linux];
    runtimeEnv = {
      CLAUDE_DESKTOP_DIR = dataDir;
      CLAUDE_DESKTOP_KEYRING = keyring;
      CLAUDE_DESKTOP_ARCH = pkgs.stdenv.hostPlatform.go.GOARCH;
    };
    text = builtins.readFile ./update.sh;
  };

  launch = pkgs.writeShellScript "claude-desktop-launch" ''
    # Resolve the link so a running app keeps its own version during updates.
    app=$(readlink -e ${lib.escapeShellArg dataDir}/current) || {
      echo "Claude Desktop is not downloaded yet; run claude-desktop-update." >&2
      exit 1
    }
    exec "$app/usr/lib/claude-desktop/claude-desktop" "$@"
  '';

  claude-desktop = pkgs.buildFHSEnv {
    name = "claude-desktop";
    runScript = launch;
    # Libraries from the .deb's Depends plus those Electron links or dlopens.
    targetPkgs = p:
      with p; [
        alsa-lib
        at-spi2-core
        cairo
        cups
        dbus
        expat
        fontconfig
        gdk-pixbuf
        glib
        gtk3
        libayatana-appindicator
        libdbusmenu
        libdrm
        libgbm
        libGL
        libnotify
        libpulseaudio
        libsecret
        libuuid
        libx11
        libxcb
        libxcomposite
        libxcursor
        libxdamage
        libxext
        libxfixes
        libxkbcommon
        libxrandr
        libxtst
        nspr
        nss
        pango
        pipewire
        stdenv.cc.cc.lib
        systemdLibs
        vulkan-loader
        # Tools the app runs.
        bubblewrap
        git
        openssh
        socat
        xdg-utils
      ];
  };
in {
  home.packages = [claude-desktop update];

  # Same name as the .deb's entry: Electron registers claude:// (used by sign-in) under it.
  xdg.desktopEntries."com.anthropic.Claude" = {
    name = "Claude";
    genericName = "AI Assistant";
    comment = "Desktop application for Claude.ai";
    exec = "claude-desktop %U";
    icon = "${dataDir}/current/usr/share/pixmaps/claude-desktop.png";
    categories = ["Utility" "Development"];
    mimeType = ["x-scheme-handler/claude"];
    settings.StartupWMClass = "com.anthropic.Claude";
  };

  systemd.user = {
    services.claude-desktop-update = {
      Unit.Description = "Update Claude Desktop";
      Service = {
        Type = "oneshot";
        ExecStart = lib.getExe update;
      };
    };
    timers.claude-desktop-update = {
      Unit.Description = "Update Claude Desktop daily";
      Timer = {
        OnCalendar = "daily";
        Persistent = true;
        RandomizedDelaySec = "1h";
      };
      Install.WantedBy = ["timers.target"];
    };
  };
}
