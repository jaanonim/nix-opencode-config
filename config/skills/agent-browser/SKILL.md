---
name: agent-browser
description:
  "Fallback headless Chromium through the agent-browser CLI. Prefer available
  OpenCode `browser` tools or a connected `playwright` MCP server; use this only
  when those tools are missing or cannot perform the required operation."
when_to_use:
  "'zapisz stronę jako PDF', 'wgraj plik w formularz', 'nagraj trace', UI checks
  the available browser tools cannot do, any agent-browser command."
---

# agent-browser

This is the fallback browser. First inspect the browser tools available in the
current session and their documented capabilities. Prefer OpenCode `browser`
tools, then a connected `playwright` MCP server when it supports the required
operation. Do not infer tool availability, attachment or capture support from
the host, desktop app or sandbox. Reach for `agent-browser` only when the
preferred tools are unavailable or cannot do what you need, and check that its
CLI is installed before using it.

The CLI ships the guide for its own version; read it once instead of guessing
flags: `agent-browser skills get core` (`--full` for the whole command
reference).

## Daily loop

Session names allow only letters, digits, hyphens and underscores: pick a task
id such as the branch name with `/` replaced by `-`, and pass it to every call.
The unnamed default browser is shared with every agent on the machine.

```bash
agent-browser --session my-task open http://127.0.0.1:PORT/
agent-browser --session my-task snapshot -i    # interactive elements with @eN refs
agent-browser --session my-task click @e2      # act by ref, not by a CSS selector
agent-browser --session my-task snapshot -i    # re-snapshot after a page change
agent-browser --session my-task fill @e11 "text"
agent-browser --session my-task press Enter
```

Re-snapshot after navigation, a submit or an unexpected change; refs rarely
survive those. Use `get text @e1` for a single value and `read` for plain page
text instead of dumping the whole snapshot again.

## Outputs

Keep captures in a per-task directory under `/tmp/opencode`, never in the
repository: screenshots and videos do not create parent directories.

```bash
mkdir -p /tmp/opencode/ui-my-task
```

## Seeing the page

A screenshot prints the file it saved; it is not returned as an image. Read that
PNG with your own file reader, then judge layout, spacing and colors from it:

```bash
agent-browser --session my-task screenshot /tmp/opencode/ui-my-task/viewport.png
agent-browser --session my-task screenshot --full /tmp/opencode/ui-my-task/full.png
agent-browser --session my-task screenshot --annotate /tmp/opencode/ui-my-task/labels.png
agent-browser --session my-task set viewport 390 844
agent-browser --session my-task screenshot /tmp/opencode/ui-my-task/narrow.png
agent-browser --session my-task set media dark
agent-browser --session my-task screenshot /tmp/opencode/ui-my-task/dark.png
agent-browser --session my-task set media light
```

Capture the narrow viewport and dark mode whenever the change is visual.

## Diagnosing

`errors` and `network request <id>` print something useless in text mode, so
pass `--json` to both.

```bash
agent-browser --session my-task console           # [log]/[warning]/[error] lines
agent-browser --session my-task errors --json     # uncaught exceptions with stacks
agent-browser --session my-task network requests  # id, method, type, status, URL
agent-browser --session my-task network request <id> --json | jq '.data | {status, mimeType}'
```

`network request` includes the body only for text responses. Print headers or
bodies only when the task needs them and only the fields needed, for example
adding `responseBody` to the `jq` object: they can hold cookies and tokens.

## Short videos

`record` writes a WebM from frame changes into the output directory and needs
`ffmpeg`; verify it is available before recording:

```bash
agent-browser --session my-task record start /tmp/opencode/ui-my-task/demo.webm
# do the interaction
agent-browser --session my-task record stop    # prints the saved path
```

## When done

`agent-browser --session my-task close` ends your session. An idle session exits
after an hour, but close yours so the page and its cookies do not outlive the
task.
