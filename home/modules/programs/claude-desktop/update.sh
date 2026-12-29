# shellcheck shell=bash
# Usage: claude-desktop-update [--rollback]
# Installs the newest release from Anthropic's signed apt repository.
repo=https://downloads.claude.ai/claude-desktop/apt/stable
dir=$CLAUDE_DESKTOP_DIR
arch=$CLAUDE_DESKTOP_ARCH

mkdir -p "$dir/versions"
exec 9>"$dir/.lock"
flock -n 9 || { echo "Another update is running." >&2; exit 1; }

current=$(basename "$(readlink "$dir/current" || true)")

link() { # name version
  ln -sfn "versions/$2" "$dir/.$1.new"
  mv -Tf "$dir/.$1.new" "$dir/$1"
}

case "${1:-}" in
  "") ;;
  --rollback)
    previous=$(basename "$(readlink "$dir/previous" || true)")
    [[ -n $previous && -d $dir/versions/$previous ]] || { echo "No previous version." >&2; exit 1; }
    # Keep the timer from reinstalling the version just rejected.
    echo "$current" >"$dir/skip"
    link current "$previous"
    rm -f "$dir/previous"
    echo "Rolled back to $previous; $current will be skipped. Restart Claude Desktop to use it."
    exit
    ;;
  *) echo "Usage: claude-desktop-update [--rollback]" >&2; exit 2 ;;
esac

tmp=$(mktemp -d "$dir/.tmp.XXXXXX")
trap 'rm -rf "$tmp"' EXIT

fetch() { # path output
  curl -fsSL --proto '=https' --retry 5 --retry-all-errors --connect-timeout 20 "$repo/$1" -o "$2"
}
verify() { # sha256 file
  echo "$1  $2" | sha256sum --check --quiet --strict
}

# Release signature -> Packages hash -> .deb hash. The detached signature is used
# because gpgv rejects Anthropic's (valid) clearsigned InRelease.
fetch dists/stable/Release "$tmp/Release"
fetch dists/stable/Release.gpg "$tmp/Release.gpg"
gpgv --keyring "$CLAUDE_DESKTOP_KEYRING" "$tmp/Release.gpg" "$tmp/Release" 2>"$tmp/gpgv.log" || {
  cat "$tmp/gpgv.log" >&2
  exit 1
}
valid_until=$(sed -n 's/^Valid-Until: //p' "$tmp/Release")
if [[ -n $valid_until && $(date -d "$valid_until" +%s) -lt $(date +%s) ]]; then
  echo "Repository metadata expired on $valid_until." >&2
  exit 1
fi
index=main/binary-$arch/Packages
index_hash=$(awk -v f="$index" '/^[^ ]/ {s = ($1 == "SHA256:")} s && $3 == f {print $1}' "$tmp/Release")
fetch "dists/stable/$index" "$tmp/Packages"
verify "$index_hash" "$tmp/Packages"

latest=
while read -r version file hash; do
  if [[ -z $latest ]] || dpkg --compare-versions "$version" gt "$latest"; then
    latest=$version latest_file=$file latest_hash=$hash
  fi
done < <(awk -v RS= -F '\n' '{
  p = v = f = h = ""
  for (i = 1; i <= NF; i++) {
    split($i, kv, ": ")
    if (kv[1] == "Package") p = kv[2]
    if (kv[1] == "Version") v = kv[2]
    if (kv[1] == "Filename") f = kv[2]
    if (kv[1] == "SHA256") h = kv[2]
  }
  if (p == "claude-desktop") print v, f, h
}' "$tmp/Packages")
[[ $latest =~ ^[0-9][0-9A-Za-z.+~-]*$ ]] || { echo "No usable version in the repository." >&2; exit 1; }

if [[ -n $current ]] && dpkg --compare-versions "$latest" le "$current"; then
  echo "Claude Desktop $current is up to date."
  exit
fi
if [[ -f $dir/skip ]] && dpkg --compare-versions "$latest" le "$(<"$dir/skip")"; then
  echo "Skipping $latest after a rollback; remove $dir/skip to allow it."
  exit
fi

echo "Downloading Claude Desktop $latest..."
fetch "$latest_file" "$tmp/claude.deb"
verify "$latest_hash" "$tmp/claude.deb"
dpkg-deb -x "$tmp/claude.deb" "$tmp/root"
chmod u-s "$tmp/root/usr/lib/claude-desktop/chrome-sandbox"
[[ -x $tmp/root/usr/lib/claude-desktop/claude-desktop ]]

rm -rf "$dir/versions/$latest"
mv "$tmp/root" "$dir/versions/$latest"
[[ -z $current ]] || link previous "$current"
link current "$latest"
rm -f "$dir/skip"
echo "Installed Claude Desktop $latest. Restart the app if it is running."

# Keep current, previous and any version still running.
running=$(find /proc -maxdepth 2 -name exe -user "$(id -u)" -printf '%l\n' 2>/dev/null || true)
for path in "$dir"/versions/*; do
  name=$(basename "$path")
  if [[ $name != "$latest" && $name != "$current" && $running != *"$dir/versions/$name/"* ]]; then
    rm -rf "$path"
  fi
done
