#!/bin/sh
# Install a zsh setup on iSH (iPhone/iPad, Alpine Linux on emulated 32-bit x86)
# that mirrors home/modules/shell/programs/{zsh,starship}.nix without Nix.
#
# Usage (inside iSH):
#   apk add curl
#   curl -fsSL https://raw.githubusercontent.com/ducnguyen96/gorgeos/main/scripts/ish/install-zsh.sh | sh
#   # or, from a checkout: sh scripts/ish/install-zsh.sh
#
# Options:
#   --no-chsh   keep the current login shell
#   --lite      skip the slowest plugins (syntax highlighting, autosuggestions,
#               fzf-tab, vi-mode) for a faster prompt on older devices
#
# Re-running is safe: generated files are overwritten, other existing files
# are backed up with a .bak.<timestamp> suffix first.
set -eu

CHANGE_SHELL=1
LITE=0
for arg in "$@"; do
  case "$arg" in
    --no-chsh) CHANGE_SHELL=0 ;;
    --lite) LITE=1 ;;
    -h | --help)
      sed -n '2,16p' "$0" 2>/dev/null || true
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 2
      ;;
  esac
done

MARKER="# managed by gorgeos scripts/ish/install-zsh.sh"
CONFIG_HOME=${XDG_CONFIG_HOME:-$HOME/.config}
ZDOT="$CONFIG_HOME/zsh"
STAMP=$(date +%Y%m%d%H%M%S)

log() { printf '\033[1;32m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33mwarning:\033[0m %s\n' "$*" >&2; }

if [ ! -f /etc/alpine-release ]; then
  warn "this script targets Alpine Linux (iSH); continuing anyway"
fi

if [ "$(id -u)" -eq 0 ]; then
  SUDO=""
elif command -v sudo >/dev/null 2>&1; then
  SUDO="sudo"
elif command -v doas >/dev/null 2>&1; then
  SUDO="doas"
else
  echo "Run as root (the iSH default) or install sudo/doas." >&2
  exit 1
fi

# Write stdin to $1, backing up a pre-existing file we did not generate.
write_file() {
  target=$1
  mkdir -p "$(dirname "$target")"
  if [ -f "$target" ] && ! grep -qF "$MARKER" "$target"; then
    mv "$target" "$target.bak.$STAMP"
    warn "backed up existing $target to $target.bak.$STAMP"
  fi
  cat >"$target"
}

# ---------------------------------------------------------------- packages
log "Updating package index"
$SUDO apk update

log "Installing required packages"
$SUDO apk add zsh git ncurses less coreutils

# Optional tools: Alpine releases (and the x86 port) differ in what they
# ship, so install each one separately and report what is missing.
missing=""
for pkg in starship fzf eza bat ripgrep fd zoxide direnv dust procs; do
  if ! $SUDO apk add "$pkg" >/dev/null 2>&1; then
    missing="$missing $pkg"
  fi
done
if [ -n "$missing" ]; then
  warn "not available in this Alpine release:$missing"
  warn "they will be skipped; a newer Alpine release in /etc/apk/repositories may provide them"
fi

# ---------------------------------------------------------------- antidote
ANTIDOTE_DIR="$HOME/.antidote"
if [ -d "$ANTIDOTE_DIR/.git" ]; then
  log "Updating antidote"
  git -C "$ANTIDOTE_DIR" pull --ff-only --quiet || warn "could not update antidote"
else
  log "Installing antidote"
  git clone --depth=1 --quiet https://github.com/mattmc3/antidote.git "$ANTIDOTE_DIR"
fi

# ---------------------------------------------------------------- config files
log "Writing zsh configuration to $ZDOT"
mkdir -p "$ZDOT" "$HOME/.cache/zsh" "$HOME/.local/bin"

write_file "$HOME/.zshenv" <<EOF
$MARKER
export ZDOTDIR="$ZDOT"
EOF

# Plugins whose completions must be on fpath before compinit runs.
write_file "$ZDOT/.zsh_plugins_pre.txt" <<EOF
$MARKER
zsh-users/zsh-completions kind:fpath path:src
EOF

