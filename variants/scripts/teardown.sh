#!/usr/bin/env bash
# teardown.sh <name> <slot…|--all> [--force]
#
# Stops the named slots' servers, removes their worktrees and deletes their
# branches. Naming a slot is the decision to discard it: an unmerged branch
# is deleted too, and its last commit is printed so it can be recovered
# (git branch <branch> <sha>). A worktree with uncommitted changes is
# refused unless --force.
source "$(dirname "$0")/lib.sh"

[ $# -ge 2 ] || die "usage: teardown.sh <name> <slot…|--all> [--force]"
name="$1"; shift
dir="$(state_dir "$name")"
[ -d "$dir" ] || die "no experiment '$name'"
force=0; slots=""
for arg in "$@"; do
  case "$arg" in
    --force) force=1 ;;
    --all) slots="$(letters "$dir")" ;;
    *) slots="$slots $arg" ;;
  esac
done
root="$(main_root)"

for slot in $slots; do
  [ -f "$dir/$slot.port" ] || die "no slot '$slot' in '$name'"
  path="$(cat "$dir/$slot.path")"; branch="$(cat "$dir/$slot.branch")"
  if [ -d "$path" ] && [ "$force" = 0 ] && [ -n "$(git -C "$path" status --porcelain)" ]; then
    die "$slot has uncommitted changes in $path; commit them or pass --force"
  fi
done

for slot in $slots; do
  path="$(cat "$dir/$slot.path")"; branch="$(cat "$dir/$slot.branch")"
  "$(dirname "$0")/serve.sh" "$name" stop "$slot" >/dev/null
  if [ -d "$path" ]; then git -C "$root" worktree remove --force "$path"; fi
  if git -C "$root" rev-parse --verify -q "refs/heads/$branch" >/dev/null; then
    sha="$(git -C "$root" rev-parse --short "$branch")"
    git -C "$root" branch -D "$branch" >/dev/null
    say "$slot: removed $path, deleted $branch (was $sha)"
  else
    say "$slot: removed $path"
  fi
  rm -f "$dir/$slot".*
done

if [ -z "$(ls -A "$dir")" ] || [ -z "$(letters "$dir")" ]; then
  rm -rf "$dir"
  say "experiment '$name' is gone"
fi
