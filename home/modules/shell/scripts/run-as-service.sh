#!/usr/bin/env bash
if [[ $# -eq 0 ]]; then
  echo "Usage: run-as-service command [arguments...]" >&2
  exit 2
fi
exec systemd-run --user --wait --collect \
  --slice=app-manual.slice --property=ExitType=cgroup \
  -- "${home_environment:?Home environment launcher is required}" "$@"
