#!/usr/bin/env bash
# Format repository Nix sources, leaving generated machine inventory untouched.
mapfile -d '' files < <(rg --files --hidden -0 -g '*.nix' -g '!**/hardware-configuration.nix' -g '!.git/**')
if [[ ${#files[@]} -eq 0 ]]; then
  exit 0
fi
exec alejandra "$@" "${files[@]}"
