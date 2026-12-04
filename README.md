# Strategy Kernel

An agent skill for diagnosing a problem, setting a guiding policy, selecting a solution when alternatives matter, and turning the selected approach into coherent actions and an execution plan.

## Workflow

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

## Installation

Clone this repository and copy the entire `strategy-kernel` directory into your agent's skills directory. Keep `SKILL.md` and `references/` together.

## Usage

Ask your agent to use the Strategy Kernel skill to diagnose a problem, choose among solution approaches, or form a coherent action plan.

> Use strategy-kernel to help me decide what to build next and form a coherent action plan.

See [SKILL.md](strategy-kernel/SKILL.md) for the workflow and [references/](strategy-kernel/references/) for supporting guidance.

## License

[MIT](LICENSE)
