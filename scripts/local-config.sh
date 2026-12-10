# Source this from direnv or the local dev shell. Only generated entries are
# linked; service.json and other runtime files stay in the writable directory.
export OPENCODE_CONFIG_DIR="$PWD/.direnv/opencode-config"
(
  set -eu
  umask 077
  mkdir -p "$OPENCODE_CONFIG_DIR"
  for entry in "${OPENCODE_CONFIG_SOURCE:?Missing generated config bundle}"/*; do
    ln -sfnT -- "$entry" "$OPENCODE_CONFIG_DIR/${entry##*/}"
  done
)