# Same plugin list as zsh.nix; order matters: fzf-tab before widget wrappers.
{
  echo "$MARKER"
  if [ "$LITE" -eq 0 ]; then
    echo "Aloxaf/fzf-tab"
    echo "jeffreytse/zsh-vi-mode"
  fi
  echo "hlissner/zsh-autopair"
  echo "MichaelAquilina/zsh-you-should-use"
  echo "zsh-users/zsh-history-substring-search"
  if [ "$LITE" -eq 0 ]; then
    echo "zsh-users/zsh-autosuggestions"
    echo "zsh-users/zsh-syntax-highlighting"
  fi
} | write_file "$ZDOT/.zsh_plugins.txt"

write_file "$ZDOT/.zshrc" <<'EOF'
# managed by gorgeos scripts/ish/install-zsh.sh
# Mirrors home/modules/shell/programs/zsh.nix for iSH; edit local tweaks in
# $ZDOTDIR/local.zsh so re-running the installer keeps them.

# ---- history (Home Manager defaults)
HISTFILE="$ZDOTDIR/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt HIST_IGNORE_DUPS HIST_IGNORE_SPACE HIST_EXPIRE_DUPS_FIRST SHARE_HISTORY EXTENDED_HISTORY

# ---- options from zsh.nix
setopt AUTO_CD CDABLE_VARS
unsetopt FLOW_CONTROL MENU_COMPLETE
bindkey -v

# ---- environment
export DIRENV_LOG_FORMAT=""
export LC_ALL="en_US.UTF-8"
export STARSHIP_CACHE="$HOME/.cache/starship"
export GOPATH="$HOME/go"
export PATH="$HOME/.local/bin:$PATH:$GOPATH/bin"
if command -v nvim >/dev/null; then
  export EDITOR=nvim VISUAL=nvim
fi

# Cache the output of "<tool> init" scripts: forking them on every prompt
# start is slow under iSH's emulation. Regenerated when the binary changes.
_cached_init() {
  local name=$1; shift
  local bin=${commands[$1]}
  [[ -n $bin ]] || return 0
  local cache="$HOME/.cache/zsh/$name.zsh"
  if [[ ! -s $cache || $bin -nt $cache ]]; then
    "$@" >| "$cache" 2>/dev/null || return 0
  fi
  source "$cache"
}

