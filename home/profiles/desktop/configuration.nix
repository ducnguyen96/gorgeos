{
  config,
  inputs,
  lib,
  osConfig,
  pkgs,
  ...
}: let
  # Updated independently of the rest of the system.
  appsPkgs = import inputs.nixpkgs-apps {
    inherit (pkgs.stdenv.hostPlatform) system;
    inherit (pkgs) config;
  };
in {
  home = {
    username = "duc";
    homeDirectory = "/home/duc";
    sessionVariables = {
      XDG_SCREENSHOTS_DIR = "${config.home.homeDirectory}/Pictures/Screenshots";
    };

    packages = with pkgs;
      [
        # shotcut # video editor
        remmina # Remote desktop client written in GTK
        # telegram-desktop
        google-chrome # browser
        hyprshade
        # Only PRIME offload hosts need the NVIDIA environment.
        (
          if osConfig.hardware.nvidia.prime.offload.enable
          then
            symlinkJoin {
              name = "blender-nvidia";
              paths = [appsPkgs.blender];
              nativeBuildInputs = [makeWrapper];
              postBuild = ''
                wrapProgram $out/bin/blender \
                  --set __NV_PRIME_RENDER_OFFLOAD 1 \
                  --set __NV_PRIME_RENDER_OFFLOAD_PROVIDER NVIDIA-G0 \
                  --set __GLX_VENDOR_LIBRARY_NAME nvidia \
                  --set __VK_LAYER_NV_optimus NVIDIA_only \
                  --set __EGL_VENDOR_LIBRARY_FILENAMES /run/opengl-driver/share/glvnd/egl_vendor.d/10_nvidia.json
              '';
            }
          else appsPkgs.blender
        )
        # gimp # image editor
        # audacity
        # chromium
        # dbeaver-bin # Sql client
        # android-tools
        # scrcpy
        # cloudflare-warp
        # slack
        # heroku
        # postman
        # code-cursor
        # authenticator
        appsPkgs.godot_4_8 # game engine
        # bruno
        # localsend
        # railway
        # gh
        # cursor-cli
        # sqlite
        # antigravity
      ]
      # Wine only runs x86 Windows programs; the aarch64 VM skips it.
      ++ lib.optionals pkgs.stdenv.hostPlatform.isx86_64 [
        wineWow64Packages.stable
        winetricks
      ];
  };

  manual = {
    html.enable = false;
    json.enable = false;
    manpages.enable = false;
  };

  programs.home-manager.enable = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  home.stateVersion = "26.05"; # Did you read the comment?
}
