# wave-os agents snapshot

Source: <https://github.com/kosciak9/wave-os/tree/40c537d68abf0506c0511bf848c858acc2fdd11c/modules/home/agents>

Revision: `40c537d68abf0506c0511bf848c858acc2fdd11c`

`agents/` is an unchanged copy of the complete upstream directory: **148 files,
22 skills**, including reference documents, scripts, images, instruction
sections, Nix modules and notices. Copied with the author's permission.
Upstream license and attribution notices are retained unchanged.

Do not import the Nix files here directly. Their relative imports reference
other parts of wave-os, and they configure host services, packages, models,
worktrees and MCP integrations that this standalone AV flake does not own.

The adapter is `modules/opencode.nix`. It installs selected skill directories
through `lib/skills.nix`, which normalizes `project-memory`'s YAML description
in the generated package without modifying this snapshot. It also copies
notices to `~/.agents/notices/wave-os/` and appends selected original instruction
sections to the AV agreements.
The rest of the snapshot is available for inspection and deliberate opt-in.

## Updating

Resolve a new upstream revision, copy the **whole** `modules/home/agents`
directory and review the diff, skill dependencies and notices. Update this
revision and the 148-file integrity assertion in `tests/checks.nix` if upstream
adds or removes files. Do not silently follow a moving `main` at evaluation time.
