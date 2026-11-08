{
  config,
  pkgs,
  ...
}: let
  clean = name:
    pkgs.writeShellApplication {
      inherit name;
      runtimeInputs = [config.nix.package];
      text =
        (
          if name == "clean-system"
          then ''
            if [[ $EUID -ne 0 ]]; then
              echo "Run clean-system explicitly with sudo to clean system generations." >&2
              exit 1
            fi
          ''
          else ''
            if [[ $EUID -eq 0 ]]; then
              echo "Use clean-system for explicit system cleanup." >&2
              exit 1
            fi
          ''
        )
        + builtins.readFile ./clean.sh;
    };
in {
  home.packages = [(clean "clean") (clean "clean-system")];
}
