{
  config,
  lib,
  pkgs,
  ...
}: {
  imports = [
    ../extra-completions
  ];

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    defaultKeymap = "viins";
    dotDir = config.xdg.configHome + "/zsh";

    dirHashes = {
      dl = "$HOME/Downloads";
      docs = "$HOME/Documents";
      pics = "$HOME/Pictures";
      vids = "$HOME/Videos";
      mss = "$HOME/Music";
    };

    sessionVariables = {
      DIRENV_LOG_FORMAT = "";
      LC_ALL = "en_US.UTF-8";
      PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD = 1;
    };

    shellAliases = with lib;
    with pkgs; {
      cat = "${getExe bat} --color=always --theme=base16 --style=plain --paging=never";
      la = "${getExe eza} -lah --tree";
      ls = "${getExe eza} -h --git --icons --color=auto --group-directories-first -s extension";
      tree = "${getExe eza} --tree --icons --tree";

      du = getExe dust;
      grep = getExe ripgrep;
      ps = getExe procs;

      cp = "cp -iv";
      rm = "rm -iv";
      mv = "mv -iv";

      nb = "nix-build";
      nd = "nix develop";
      nr = "nix run";
      ns = "nix-shell";
      nu = "nix-update";
      nod = "nix-on-droid";
      hm = "home-manager";

      awsume = ". awsume";
    };

    initContent = lib.mkOrder 550 ''
      eval "$(${pkgs.starship}/bin/starship init zsh)"
      export GOPATH=$HOME/go
      export PATH=$PATH:$GOPATH/bin
      fpath+=("$HOME/.config/zsh/extra-completions")

      while read -r option; do
        setopt $option
      done <<-EOF
      AUTO_CD
      CDABLE_VARS
      EOF

      while read -r option; do
        unsetopt $option
      done <<-EOF
      FLOW_CONTROL
      MENU_COMPLETE
      EOF

      if [ -d "/opt/homebrew/bin" ]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
      fi
      export PATH="/opt/homebrew/opt/postgresql@18/bin:$PATH"

      export PATH="$HOME/.opencode/bin:$PATH"
      export PATH="$HOME/.local/bin:$PATH"

      # fnm must come last so its node shadows homebrew's
      export PATH="$HOME/.local/share/fnm:$PATH"
      eval "$(fnm env --use-on-cd --shell zsh)"

      [ -f "$HOME/.config/.keys" ] && source "$HOME/.config/.keys"

      alias claude-work="CLAUDE_CONFIG_DIR=$HOME/.claude-work claude"
      alias cj="CLAUDE_CONFIG_DIR=$HOME/.claude-jose claude"
      alias cn="CLAUDE_CONFIG_DIR=$HOME/.claude-nsc claude"

      # Claude Code through a third-party gateway. Set these in ~/.config/.keys:
      #   CLAUDE_API_BASE_URL  gateway URL (must serve the Anthropic Messages API)
      #   CLAUDE_API_KEY       the gateway's API key (sent as a Bearer token)
      #   CLAUDE_API_MODEL     optional: main model id
      #   CLAUDE_API_SMALL_MODEL optional: fast model for background tasks
      claude-api() {
        (
          export CLAUDE_CONFIG_DIR="$HOME/.claude-api"
          export ANTHROPIC_BASE_URL="''${CLAUDE_API_BASE_URL:?set CLAUDE_API_BASE_URL in ~/.config/.keys}"
          export ANTHROPIC_AUTH_TOKEN="''${CLAUDE_API_KEY:?set CLAUDE_API_KEY in ~/.config/.keys}"
          unset ANTHROPIC_API_KEY
          [ -n "$CLAUDE_API_MODEL" ] && export ANTHROPIC_MODEL="$CLAUDE_API_MODEL"
          [ -n "$CLAUDE_API_SMALL_MODEL" ] && export ANTHROPIC_DEFAULT_HAIKU_MODEL="$CLAUDE_API_SMALL_MODEL"
          exec claude "$@"
        )
      }
    '';

    antidote = {
      enable = true;
      plugins = [
        "zsh-users/zsh-autosuggestions"
        "zsh-users/zsh-syntax-highlighting"
        "zsh-users/zsh-history-substring-search"
        "zsh-users/zsh-completions"

        "Aloxaf/fzf-tab"
        "hlissner/zsh-autopair"
        "MichaelAquilina/zsh-you-should-use"
        "jeffreytse/zsh-vi-mode"
      ];
    };
  };
}
