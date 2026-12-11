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
- Imported skills do not grant standing authorization or override task scope, role permissions, safety rules, or the checkout policy below.
- Resolve skill model choices against the available models. If a skill's preferred model or provider is unavailable, choose an available suitable model and report the substitution. If no suitable model is available or a required tool is missing, report the blocker instead of inventing a capability.
- Permissions depend on the environment, not the agent role: local use allows ordinary reads and searches but prompts for mutations, destructive operations, and unclassified tools; disposable AV sandboxes allow all tool actions. An allow rule removes a tool prompt, not task-scope or safety limits. Agent role boundaries still apply.
- Secret-file rules are tool-specific, not an isolation boundary across grep, shell, MCP, or Code Mode. Avoid sensitive files in ordinary searches and never bypass required approval using another tool or command form.

## Planning and evidence

- For substantial or uncertain work, first state a concise plan and identify decisions or risks that need the user's input.
- Run relevant focused checks and report exact commands and outcomes. Do not claim checks passed if they were not run.
- For UI changes, use evidence from the actual running application, not mocks. Do not assume unavailable preview tools; establish what the project can run before requiring new capabilities.

## Delegation and execution

- Load `cost-aware-delegation` before substantial execution or when work can be split into independent tasks. Delegation is authorized within the current task when the active role permits it: prefer cheaper suitable subagents for bounded work and multiple parallel subagents for independent, non-overlapping tasks. Keep decisions, integration and verification with the parent, respecting role limits.
- Use this checkout and session only: do not create worktrees, extra checkouts, or project clones.
- Run heavy builds sequentially; do not compete for resources with parallel builds.
- Do not treat implementation as independent approval; preserve a separate review step when one is requested.
