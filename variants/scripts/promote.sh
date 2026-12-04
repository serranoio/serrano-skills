#!/usr/bin/env bash
# promote.sh <name> <slot>
#
# Fast-forwards the main checkout's branch to the winning variant, then
# removes the winner's worktree and branch and the shared base (both now
# merged). Never loses work in the main checkout:
#
# - The winner must be fully committed, and the main checkout's branch must
#   be an ancestor of it (a fast-forward); otherwise it stops and says why.
# - Uncommitted changes in the main checkout are allowed only when every
#   changed file is byte-for-byte the version some commit of the winner
#   already carries (e.g. work copied into the experiment's base). Those are
#   stashed — kept, not dropped — before the fast-forward. Any other
#   uncommitted change stops it.
#
# Losing variants are left alone; discard them with teardown.sh first.
source "$(dirname "$0")/lib.sh"

[ $# -eq 2 ] || die "usage: promote.sh <name> <slot>"
name="$1"; slot="$2"
dir="$(state_dir "$name")"
[ -f "$dir/$slot.port" ] || die "no slot '$slot' in '$name'"
root="$(main_root)"
path="$(cat "$dir/$slot.path")"; branch="$(cat "$dir/$slot.branch")"
target="$(git -C "$root" symbolic-ref --quiet --short HEAD)" || die "the main checkout is on a detached HEAD"

[ -z "$(git -C "$path" status --porcelain)" ] || die "$slot has uncommitted changes in $path; commit them first"
git -C "$root" merge-base --is-ancestor "$target" "$branch" ||
  die "$target is not an ancestor of $branch; rebase $branch onto $target in $path (or merge $target into it), then promote again"

# Uncommitted changes in the main checkout: each must already be in the winner.
changed="$(git -C "$root" diff --name-only HEAD)"
if [ -n "$changed" ]; then
  commits="$(git -C "$root" rev-list "$target..$branch")"
  stray=""
  for file in $changed; do
    blob="$(git -C "$root" hash-object -- "$file" 2>/dev/null || echo deleted)"
    found=0
    for c in $commits; do
      if [ "$(git -C "$root" rev-parse -q --verify "$c:$file" 2>/dev/null || echo deleted)" = "$blob" ]; then found=1; break; fi
    done
    [ "$found" = 1 ] || stray="$stray $file"
  done
  [ -z "$stray" ] || die "uncommitted changes in $root that $branch doesn't carry:$stray — commit or stash them yourself, then promote again"
  git -C "$root" stash push -q -m "variants: $name — already in $branch" -- $changed
  say "stashed uncommitted changes already carried by $branch (kept as $(git -C "$root" stash list -1 --format=%gd))"
fi

git -C "$root" merge --ff-only -q "$branch"
say "$target fast-forwarded to $(git -C "$root" log -1 --format='%h %s')"

# The winner and the base are merged now; remove them.
rest="$slot"
[ -f "$dir/base.port" ] && rest="$rest base"
"$(dirname "$0")/teardown.sh" "$name" $rest

left="$( [ -d "$dir" ] && letters "$dir" | tr '\n' ' ' || true)"
[ -z "$left" ] || say "still here (not merged): $left— discard with teardown.sh $name $left"
