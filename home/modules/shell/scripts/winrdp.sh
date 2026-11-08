#!/usr/bin/env bash
container_name=windows
profile_dir="${XDG_DATA_HOME:-$HOME/.local/share}/remmina"
fail() { echo "winrdp: $*" >&2; notify-send winrdp "$*" || true; exit 1; }
for command in docker remmina notify-send nc; do
  command -v "$command" >/dev/null || { echo "winrdp: missing command: $command" >&2; exit 1; }
done
running=$(docker inspect --format '{{.State.Running}}' "$container_name") || fail "Container $container_name is unavailable"
if [[ $running == true ]]; then
  # Stopping this server disconnects its clients; never kill unrelated Remmina sessions.
  docker stop "$container_name" || fail "Could not stop $container_name"
  notify-send winrdp "Stopped $container_name"
  exit 0
fi
shopt -s nullglob nocaseglob
profiles=("$profile_dir"/*win10*.remmina)
[[ ${#profiles[@]} == 1 ]] || fail "Expected exactly one win10 Remmina profile in $profile_dir"
profile=${profiles[0]}
server=$(sed -n 's/^server=//p' "$profile" | head -n 1)
[[ -n $server ]] || fail "Missing server in $profile"
# Remmina supports host:port; bracketed IPv6 is handled explicitly.
if [[ $server =~ ^\[([^]]+)\](:([0-9]+))?$ ]]; then
  host=${BASH_REMATCH[1]}
  port=${BASH_REMATCH[3]:-3389}
elif [[ $server == *:* && $server != *:*:* ]]; then
  host=${server%:*}; port=${server##*:}
else
  host=$server; port=3389
fi
[[ $port =~ ^[0-9]+$ && -n $host ]] || fail "Invalid RDP server: $server"
docker start "$container_name" || fail "Could not start $container_name"
for ((attempt=0; attempt<30; attempt++)); do
  if nc -z -w 1 "$host" "$port"; then
    notify-send winrdp "Connecting to $server"
    exec remmina -c "$profile"
  fi
  sleep 1
done
fail "Timed out waiting for RDP at $server; container left running for diagnosis"
