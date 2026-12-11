#!/usr/bin/env bash
# Integration smoke test. Never activate this profile in the caller's real HOME.
set -euo pipefail

for tool in nix mktemp mkdir cp rm cmp grep id timeout script; do
  command -v "$tool" >/dev/null || { echo "Missing tool: $tool" >&2; exit 1; }
done
if [[ $(id -u) == 0 ]]; then
  echo "Run the smoke test as a non-root user." >&2
  exit 1
fi

project=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
mkdir -p /tmp/opencode
test_root=$(mktemp -d /tmp/opencode/av-dotfiles-test.XXXXXX)
echo "Test HOME and logs: $test_root"

(
  export HOME="$test_root/home" USER="$(id -un)" LOGNAME="$(id -un)"
  export XDG_CONFIG_HOME="$HOME/.config" XDG_CACHE_HOME="$HOME/.cache"
  export XDG_DATA_HOME="$HOME/.local/share" XDG_STATE_HOME="$HOME/.local/state"
  export TERM=xterm-256color
  unset ZDOTDIR __HM_SESS_VARS_SOURCED __HM_ZSH_SESS_VARS_SOURCED
  mkdir -p "$XDG_CONFIG_HOME/opencode" "$XDG_STATE_HOME/nix/profiles"
  # Stand-in for AV's infrastructure file. It must not be changed or replaced.
  printf '%s\n' '{"providers":{"infra":{}},"mcp":{"servers":{}},"plugins":["infra"],"experimental":{"workspace_placement":"incus"}}' \
    > "$test_root/infra.json"
  cp "$test_root/infra.json" "$XDG_CONFIG_HOME/opencode/opencode.json"

  generation=$(nix --extra-experimental-features 'nix-command flakes' build \
    --impure --no-link --print-out-paths \
    "path:$project#homeConfigurations.mateusz.activationPackage")

  # Unmanaged shell config must cause a safe failure, not be overwritten.
  printf '%s\n' '# existing unmanaged shell config' > "$HOME/.zshrc"
  if "$generation/activate" > "$test_root/collision.log" 2>&1; then
    echo "Expected activation to refuse the unmanaged .zshrc" >&2
    exit 1
  fi
  grep -q '^# existing unmanaged shell config$' "$HOME/.zshrc"
  # Remove only the test file just created above.
  rm "$HOME/.zshrc"

  "$generation/activate" > "$test_root/activation-1.log" 2>&1
  "$generation/activate" > "$test_root/activation-2.log" 2>&1
  cmp "$test_root/infra.json" "$XDG_CONFIG_HOME/opencode/opencode.json"
  test ! -L "$XDG_CONFIG_HOME/opencode/opencode.json"
  test -L "$XDG_CONFIG_HOME/opencode/opencode.jsonc"
  test -f "$XDG_CONFIG_HOME/opencode/AGENTS.md"
  cmp "$project/vendor/wave-os/opencode/plugins/pr-watch.ts" \
    "$XDG_CONFIG_HOME/opencode/plugins/pr-watch.ts"
  "$generation/home-path/bin/gh" --version
  test -f "$HOME/.agents/skills/prototyping/SKILL.md"
  for skill in agent-browser agentic-coding-retro full-send full-stop improve make-evergreen sol-loop theory-of-mind; do
    test -f "$HOME/.agents/skills/$skill/SKILL.md"
  done
  for skill in full-send full-stop babysit-pr cost-aware-delegation; do
    cmp "$project/config/skills/$skill/SKILL.md" "$HOME/.agents/skills/$skill/SKILL.md"
  done
  cmp "$project/config/p10k.zsh" "$HOME/.p10k.zsh"

  zsh="$generation/home-path/bin/zsh"
  "$zsh" -n "$HOME/.zshrc"
  output=$("$zsh" -c 'printf "%s" noninteractive-ok' 2>"$test_root/noninteractive.err")
  test "$output" = noninteractive-ok
  test ! -s "$test_root/noninteractive.err"
  cat > "$test_root/interactive.zsh" <<'ZSH'
(( $+functions[p10k] )) || exit 1
[[ $POWERLEVEL9K_MODE == nerdfont-complete ]] || exit 1
[[ $POWERLEVEL9K_LEFT_PROMPT_ELEMENTS == *vcs* ]] || exit 1
(( $+functions[__zoxide_z] )) || exit 1
print -r -- interactive-ok
ZSH
  # Interactive plugins need a terminal for ZLE. Keep stderr separate so that
  # startup errors still fail the test, and propagate the shell's exit status.
  timeout 60 script --quiet --return --command \
    "exec '$zsh' -i '$test_root/interactive.zsh' 2>'$test_root/interactive.err'" \
    /dev/null > "$test_root/interactive.out"
  # Oh My Zsh may emit terminal-title escapes before the marker.
  grep -Eq $'interactive-ok\r?$' "$test_root/interactive.out"
  test ! -s "$test_root/interactive.err"
)

echo "PASS: collision protection, repeated activation, infra file preserved, Zsh and Powerlevel10k."
echo "Test artifacts retained at $test_root (only this directory was used as HOME)."
