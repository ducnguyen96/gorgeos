# User policy belongs in profiles, not reusable toolkit modules.
{
  dev = {
    clangd = {
      enable = false;
      useMasonLSP = false;
      asHomePkgs = true;
    };
    go = {
      enable = false;
      useMasonLSP = false;
      asHomePkgs = true;
    };
    markdown = {
      enable = false;
      useMasonLSP = false;
      asHomePkgs = true;
    };
    nix = {
      enable = true;
      useMasonLSP = false;
      asHomePkgs = true;
    };
    python = {
      enable = false;
      useMasonLSP = false;
      asHomePkgs = true;
    };
    rust = {
      enable = false;
      useMasonLSP = false;
      asHomePkgs = true;
    };
    typescript = {
      enable = true;
      useMasonLSP = false;
      asHomePkgs = true;
    };
    tailwind.enable = false;
  };
}
