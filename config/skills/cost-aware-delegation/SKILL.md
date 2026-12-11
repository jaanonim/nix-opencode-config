---
name: cost-aware-delegation
description:
  Plan cost-effective delegation before substantial execution. Prefer cheaper
  suitable subagents for bounded work and multiple parallel workers for
  independent tasks, while retaining parent ownership of decisions and checks.
---

# Cost-aware delegation

Use this skill before substantial implementation or investigation, and whenever
a task can be split into independently useful pieces. Delegation stays within
the user's request, active role permissions and repository rules. A role that
forbids launching subagents must report useful task splits to its parent instead.

## Decide what to delegate

- Prefer delegation for bounded searches, repository inventories, repetitive
  edits, focused tests and evidence collection with clear acceptance criteria.
- Keep architecture, public-interface decisions, ambiguous requirements,
  integration and final acceptance with the parent. Respect stricter role rules:
  a manager that cannot edit must delegate integration and verification too.
- Do tiny, obvious work directly when permitted and delegation would cost more
  time or context than it saves. Do not invent busywork to justify more agents.

## Choose the cheapest suitable worker

- Inspect the available agents, their role limits and the available models.
  Prefer a configured low-cost worker such as `cheap-worker` when present and
  appropriate; do not assume it exists in every environment.
- Otherwise use a permitted specialist with a cheaper suitable model when model
  selection is supported. Use known pricing or configured low-cost labels,
  not guesses based on model names. If costs cannot be established, say so and
  select by capability rather than claiming savings.
- Use stronger workers for uncertain reasoning, sensitive changes or independent
  review. Never substitute a cheap implementer's self-approval for an independent
  review that the workflow requires.
- Bound scope and output before upgrading the model. If the worker is blocked or
  repeatedly misses acceptance criteria, reassess the brief, then escalate when
  needed rather than repeating the same cheap attempt indefinitely.

## Parallelize independent tasks

- When at least two useful tasks have no dependency or overlapping write scope,
  prefer multiple subagents running concurrently over serial delegation.
- Give each worker a distinct file/module ownership boundary. Parallel read-only
  investigations may share files; edits must not race on shared files.
- If tasks depend on each other or must edit the same files, sequence them or
  have read-only workers return findings to one implementer.
- Keep fan-out proportional to useful work and resource limits. Continue with
  non-overlapping parent work while workers run; do not duplicate their tasks.
- Use this checkout only. Never create extra worktrees or clones for parallel
  agents. Run heavy builds sequentially, not in competing workers.

## Brief, integrate and verify

Each brief must include the objective, relevant paths and context, allowed
actions, ownership boundary, dependencies, acceptance checks and expected output.
Ask for concise findings or changed paths, exact checks and outcomes, and
remaining blockers. Do not send secrets or unrelated session history.

Treat worker reports as leads, not proof. Inspect the resulting changes or
delegate verification to an authorized independent reviewer, resolve conflicts,
and run the relevant combined checks through the permitted role. The parent
remains responsible for integration and an accurate final report, including
unverified claims and remaining risks.
