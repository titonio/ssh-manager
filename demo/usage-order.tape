# sshm — the list leads with the target you connect to most
#
# One loop, on the real binary and in a real terminal: open the picker over a
# store nothing has been connected to (so it lists in alias order), connect to
# the row that sorts *last*, open it again — and that row now leads. Then the
# store file on disk, which is the only reason the next process knows.
#
# Drives the REAL `sshm` binary, not a `cat` of captured frames. The count is
# earned by a real Enter that hands the terminal to a real `ssh`, so the frame
# settle, the ssh failure line and the write to `connections.json` are all the
# app's own mechanics.
#
# Render it with the wrapper, which builds the crate, resets a sandbox from
# demo/fixtures/usage-order.json, puts `sshm` on PATH inside it and points HOME
# at it:
#
#   scripts/render-usage.sh                    # -> /tmp/sshm-usage-order.gif
#   scripts/render-usage.sh /tmp/other.gif
#
# Why every row is 127.0.0.1 on a dead port: bare `sshm` executes `ssh` on
# Enter (Emit::Execute), and nothing listens on ports 1–3, so the connect is
# refused the instant it is attempted. No reel here reaches a machine, and the
# refusal is instant, so the timing does not depend on a network timeout.
#
# Sizing follows demo/hero.tape: pixel dimensions, not character cells, and no
# more terminal than the frame and its scrollback need.
#
# Requires vhs: https://github.com/charmbracelet/vhs

Set Width 800
Set Height 430
Set Theme "nord"
Set FontFamily "Noto Sans Mono"
Set FontSize 14
Set Padding 24
Set TypingSpeed 0.04
Set Framerate 25

Type "echo 'sshm — the list learns what you use'"
Enter
Type "ls ~/.ssh"
Enter
Sleep 0.6

# ── Beat 1 · nothing connected to yet: the list is in alias order ──────
Type "sshm"
Enter
Sleep 1.6

# ── Beat 2 · connect to the row that sorts last ────────────────────────
Down
Down
Sleep 0.5
Enter
Sleep 1.6

# ── Beat 3 · the moment: one connect has outranked the alphabet ────────
Type "sshm"
Enter
Sleep 1.8
Escape
Sleep 0.6

# ── Beat 4 · and it is on the disk, which is all the next process reads ─
Type "cat ~/.ssh/connections.json | tail -8"
Enter
Sleep 1.6
