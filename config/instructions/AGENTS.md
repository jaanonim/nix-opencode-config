# Working agreements

## Communication

- Reply in Polish by default, matching the user's language when they use another language.
- Be concise and direct. Do not append a required signature or author-specific sign-off.
- Explain important trade-offs and report changed paths, checks run, outcomes, and remaining risks.

## Implementation

- Inspect the existing project conventions and reuse its existing mechanisms before adding new ones.
- Keep changes minimal, scoped, and maintainable. Do not silently change architecture, public interfaces, or module boundaries; ask when a decision is needed.
- Prefer the inherited project environment and its tools. Do not install tools globally; consult project environment files only when needed.
- Verify APIs against available documentation or installed source rather than relying on memory.
- Keep secrets out of committed files and logs. Do not copy secrets between machines or repositories.
- Dotfiles are managed from their repository. Do not duplicate or edit managed copies elsewhere.
- MCP servers and configuration are managed in the user's panel at https://mateusz.config.alergeek.me, not in this repository.

## Planning and evidence

- For substantial or uncertain work, first state a concise plan and identify decisions or risks that need the user's input.
- Run relevant focused checks and report exact commands and outcomes. Do not claim checks passed if they were not run.
- For UI changes, use evidence from the actual running application, not mocks. Do not assume unavailable preview tools; establish what the project can run before requiring new capabilities.

## Delegation and execution

- Delegate only when the user requests it. Split work into simple, non-overlapping tasks.
- Use this checkout and session only: do not create worktrees, extra checkouts, or project clones.
- Run heavy builds sequentially; do not compete for resources with parallel builds.
- Do not treat implementation as independent approval; preserve a separate review step when one is requested.
