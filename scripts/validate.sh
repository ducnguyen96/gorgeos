#!/usr/bin/env bash
set -euo pipefail
flake=${1:-.}
system=$(nix eval --impure --raw --expr builtins.currentSystem)
nix flake check --no-write-lock-file --no-build "$flake"
nix build --no-write-lock-file --no-link "$flake#checks.$system.evaluation" \
  "$flake#checks.$system.helper-tests" "$flake#checks.$system.pre-commit"
case "$system" in
  x86_64-linux)
    nix build --no-write-lock-file --no-link "$flake#checks.$system.shell-helpers" \
      "$flake#nixosConfigurations.5560.config.system.build.toplevel" \
      "$flake#homeConfigurations.desktop@5560.activationPackage"
    ;;
  aarch64-linux)
    nix build --no-write-lock-file --no-link "$flake#checks.$system.shell-helpers" \
      "$flake#nixosConfigurations.mac.config.system.build.toplevel" \
      "$flake#homeConfigurations.desktop@mac.activationPackage" \
      "$flake#homeConfigurations.droid.activationPackage"
    # Upstream Droid uses a prebuilt proot store path and discovers UID/GID via IFD.
    # This validates packaging only; device activation must be built on the device.
    nix build --impure --no-write-lock-file --no-link \
      --extra-substituters https://nix-on-droid.cachix.org \
      --extra-trusted-public-keys 'nix-on-droid.cachix.org-1:56snoMJTXmDRC1Ei24CmKoUqvHJ9XCp+nidK7qkMQrU=' \
      "$flake#nixOnDroidConfigurations.default.activationPackage"
    ;;
  aarch64-darwin)
    nix build --no-write-lock-file --no-link "$flake#darwinConfigurations.silicon.system" \
      "$flake#homeConfigurations.mac.activationPackage"
    ;;
  *) echo "Unsupported validation platform: $system" >&2; exit 1 ;;
esac
