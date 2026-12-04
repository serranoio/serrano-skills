#!/usr/bin/env bash
# status.sh [name]
#
# With a name: one line per slot of that experiment — branch, last commit,
# uncommitted file count, server state and URL, worktree path.
# Without: the experiments this repo has.
source "$(dirname "$0")/lib.sh"

common="$(git rev-parse --path-format=absolute --git-common-dir)"
if [ $# -eq 0 ]; then
  ls "$common/variants" 2>/dev/null || say "no experiments"
  exit 0
fi

name="$1"
dir="$(state_dir "$name")"
[ -d "$dir" ] || die "no experiment '$name'"
printf "%-5s %-16s %-9s %-42s %-6s %-5s %s\n" SLOT BRANCH COMMIT SUBJECT DIRTY UP URL/PATH
for slot in $(letters "$dir"); do
  path="$(cat "$dir/$slot.path")"; port="$(cat "$dir/$slot.port")"; branch="$(cat "$dir/$slot.branch")"
  if [ -d "$path" ]; then
    commit="$(git -C "$path" log -1 --format=%h)"
    subject="$(git -C "$path" log -1 --format=%s | cut -c1-40)"
    dirty="$(git -C "$path" status --porcelain | wc -l | tr -d ' ')"
  else
    commit="-"; subject="(worktree missing)"; dirty="-"
  fi
  up="no"; http_up "$port" && up="yes"
  printf "%-5s %-16s %-9s %-42s %-6s %-5s %s\n" "$slot" "$branch" "$commit" "$subject" "$dirty" "$up" "http://localhost:$port/  $path"
done
