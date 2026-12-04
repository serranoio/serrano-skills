# Serrano Skills

Agent skills for Claude Code and Codex.

| Skill | What it does |
|---|---|
| [strategy-kernel](strategy-kernel/SKILL.md) | Diagnose a problem, set a guiding policy, choose among approaches, and turn the choice into coherent actions and an execution plan. |
| [variants](variants/SKILL.md) | Build several directions in parallel, one git worktree, branch, dev server and agent each, then promote the one you pick and discard the rest. |

## Installation

Clone this repository and copy the skill directories you want into your agent's skills directory (`~/.claude/skills` for Claude Code, `~/.codex/skills` for Codex). Keep each skill's `SKILL.md` together with its `references/` and `scripts/`.

## Strategy Kernel

An agent skill for diagnosing a problem, setting a guiding policy, selecting a solution when alternatives matter, and turning the selected approach into coherent actions and an execution plan.

### Workflow

1. **Diagnosis** — define the problem from evidence. Keep the visible diagnosis problem-oriented.
2. **Guiding Policy** — set direction and decision criteria when they help.
3. **Solution Selection** — compare materially different approaches and pressure-test the choice when alternatives remain.
4. **Coherent Actions** — plan actions after selecting or recommending an approach.
5. **Execution Plan** — turn the actions into slices of buildable work, each with its proof, grouped into waves that can run in parallel.

```mermaid
flowchart TD
    R([Request]) --> I[Internal diagnosis<br/>resolve facts from context]
    I --> Q1{Path clear?}
    Q1 -- no --> D[Diagnosis]
    D --> G[Guiding Policy<br/>only when it adds a decision rule]
    G --> Q2{Several credible<br/>approaches?}
    Q2 -- yes --> S[Solution Selection<br/>options, pros, cons, recommendation]
    Q1 -- yes --> A[Coherent Actions]
    Q2 -- no --> A
    S --> A
    A --> E[Execution Plan<br/>slices grouped into parallel waves]
    E --> V{Adversarial review:<br/>does the chain hold?}
    V -- no, revise --> D
    V -- yes --> C([Planning checkpoint:<br/>stop for approval])
    C -- approved --> X([Implement])

    T[Jaded Architect tone] -.-> D & G & S & A & E
```

Solid arrows are the path a request takes. Stages on the left branch appear only when they change the outcome; a clear request goes straight to Coherent Actions. Nothing is implemented until the plan has been shown and approved.

The skill consolidates repeated points, applies the Jaded Architect tone, and uses a focused adversarial review to challenge decision-changing assumptions without turning every response into an exhaustive debate.

### Usage

Ask your agent to use the Strategy Kernel skill to diagnose a problem, choose among solution approaches, or form a coherent action plan.

> Use strategy-kernel to help me decide what to build next and form a coherent action plan.

See [SKILL.md](strategy-kernel/SKILL.md) for the workflow and [references/](strategy-kernel/references/) for supporting guidance.

## Variants

An agent skill for seeing several directions before choosing one. Each variant gets its own git worktree, branch and running dev server, and is built in parallel by its own agent. You compare them in the browser; the winner is fast-forwarded into your branch and the rest are deleted.

### Workflow

1. **Frame** — name N directions that differ in concept, not in parameters.
2. **Base** — build any plumbing the variants share, once, on its own branch.
3. **Spawn** — `scripts/spawn.sh <name> <N>` creates the worktrees, installs dependencies, picks free ports from 3001 and starts every dev server detached.
4. **Build** — one agent per variant, briefed in parallel from [references/agent-brief.md](variants/references/agent-brief.md).
5. **Compare** — `scripts/status.sh <name>` lists each variant's commit, server state and URL.
6. **Pick** — `scripts/teardown.sh` discards the losers; `scripts/promote.sh` fast-forwards your branch to the winner and stashes, never drops, uncommitted work it already carries.

The scripts need `git`, `bash`, `lsof` and `curl`, and detect bun, pnpm, yarn or npm from the lockfile. The skill sets `disable-model-invocation`, so it runs only when you call it.

### Usage

> /variants make 3 variants of the hero animation

See [SKILL.md](variants/SKILL.md) for the steps and rules.

## License

[MIT](LICENSE)
