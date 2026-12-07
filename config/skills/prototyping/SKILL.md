---
name: prototyping
description: Build a small runnable spike to answer a feasibility question when the user asks to try or wire something up quickly.
---

# Prototyping

Use a prototype when running a representative slice will answer a real question. It is not a mandatory step before ordinary implementation.

1. State the question, behavior that matters, and what is out of scope.
2. Choose the smallest useful end-to-end slice. Reuse existing code or evidence if that already answers the question.
3. Favor speed and inspectability over polish. Do not build a reusable framework for disposable work.
4. Exercise the critical boundary: a mock cannot establish that the real integration works. If it cannot be tested, say so.
5. Report what actually ran, what was stubbed, and what the evidence does and does not establish. A successful path is not proof of production readiness.
6. Decide whether to discard or adopt the prototype; do not leave temporary work looking like a finished production feature.
