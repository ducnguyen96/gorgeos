{pkgs, ...}: {
  home.packages = [
    (pkgs.writeShellApplication {
      name = "winrdp";
      runtimeInputs = with pkgs; [docker-client remmina libnotify netcat-openbsd coreutils gnused];
      text = builtins.readFile ./winrdp.sh;
    })
  ];
}
