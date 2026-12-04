# Execution Plan

Write the Execution Plan in the same response as Coherent Actions, once an
approach is selected. Keep the two distinct:

- Coherent Actions name the moves that carry out the Guiding Policy.
- The Execution Plan names the work that builds and proves those moves.

One action may need several slices; one slice may serve several actions. Do not
restate an action's rationale in its slices.

## Slices

A slice is the smallest unit of work that can be built and proven on its own.
For each slice, give:

- an ID (`E1`, `E2`, …) and the action IDs it serves
- the files it adds, modifies or deletes
- its proof: the command or observable check, and the expected result
- its owner or handoff boundary, when known

## Waves

Group slices into numbered waves for parallel work:

- Every slice in a wave can run at the same time; it depends only on slices in
  earlier waves.
- Place each slice in the earliest wave its dependencies allow. Split a slice
  when only part of it blocks later work.
- Two slices in one wave must not change the same file.

Precede the slices with a fenced `mermaid` diagram (`flowchart LR`): one
subgraph per wave, one node per slice labeled with its ID and action IDs, and
edges for real dependencies only.

## Revising

When revising the plan, reprint it in full. During implementation, reprint it
with each slice's status when a slice completes.
