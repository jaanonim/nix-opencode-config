---
name: make-evergreen
description: >-
  Simplify an agreed area after iterative changes: remove obsolete names,
  redundant indirection and unnecessary compatibility structure while preserving
  behavior and supported contracts. Use only for requested cleanup or refactoring.
disable-model-invocation: true
---

# Make evergreen

Make the current design understandable on its own, without reconstructing the
editing history. The goal is less complexity, not a fresh architecture or the
smallest possible line count.

## Bound the work

- With recent edits, default to the changed code and only the directly related
  callers, tests and docs needed for a coherent refactor.
- Without an obvious target, ask which area to clean up. Do not assume the whole
  repository.
- Establish existing behavior, supported contracts and relevant checks first.
  Keep unrelated changes and user work untouched.

## Look for concrete simplifications

- Names such as `new`, `v2`, `fixed` or `legacy` that only record an editing
  sequence. Keep version names when real versions coexist or a public contract
  requires them.
- Wrappers, duplicate paths, special cases or configuration switches made
  unnecessary by the current design.
- Misplaced responsibilities or fragmented modules that make one behavior hard
  to follow. Move or combine code only when that makes ownership clearer.
- Comments and docs that explain a past conversation instead of the current
  contract. Preserve useful rationale, migrations and historical records.

Trace callers and consumers before removing anything. A compatibility shim,
exported name, data format or migration is not obsolete merely because local
search finds no use. If its retirement cannot be established, leave it and
report the uncertainty.

## Preserve behavior

Keep observable behavior, error contracts, authorization, persisted data and
supported integrations unchanged. Do not mix bug fixes or performance changes
into the refactor; report them separately unless explicitly requested.

Prefer a sequence of small, checkable transformations. Do not introduce a new
framework, dependency or abstraction to make the code look tidier. Do not rename
stable public interfaces or change module boundaries without authorization.

## Verify and stop

Run existing focused checks before and after the refactor when feasible. Add a
characterization test only where needed to protect behavior the refactor risks.
Check callers, imports and relevant documentation after moves or renames.

Stop when the agreed area has clearer names, ownership and control flow.
Report the simplifications, checks and preserved compatibility; if proof is
missing, say so rather than claiming equivalence.
