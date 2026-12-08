#!/usr/bin/env bash
# Render the use-order reel (demo/usage-order.tape).
#
# Same shape as render-hero.sh, and for the same two reasons: the reel drives
# the real `sshm` binary, that binary reads $HOME/.ssh/connections.json, and
# bare `sshm` *executes* ssh on Enter. So before anything is recorded:
#
#   1. the crate is built (with the real HOME — cargo needs it),
#   2. a throwaway sandbox is reset from demo/fixtures/usage-order.json,
#   3. `sshm` is put on PATH inside that sandbox so the reel types `sshm`,
#      not an env-var placeholder (vhs echoes the literal keystrokes),
#   4. HOME is pointed at the sandbox, so the user's own store is never opened.
#
#   scripts/render-usage.sh                    # -> /tmp/sshm-usage-order.gif
#   scripts/render-usage.sh /tmp/other.gif
#   SSHM_USAGE_SANDBOX=/tmp/other scripts/render-usage.sh
#
# The reel ends with the sandbox holding a `uses` block the fixture never had —
# that write is the whole point of the reel, and the wrapper checks it happened
# rather than trusting the GIF to have shown it.
#
# Requires: cargo (rustup shims are fine) and vhs
#           https://github.com/charmbracelet/vhs

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="${1:-/tmp/sshm-usage-order.gif}"
SANDBOX="${SSHM_USAGE_SANDBOX:-/tmp/sshm-usage-home}"
FIXTURE="$REPO/demo/fixtures/usage-order.json"
BIN="$REPO/sshm/target/debug/sshm"

export PATH="${CARGO_HOME:-$HOME/.cargo}/bin:$PATH"
export RUSTUP_HOME="${RUSTUP_HOME:-$HOME/.rustup}"

echo "==> building sshm"
( cd "$REPO/sshm" && cargo build )

echo "==> resetting sandbox at $SANDBOX"
rm -rf "$SANDBOX"
mkdir -p "$SANDBOX/.ssh" "$SANDBOX/bin" "$SANDBOX/.config"
cp "$FIXTURE" "$SANDBOX/.ssh/connections.json"

ln -sf "$BIN" "$SANDBOX/bin/sshm"

# The inner shell inherits these, so the reel types a plain `sshm` and every
# connect it makes lands in the sandbox rather than in ~/.ssh.
export PATH="$SANDBOX/bin:$PATH"
export HOME="$SANDBOX"

if [ "$(command -v sshm)" != "$SANDBOX/bin/sshm" ]; then
  echo "!! sandbox sshm is not first on PATH" >&2
  exit 1
fi

echo "==> recording $OUT"
vhs -q -o "$OUT" "$REPO/demo/usage-order.tape"

# The count has to have reached the disk. A GIF of a list that moved without
# one would be a list that moved for no reason anyone could repeat.
uses=$(python3 - "$SANDBOX/.ssh/connections.json" <<'PY'
import json, sys
print(json.dumps(json.load(open(sys.argv[1])).get("uses", {})))
PY
)
if [ "$uses" = "{}" ]; then
  echo "!! the reel ran but no connect was counted — the GIF proves nothing" >&2
  exit 1
fi

size=$(du -h "$OUT" | cut -f1)
echo "==> ok: $OUT ($size), the sandbox store ended holding $uses"
