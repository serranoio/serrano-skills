# Shared helpers for the variants scripts. Source it; don't run it.
# Bash 3.2 compatible (macOS): no associative arrays, no mapfile.

set -euo pipefail

die() { echo "variants: $*" >&2; exit 1; }
say() { echo "variants: $*"; }

# The main checkout of the repo we're in (not a variant worktree).
main_root() {
  local common
  common="$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)" || die "not inside a git repository"
  dirname "$common"
}

# Per-experiment state lives inside .git, so it is shared by every worktree
# and never committed: <git-common-dir>/variants/<name>/
state_dir() {
  local common
  common="$(git rev-parse --path-format=absolute --git-common-dir)"
  echo "$common/variants/$1"
}

# Experiment names become branch prefixes and folder suffixes.
check_name() {
  [[ "$1" =~ ^[a-z0-9][a-z0-9-]*$ ]] || die "name '$1' must be lowercase letters, digits and hyphens"
}

# Worktree folder for one variant (or the shared base): a sibling of the
# main checkout, e.g. ../myrepo-hero-b
worktree_path() {
  local root
  root="$(main_root)"
  echo "$(dirname "$root")/$(basename "$root")-$1-$2"
}

# The slots of an experiment from its state: the base first (if any), then
# the variants a, b, c, …
letters() {
  local dir="$1" f
  [ -e "$dir/base.port" ] && echo base
  for f in "$dir"/*.port; do
    [ -e "$f" ] || continue
    [ "$(basename "$f" .port)" = base ] || basename "$f" .port
  done
}

# a, b, c, … for 1..26
letter_for() {
  local alphabet="abcdefghijklmnopqrstuvwxyz"
  echo "${alphabet:$(($1 - 1)):1}"
}

port_in_use() {
  lsof -nP -iTCP:"$1" -sTCP:LISTEN >/dev/null 2>&1
}

# The next free port at or after $1 not already claimed by this repo's experiments.
free_port() {
  local port="$1" common claimed
  common="$(git rev-parse --path-format=absolute --git-common-dir)"
  while :; do
    claimed="$(cat "$common"/variants/*/*.port 2>/dev/null | grep -cx "$port" || true)"
    if [ "$claimed" = "0" ] && ! port_in_use "$port"; then
      echo "$port"
      return
    fi
    port=$((port + 1))
  done
}

# Install command for the checkout in $1, from its lockfile.
detect_install() {
  local dir="$1"
  if [ -f "$dir/bun.lock" ] || [ -f "$dir/bun.lockb" ]; then echo "bun install"
  elif [ -f "$dir/pnpm-lock.yaml" ]; then echo "pnpm install --frozen-lockfile"
  elif [ -f "$dir/yarn.lock" ]; then echo "yarn install --frozen-lockfile"
  elif [ -f "$dir/package-lock.json" ]; then echo "npm ci"
  elif [ -f "$dir/package.json" ]; then echo "npm install"
  else echo ""
  fi
}

# Dev-server command for the checkout in $1, with {port} where the port goes.
detect_dev() {
  local dir="$1"
  [ -f "$dir/package.json" ] || { echo ""; return; }
  grep -q '"dev"[[:space:]]*:' "$dir/package.json" || { echo ""; return; }
  if [ -f "$dir/bun.lock" ] || [ -f "$dir/bun.lockb" ]; then echo "bun --bun run dev --port {port}"
  elif [ -f "$dir/pnpm-lock.yaml" ]; then echo "pnpm run dev --port {port}"
  elif [ -f "$dir/yarn.lock" ]; then echo "yarn dev --port {port}"
  else echo "npm run dev -- --port {port}"
  fi
}

http_up() {
  [ "$(curl -s -o /dev/null -w '%{http_code}' --max-time 3 "http://localhost:$1/" || true)" != "000" ]
}
