#!/usr/bin/env bash
# Keep recent generations so routine cleanup does not destroy rollback history.
if [[ $# -gt 0 ]]; then
  echo 'Usage: clean (user only) or clean-system (root only); retains 30 days' >&2
  exit 2
fi
exec nix-collect-garbage --delete-older-than 30d