# ---- completion; full security check at most once a day
source "$HOME/.antidote/antidote.zsh"
antidote load "$ZDOTDIR/.zsh_plugins_pre.txt"
fpath+=("$ZDOTDIR/extra-completions")
autoload -Uz compinit
_zdump="$HOME/.cache/zsh/zcompdump"
_stale=($_zdump(N.mh+24))
if [[ ! -s $_zdump || ${#_stale} -gt 0 ]]; then
  compinit -d "$_zdump"
else
  compinit -C -d "$_zdump"
fi
unset _zdump _stale

# ---- fzf key bindings (re-applied after zsh-vi-mode, which resets keymaps)
_load_fzf() {
  if fzf --zsh >/dev/null 2>&1; then
    _cached_init fzf fzf --zsh
  else
    [[ -r /usr/share/fzf/key-bindings.zsh ]] && source /usr/share/fzf/key-bindings.zsh
    [[ -r /usr/share/fzf/completion.zsh ]] && source /usr/share/fzf/completion.zsh
  fi
}
zvm_after_init_commands+=(_load_fzf)

# ---- plugins
antidote load "$ZDOTDIR/.zsh_plugins.txt"
(( ${+functions[zvm_init]} )) || _load_fzf

if (( ${+functions[history-substring-search-up]} )); then
  bindkey '^[[A' history-substring-search-up
  bindkey '^[[B' history-substring-search-down
  bindkey -M vicmd 'k' history-substring-search-up
  bindkey -M vicmd 'j' history-substring-search-down
fi

# ---- tools
(( $+commands[dircolors] )) && _cached_init dircolors dircolors -b
_cached_init zoxide zoxide init zsh --cmd cd
_cached_init direnv direnv hook zsh
_cached_init starship starship init zsh

# ---- aliases from zsh.nix (only for tools that are installed).
# eza icons are left off: iSH cannot use a Nerd Font.
(( $+commands[bat] )) && alias cat='bat --color=always --theme=base16 --style=plain --paging=never'
if (( $+commands[eza] )); then
  alias la='eza -lah --tree'
  alias ls='eza -h --git --color=auto --group-directories-first -s extension'
  alias tree='eza --tree'
fi
(( $+commands[dust] )) && alias du='dust'
(( $+commands[rg] )) && alias grep='rg'
(( $+commands[procs] )) && alias ps='procs'
alias cp='cp -iv'
alias rm='rm -iv'
alias mv='mv -iv'

[[ -f "$HOME/.config/.keys" ]] && source "$HOME/.config/.keys"
[[ -f "$ZDOTDIR/local.zsh" ]] && source "$ZDOTDIR/local.zsh"
EOF

# Same settings as starship.nix, plus a longer command timeout because git
# and version probes are slow under emulation.
write_file "$CONFIG_HOME/starship.toml" <<'EOF'
# managed by gorgeos scripts/ish/install-zsh.sh
scan_timeout = 10
command_timeout = 2000
add_newline = true
format = "$directory$git_branch$git_metrics$git_commit$git_state$git_status$all$character"

[line_break]
disabled = true

[character]
success_symbol = "[λ](green)"
error_symbol = "[λ](red)"
vimcmd_symbol = "[λ](green)"

[directory]
home_symbol = "home"
style = "cyan"
read_only = " ro"

[git_commit]
tag_symbol = " tag "

[git_branch]
style = "purple"
symbol = ""

[git_metrics]
added_style = "bold yellow"
deleted_style = "bold red"
disabled = false

[aws]
symbol = "aws "
[bun]
symbol = "bun "
[c]
symbol = "C "
[cmake]
symbol = "cmake "
[deno]
symbol = "deno "
[docker_context]
symbol = "docker "
[golang]
symbol = "go "
[java]
symbol = "java "
[lua]
symbol = "lua "
[memory_usage]
symbol = "memory "
[nix_shell]
symbol = "nix "
[nodejs]
symbol = "nodejs "
[package]
symbol = "pkg "
[perl]
symbol = "pl "
[python]
symbol = "py "
[ruby]
symbol = "rb "
[rust]
symbol = "rs "
[sudo]
symbol = "sudo "
[terraform]
symbol = "terraform "
[zig]
symbol = "zig "
EOF

# ---------------------------------------------------------------- plugins
# Fetch plugins now so the first shell does not stall on git clones.
log "Downloading zsh plugins (this is slow on iSH)"
ZDOTDIR="$ZDOT" zsh -c '
  source "$HOME/.antidote/antidote.zsh"
  antidote load "$ZDOTDIR/.zsh_plugins_pre.txt"
  antidote load "$ZDOTDIR/.zsh_plugins.txt"
' >/dev/null

# ---------------------------------------------------------------- login shell
if [ "$CHANGE_SHELL" -eq 1 ]; then
  ZSH_PATH=$(command -v zsh)
  user=$(id -un)
  current=$(awk -F: -v u="$user" '$1 == u { print $7 }' /etc/passwd)
  if [ "$current" != "$ZSH_PATH" ]; then
    log "Setting $ZSH_PATH as the login shell for $user"
    grep -qx "$ZSH_PATH" /etc/shells || echo "$ZSH_PATH" | $SUDO tee -a /etc/shells >/dev/null
    $SUDO sed -i "s|^\($user:[^:]*:[^:]*:[^:]*:[^:]*:[^:]*:\).*|\1$ZSH_PATH|" /etc/passwd
  fi
fi

log "Done. Restart iSH (or run: exec zsh) to start using zsh."
if [ -n "$missing" ]; then
  warn "skipped tools:$missing"
fi
