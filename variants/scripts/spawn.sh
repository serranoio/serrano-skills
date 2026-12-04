#!/usr/bin/env bash
# spawn.sh <name> <count> [--from <ref>] [--port <start>] [--dev "<cmd with {port}>"]
#          [--install "<cmd>|none"] [--no-serve]
# spawn.sh <name> base [--from <ref>] [--port <start>] …
#
# Creates <count> variant worktrees for experiment <name>, each on its own
# branch (<name>/a, <name>/b, …) in a sibling folder (../<repo>-<name>-a, …),
# installs dependencies in each, gives each a free port and starts its dev
# server (detached, so no tool timeout kills it). Running it again adds more
# variants after the last letter.
#
# `base` instead of a count makes the shared-base worktree (<name>/base) that
# the variants then branch from; variants spawned afterwards start from it.
# --from defaults to <name>/base when it exists, else the main checkout's HEAD.
source "$(dirname "$0")/lib.sh"

[ $# -ge 2 ] || die "usage: spawn.sh <name> <count|base> [--from <ref>] [--port <start>] [--dev \"<cmd {port}>\"] [--install \"<cmd>\"] [--no-serve]"
name="$1"; what="$2"; shift 2
check_name "$name"
from=""; port_start=3001; dev=""; install=""; serve=1
while [ $# -gt 0 ]; do
  case "$1" in
    --from) from="$2"; shift 2 ;;
    --port) port_start="$2"; shift 2 ;;
    --dev) dev="$2"; shift 2 ;;
    --install) install="$2"; shift 2 ;;
    --no-serve) serve=0; shift ;;
    *) die "unknown option $1" ;;
  esac
done

root="$(main_root)"
dir="$(state_dir "$name")"
mkdir -p "$dir"

# Settings stick to the experiment, so later spawns and serves reuse them.
[ -n "$dev" ] && echo "$dev" > "$dir/dev"
if [ "$install" = none ]; then : > "$dir/install"; elif [ -n "$install" ]; then echo "$install" > "$dir/install"; fi
[ -f "$dir/dev" ] || detect_dev "$root" > "$dir/dev"
[ -f "$dir/install" ] || detect_install "$root" > "$dir/install"
dev="$(cat "$dir/dev")"; install="$(cat "$dir/install")"

if [ -z "$from" ]; then
  if git -C "$root" rev-parse --verify -q "refs/heads/$name/base" >/dev/null; then from="$name/base"
  else from="$(git -C "$root" rev-parse HEAD)"
  fi
fi
git -C "$root" rev-parse --verify -q "$from^{commit}" >/dev/null || die "--from '$from' is not a commit"

if [ "$what" = "base" ]; then
  slots="base"
else
  [[ "$what" =~ ^[0-9]+$ ]] && [ "$what" -ge 1 ] || die "count must be a positive number or 'base'"
  existing="$(letters "$dir" | { grep -vx base || true; } | wc -l | tr -d ' ')"
  [ $((existing + what)) -le 26 ] || die "at most 26 variants"
  slots=""
  for i in $(seq $((existing + 1)) $((existing + what))); do slots="$slots $(letter_for "$i")"; done
fi

for slot in $slots; do
  path="$(worktree_path "$name" "$slot")"
  branch="$name/$slot"
  [ -e "$path" ] && die "$path already exists"
  git -C "$root" rev-parse --verify -q "refs/heads/$branch" >/dev/null && die "branch $branch already exists"
  git -C "$root" worktree add -q -b "$branch" "$path" "$from"
  port="$(free_port "$port_start")"
  echo "$port" > "$dir/$slot.port"
  echo "$path" > "$dir/$slot.path"
  echo "$branch" > "$dir/$slot.branch"
  if [ -n "$install" ]; then
    (cd "$path" && sh -c "$install" > "$dir/$slot.install.log" 2>&1) || die "install failed in $path (see $dir/$slot.install.log)"
  fi
  say "$slot: $branch at $path (port $port, from $(git -C "$root" rev-parse --short "$from"))"
done

if [ "$serve" = 1 ] && [ "$what" != "base" ]; then
  [ -n "$dev" ] || die "no dev command found; pass --dev \"<cmd with {port}>\" or --no-serve"
  "$(dirname "$0")/serve.sh" "$name" start $slots
fi
