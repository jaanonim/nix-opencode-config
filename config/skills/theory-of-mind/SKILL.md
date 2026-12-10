---
name: theory-of-mind
description: >-
  Check that a handoff, explanation, comment or document makes sense to its next
  reader without the conversation history. Use for substantial reports,
  documentation and task briefs, not routine progress updates.
---

# Write for the next reader

Identify who reads the output and what they will actually receive:

| Reader | Available context |
| --- | --- |
| User reading a report later | The message and linked evidence, not hidden tool output |
| Agent receiving a task | Its brief, supplied paths and available tools |
| Engineer reading code or docs | The repository, not this conversation |
| Reviewer reading a PR | The diff, PR text and repository conventions |

## Self-check

- Lead with the outcome or requested decision.
- Include the paths, constraints, rationale and verification the reader needs
  to act. Replace “as discussed” with the actual decision.
- Separate observed facts, assumptions and unresolved questions.
- Describe the current contract in code and docs. Put change history in commits,
  PRs or migration records when relevant; do not erase useful design rationale.
- Use names from the project, not session-specific shorthand.
- Remove background that does not change the reader's understanding or next
  action. A self-contained message need not repeat the whole investigation.

For code structure and naming changes, follow `implementation-design`; this
skill checks communication, not whether a refactor should happen.

## Optional independent check

For a consequential or ambiguous handoff, an independent reader can help if
delegation is authorized. It is not required for every report or edit, and no
particular model or tool is required.

Give the reader only what the intended recipient will see. Ask what it means,
what they would do next and which references or decisions are missing. Verify
the feedback yourself; fix real gaps without adding information the recipient
already has. Do not delegate or start a review solely because this skill loaded.
