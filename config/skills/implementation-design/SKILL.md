---
name: implementation-design
description: >-
  Keep implementation changes small and consistent with the project. Use when
  changing code, configuration or infrastructure, not for read-only exploration.
---

# Implementation design

Follow repository conventions and the requested scope. This skill guides how to
implement an agreed change; it does not authorize cleanup or redesign.

## Before editing

- Inspect the relevant code, callers and checks. Identify the behavior to change
  and what must stay unchanged.
- Look for an existing platform capability, dependency or project mechanism
  before adding your own. Verify unfamiliar APIs against installed source or
  version-matched documentation.
- Choose the smallest maintainable solution. Explain a meaningful trade-off or
  missing capability, not a design ceremony for every edit.

## While implementing

- Reuse existing boundaries. Add an abstraction, dependency or service only for a
  concrete need the current approach cannot reasonably meet.
- Keep one authoritative owner for each piece of state. Derive values where
  practical; a cache or persisted derivation needs a consistency model.
- Make inputs, errors and side effects visible. Prefer direct control flow and
  meaningful interfaces over wrapper chains or speculative generality.
- Do not add options, retries, fallbacks or guards without a real requirement or
  reachable failure case. Keep necessary defensive checks at trust boundaries.
- Use the project's vocabulary. Comments explain invariants and trade-offs, not
  the editing session or obvious code.
- Optimize demonstrated bottlenecks, comparing against the simpler approach.

## Before handing off

Run focused checks for the changed behavior and affected callers. Report what
was actually verified and any remaining limits. Keep unrelated defects as
separate follow-ups; use `make-evergreen` only for requested structural cleanup.

## References

Read only the topic the task needs:

- [Structure](references/structure.md): placement and dependency boundaries.
- [Naming](references/naming.md): vocabulary and names.
- [Cognitive load](references/cognitive-load.md): control flow and abstractions.
- [Dependencies](references/dependencies.md): choosing a library.
