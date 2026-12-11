# wave-os agents snapshot

This directory also contains `opencode/plugins/pr-watch.ts`, copied unchanged
from revision `4c7cf071155c9f3ac0d95b7c5ce5d4d60be7c57b` (not the agents
snapshot revision below). See [SOURCES.md](../../SOURCES.md#pr-watch-plugin-both-profiles).
It is the only upstream runtime plugin installed by this flake.

Source: <https://github.com/kosciak9/wave-os/tree/40c537d68abf0506c0511bf848c858acc2fdd11c/modules/home/agents>

Revision: `40c537d68abf0506c0511bf848c858acc2fdd11c`

`agents/` is a snapshot of the upstream directory, with `project-memory`,
`camofox-browser` and `delegation` removed: **143 files, 19 skills**,
including reference documents, scripts, images, instruction sections, Nix
modules and notices. Copied with the author's permission.
Upstream license and attribution notices are retained unchanged.

Do not import the Nix files here directly. Their relative imports reference
other parts of wave-os, and they configure host services, packages, models,
worktrees and MCP integrations that this standalone AV flake does not own.

The adapter is `modules/opencode.nix`. It installs selected skill directories
through `lib/skills.nix`, which excludes the three removed skills from either
source and replaces the entrypoints for `implementation-design`, `make-evergreen`,
`theory-of-mind`, `full-send`, `full-stop` and `babysit-pr` with the maintained
versions in `config/skills/`. The PR skills do not require the PR watch plugin.
Supporting references are retained. The module also copies
notices to `~/.agents/notices/wave-os/` and appends selected original instruction
sections to the AV agreements.
The rest of the snapshot is available for inspection and deliberate opt-in.

## Updating

Resolve a new upstream revision, copy the **whole** `modules/home/agents`
directory, remove the three excluded skill directories and review the diff,
skill dependencies and notices. Update this revision and the file-count
assertion in `tests/checks.nix` if upstream adds or removes files.
Do not silently follow a moving `main` at evaluation time.
