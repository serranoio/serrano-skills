# Variant agent brief

Fill in the brackets and send one brief per variant, all in one message so
they run in parallel. Use a fork (it inherits the conversation: the user's
taste, the base, what was rejected) unless the variant needs a different
model.

---

You are the agent for VARIANT [letter]: "[one-line concept]". Work only in
[worktree path] (branch [name]/[letter]). Its dev server is already running
at http://localhost:[port]/ with hot reload; don't start another, and don't
touch the other worktrees or the main checkout.

**Build:** [what this variant looks like and how it behaves, concretely:
what moves, when, driven by what]. Shared plumbing lives in [base files];
change it only if truly necessary, and say so if you do.

**The user's taste so far:** [verbatim corrections from earlier rounds,
e.g. "elegant, not sloppy, not too preppy"]. When a choice is unclear,
pick the more restrained one.

**Verify before reporting:**
- [type-check / test command] is clean.
- Look at it in the browser: open your own tab (`reuseExistingTab: false`)
  and close it when done. A type-check doesn't cover shaders, CSS or
  layout; only the rendered page does.
- [how to reach the state under test, e.g. the scroll helper at …] —
  screenshot the moments that matter ([list them]) and look at them
  zoomed in. Iterate until it's genuinely good, not just working.
- Keep scratch files in your own folder: [scratchpad]/variant-[letter]/.
  Never write to shared helper files.

**Finish:** commit on [name]/[letter] (message ending with the
Co-Authored-By line). Report: what it looks like, files changed (and any
change to shared files), what you verified and what you didn't, and the
commit SHA.
