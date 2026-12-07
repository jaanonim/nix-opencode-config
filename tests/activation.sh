#!/usr/bin/env bash
# Integration smoke test. Never activate this profile in the caller's real HOME.
set -euo pipefail

for tool in nix mktemp mkdir cp rm cmp grep id timeout; do
  command -v "$tool" >/dev/null || { echo "Missing tool: $tool" >&2; exit 1; }
done
if [[ $(id -u) == 0 ]]; then
  echo "Run the smoke test as a non-root user." >&2
  exit 1
fi

project=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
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
  test -f "$HOME/.agents/skills/prototyping/SKILL.md"
  cmp "$project/config/p10k.zsh" "$HOME/.p10k.zsh"

  zsh="$generation/home-path/bin/zsh"
  "$zsh" -n "$HOME/.zshrc"
  output=$("$zsh" -c 'printf "%s" noninteractive-ok' 2>"$test_root/noninteractive.err")
  test "$output" = noninteractive-ok
  test ! -s "$test_root/noninteractive.err"
  timeout 60 "$zsh" -ic '
    (( $+functions[p10k] )) || exit 1
    [[ $POWERLEVEL9K_MODE == nerdfont-complete ]] || exit 1
    [[ $POWERLEVEL9K_LEFT_PROMPT_ELEMENTS == *vcs* ]] || exit 1
    (( $+functions[__zoxide_z] )) || exit 1
    print -r -- interactive-ok
  ' > "$test_root/interactive.out" 2> "$test_root/interactive.err"
  grep -q '^interactive-ok$' "$test_root/interactive.out"
  test ! -s "$test_root/interactive.err"
)

echo "PASS: collision protection, repeated activation, infra file preserved, Zsh and Powerlevel10k."
echo "Test artifacts retained at $test_root (only this directory was used as HOME)."
