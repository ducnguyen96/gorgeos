{
  config,
  pkgs,
  lib,
  ...
}: let
  nvimFolder = "${config.home.homeDirectory}/.config/nvim";
  configFolder = "${nvimFolder}/lua/config";
  pluginsFolder = "${nvimFolder}/lua/plugins";

  # Helper function to generate language import strings based on config
  languageImport = lang:
    if config.dev.${lang}.enable
    then "{ import = \"lazyvim.plugins.extras.lang.${lang}\" },"
    else "";

  # Helper function to disable Mason LSP providers based on config
  disableMason = lang: providers:
    if config.dev.${lang}.useMasonLSP
    then ""
    else builtins.concatStringsSep " " (map (p: "${p} = { mason = false },") providers);

  # Map of languages to their LSP providers
  languageProviders = {
    clangd = ["clangd"];
    go = ["gopls"];
    lua = ["lua_ls"];
    nix = ["nil_ls"];
    python = ["ruff" "ruff_lsp"];
    rust = ["bacon_ls" "rust_analyzer"];
    typescript = ["vtsls"];
    tex = ["texlab"];
    angular = ["angularls"];
    tailwind = ["tailwindcss-language-server"];
    sql = ["sqlfluff"];
    markdown = ["marksman"];
  };

  supportedLanguages = ["go" "nix" "rust" "sql" "tailwind" "terraform" "typescript" "vue" "clangd" "python" "tex" "angular" "markdown"];

  # Generate language imports for all supported languages
  languageImports = builtins.concatStringsSep "\n          " (map languageImport supportedLanguages);

  # Generate Mason LSP configurations
  masonConfigs = builtins.concatStringsSep "\n              " (
    map
    (lang: disableMason lang languageProviders.${lang})
    (builtins.attrNames languageProviders)
  );
in {
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    withRuby = false;
    withPython3 = false;
  };

  home = {
    packages = with pkgs;
      [
        # dependencies
        ripgrep
        fd
        gnumake
        tree-sitter
        curl
        gnutar
        gzip
        # mermaid-cli
        # ghostscript
      ]
      ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [gcc15];

    file = {
      "${configFolder}/lazy.lua" = {
        text = ''
          local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
          if not (vim.uv or vim.loop).fs_stat(lazypath) then
            local lazyrepo = "https://github.com/folke/lazy.nvim.git"
            local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
            if vim.v.shell_error ~= 0 then
              vim.api.nvim_echo({
                { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
                { out, "WarningMsg" },
                { "\nPress any key to exit..." },
              }, true, {})
              vim.fn.getchar()
              os.exit(1)
            end
          end
          vim.opt.rtp:prepend(lazypath)

          require("lazy").setup({
            spec = {
              -- add LazyVim and import its plugins
              { "LazyVim/LazyVim", import = "lazyvim.plugins" },
              { import = "lazyvim.plugins.extras.editor.inc-rename" },
              { import = "lazyvim.plugins.extras.editor.snacks_picker" },
              { import = "lazyvim.plugins.extras.editor.refactoring" },
              { import = "lazyvim.plugins.extras.test.core" },
              { import = "lazyvim.plugins.extras.ai.claudecode" },
              { import = "lazyvim.plugins.extras.ai.supermaven" },

              ${languageImports}

              -- import/override with your plugins
              { import = "plugins" },
              { import = "nix-generated-plugins" },
            },
            defaults = {
              -- By default, only LazyVim plugins will be lazy-loaded. Your custom plugins will load during startup.
              -- If you know what you're doing, you can set this to `true` to have all your custom plugins lazy-loaded by default.
              lazy = false,
              -- It's recommended to leave version=false for now, since a lot the plugin that support versioning,
              -- have outdated releases, which may break your Neovim install.
              version = false, -- always use the latest git commit
              -- version = "*", -- try installing the latest stable version for plugins that support semver
            },
            install = { colorscheme = { "tokyonight", "habamax" } },
            checker = {
              enabled = true, -- check for plugin updates periodically
              notify = false, -- notify on update
            }, -- automatically check for plugin updates
            performance = {
              rtp = {
                -- disable some rtp plugins
                disabled_plugins = {
                  "gzip",
                  -- "matchit",
                  -- "matchparen",
                  -- "netrwPlugin",
                  "tarPlugin",
                  "tohtml",
                  "tutor",
                  "zipPlugin",
                },
              },
            },
          })
        '';
      };

      "${nvimFolder}/lua/nix-generated-plugins/lspconfig.lua" = {
        text = ''
          return {
            {
              "neovim/nvim-lspconfig",
              opts = {
                servers = {
                  ${masonConfigs}
                },
              },
            },
          }
        '';
      };

      "${nvimFolder}/init.lua".source = lib.mkForce ./config/init.lua;

      "${configFolder}/autocmds.lua".source = ./config/lua/config/autocmds.lua;
      "${configFolder}/keymaps.lua".source = ./config/lua/config/keymaps.lua;
      "${configFolder}/options.lua".source = ./config/lua/config/options.lua;

      "${pluginsFolder}".source = ./config/lua/plugins;
    };
  };
}
