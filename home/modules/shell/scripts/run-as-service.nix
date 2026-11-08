{
  config,
  pkgs,
  ...
}: let
  applyHomeEnvironment = pkgs.writeShellScript "apply-home-environment" ''
    # Home Manager generates this file with the correct variable expansion rules.
    . "${config.home.profileDirectory}/etc/profile.d/hm-session-vars.sh"
    exec "$@"
  '';
  run-as-service = pkgs.writeShellApplication {
    name = "run-as-service";
    runtimeInputs = [pkgs.systemd];
    text =
      ''
        home_environment=${applyHomeEnvironment}
      ''
      + builtins.readFile ./run-as-service.sh;
  };
in {
  home.packages = [run-as-service];
}
