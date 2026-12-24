{
  config,
  lib,
  pkgs,
  ...
}: let
  devLib = import ./mkDevOptions.nix {inherit lib;};
  cfg = config.dev.python;
in {
  options.dev.python = devLib.mkDevOptions "python" {};

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs;
      lib.optionals (!cfg.useMasonLSP) [ruff]
      ++ lib.optionals cfg.asHomePkgs [python313 python313Packages.uv];

    # uv-managed Pythons run through nix-ld, so binary wheels (e.g. numpy) find
    # libstdc++; the Nix-built Python does not use nix-ld.
    home.sessionVariables = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      UV_PYTHON_PREFERENCE = "only-managed";
    };
  };
}
