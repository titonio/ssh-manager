#!/usr/bin/env bash
# Render the caret reel (demo/caret.tape).
#
# Same sandbox shape as render-usage.sh: the reel drives the real `sshm`
# binary, that binary reads $HOME/.ssh/connections.json, so before anything is
# recorded the crate is built, a throwaway sandbox is reset from
# demo/fixtures/connections.json, `sshm` is put on PATH inside it, and HOME is
# pointed at it. The user's own store is never opened.
#
#   scripts/render-caret.sh                    # -> /tmp/sshm-caret.gif
#   scripts/render-caret.sh demo/sshm-caret.gif
#
# The reel edits `bastion` into `bast9ion`. The wrapper checks the sandbox
# store afterwards, so a GIF that showed a save that never happened fails here.
#
# Requires: cargo (rustup shims are fine) and vhs
#           https://github.com/charmbracelet/vhs

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="${1:-/tmp/sshm-caret.gif}"
SANDBOX="${SSHM_CARET_SANDBOX:-/tmp/sshm-caret-home}"
FIXTURE="$REPO/demo/fixtures/connections.json"
BIN="$REPO/sshm/target/debug/sshm"

export PATH="${CARGO_HOME:-$HOME/.cargo}/bin:$PATH"
export RUSTUP_HOME="${RUSTUP_HOME:-$HOME/.rustup}"

# Chromium (which vhs drives) refuses to start as root unless its sandbox is
# off. Only do that here, where the container is already the sandbox.
if [ "$(id -u)" -eq 0 ]; then
  export VHS_NO_SANDBOX=true
fi

echo "==> building sshm"
( cd "$REPO/sshm" && cargo build )

echo "==> resetting sandbox at $SANDBOX"
rm -rf "$SANDBOX"
mkdir -p "$SANDBOX/.ssh" "$SANDBOX/bin" "$SANDBOX/.config"
cp "$FIXTURE" "$SANDBOX/.ssh/connections.json"

ln -sf "$BIN" "$SANDBOX/bin/sshm"

# The inner shell inherits these, so the reel types a plain `sshm` and the
# edit lands in the sandbox rather than in ~/.ssh.
export PATH="$SANDBOX/bin:$PATH"
export HOME="$SANDBOX"

if [ "$(command -v sshm)" != "$SANDBOX/bin/sshm" ]; then
  echo "!! sandbox sshm is not first on PATH" >&2
  exit 1
fi

echo "==> recording $OUT"
vhs -q -o "$OUT" "$REPO/demo/caret.tape"

# The edit has to have reached the disk: the caret work is only proven if the
# characters it moved past are the characters the store now holds.
alias_now=$(python3 - "$SANDBOX/.ssh/connections.json" <<'PY'
import json, sys
rows = json.load(open(sys.argv[1]))["connections"]
print(next((r["alias"] for r in rows if r["alias"] == "bast9ion"), ""))
PY
)
if [ "$alias_now" != "bast9ion" ]; then
  echo "!! the reel ran but the store holds no 'bast9ion' row" >&2
  exit 1
fi

size=$(du -h "$OUT" | cut -f1)
echo "==> ok: $OUT ($size), the sandbox store now holds $alias_now"
