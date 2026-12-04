---
name: variants
description: Explore N visual or behavioural directions in parallel — one git worktree, branch, dev server and agent per variant — then promote the one the user picks and discard the rest.
disable-model-invocation: true
---

# Variants

Use when the user wants to *see* several directions for something before
choosing ("make 3 variants", "3 proposals in worktrees"). Each variant gets
its own worktree, branch and running dev server, is built in parallel by its
own agent, and is compared in the browser. The winner is fast-forwarded into
the user's branch; the rest are deleted.

The scripts in `scripts/` own every mechanical step: worktrees, installs,
ports, detached servers, status, safe promotion and cleanup. Run them; don't
redo their work by hand. They keep state in `<git-common-dir>/variants/<name>/`
and take an experiment `<name>` (lowercase, hyphens) that prefixes every
branch (`<name>/a`, `<name>/base`).

## Steps

1. **Frame the directions.** If the user asked for a plan first (e.g. a
   strategy kernel), present it and wait. Otherwise state the N directions in
   one line each before building. They must differ in *concept*, not in
   parameters: "swell" / "pulse travelling through" / "echo rings", not three
   sizes of one swell. **Done when:** N named, distinct directions.

2. **Build the shared base, if the variants need common plumbing** (a new
   hook, a markup format, a shared helper). Run `scripts/spawn.sh <name> base`,
   build and verify the plumbing in that worktree with a trivial placeholder
   look, then commit it on `<name>/base`. Variants spawned after this branch
   from it automatically. Skip this when the variants only touch one file
   each. **Done when:** the base is committed and renders in the browser, or
   you decided none is needed.

   - The base starts from the main checkout's last commit, so uncommitted
     work there is not in it. If the variants need it, copy those files into
     the base and commit them there as their own commit; `promote.sh` later
     recognises them and stashes the duplicates instead of conflicting.

3. **Spawn.** `scripts/spawn.sh <name> <N>`. It creates the worktrees,
   installs, picks free ports from 3001 and starts every dev server
   detached. Pass `--dev "<cmd with {port}>"` when the repo has no
   `package.json` `dev` script or uses another port flag. **Done when:** it
   prints one URL per variant and `scripts/status.sh <name>` shows them all up.

4. **Brief one agent per variant, in parallel.** Fill in
   [references/agent-brief.md](references/agent-brief.md) for each and send
   them in a single message. Give each its worktree, port, concept, the
   user's taste so far (verbatim), and the shared files it shouldn't touch.
   **Done when:** every agent has reported a commit SHA.

5. **Check and present.** Run `scripts/status.sh <name>`: every variant must
   be committed (DIRTY 0) and up. Then give the user one table: variant, URL,
   one line on what they'll see. Add only what changes their choice — a
   shared-file change one agent made, anything unverified (phone layout,
   reduced motion), anything that spills onto neighbouring content.
   **Done when:** the user has the table.

6. **Iterate on feedback.** Apply it in the named worktree(s) yourself, or
   send it to that variant's agent. A change that applies to all variants
   goes in each worktree. Commit each change on its variant's branch.
   **Done when:** each requested change is committed and visible at its URL.

7. **Discard the rest, promote the winner.** When the user picks:
   `scripts/teardown.sh <name> <every losing slot>` then
   `scripts/promote.sh <name> <winner>`. Promote fast-forwards the main
   checkout's branch, stashes (never drops) uncommitted changes the winner
   already carries, refuses anything else, and removes the winner's and the
   base's worktrees and branches. Don't push unless asked. **Done when:**
   `scripts/status.sh` lists no experiment `<name>`, `git worktree list`
   shows only the main checkout, and the user knows about any stash it made.

## Rules

- **Never start a dev server from a tool call that times out.** The scripts
  start them with `nohup`, detached; a server started as a background tool
  task dies at the tool's time limit. Restart with
  `scripts/serve.sh <name> restart [slot]`.
- **One browser tab per agent, one scratch folder per agent.** Agents
  sharing a tab fight over it; agents sharing a helper file overwrite each
  other. The brief makes both explicit.
- **A type-check is not a render check.** Shaders, CSS, canvas and layout
  only fail in the browser. Every variant and the base are checked there
  before being presented.
- **Measure, don't guess, timing tied to the screen.** When an effect is
  keyed to scroll or position ("legible at 20% of the way up"), measure the
  real start and end positions in the browser and put them in named
  constants.
- **Losers are deleted only on the user's word.** `teardown.sh` deletes
  unmerged branches, printing each SHA so it can be recovered.
- **Keep the user's own worktree out of it.** Never edit the main checkout
  while variants are live, except through `promote.sh`.
