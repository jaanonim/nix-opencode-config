# UI previews

- Inspect the current environment's preview instructions and available tools
  before starting a server. Use the project's existing preview mechanism.
- Share a URL the user can actually reach. On a remote host, use the configured
  forwarding or preview URL; do not assume the user's browser can reach the
  server's loopback address. Do not invent a domain or assume a hosting CLI is
  installed.
- Prefer available OpenCode `browser` tools, then a connected `playwright` MCP
  server for operations the first tools cannot perform. Check the actual tool
  descriptions rather than assuming capture, viewport or recording support.
- Use the `agent-browser` skill as a fallback only when the preferred tools are
  unavailable or cannot do the required operation. Verify runtime dependencies.
- Keep captures outside the repository in a per-task directory under
  `/tmp/opencode`. Inspect the actual running application and report any
  unavailable preview or capture capability rather than claiming verification.
