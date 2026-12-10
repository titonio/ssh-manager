# sshm — the caret moves inside a filled field (#caret)
#
# Drives the REAL `sshm` binary, in a real terminal, through the exact repair
# this reel is for: an edit map seeded with a filled alias, `←` moving the
# caret back into it, typing landing at the caret, `→` moving it right, and
# Backspace taking the character *before* the caret rather than the last one.
#
# Render it with the wrapper, which builds the crate, resets a sandbox from
# demo/fixtures/connections.json, puts `sshm` on PATH inside it and points HOME
# at it:
#
#   scripts/render-caret.sh                    # -> /tmp/sshm-caret.gif
#   scripts/render-caret.sh /tmp/other.gif
#
# The wrapper also reads the sandbox store afterwards and refuses to call the
# run a success unless the edited alias reached the disk.
#
# Sizing follows demo/hero.tape: pixel dimensions, not character cells.
#
# Requires vhs: https://github.com/charmbracelet/vhs

Set Width 810
Set Height 460
Set Theme "nord"
Set FontFamily "Noto Sans Mono"
Set FontSize 13
Set Padding 20
Set TypingSpeed 0.04
Set Framerate 25

# Some scrollback, so the frame reads as opening below a normal prompt.
Type "echo 'sshm — arrow keys move inside a filled field'"
Enter
Sleep 0.4

# ── Beat 1 · open the list, then edit the seeded connection ───────────
Type "sshm manage"
Enter
Sleep 1.5
Ctrl+E
Sleep 1.2

# ── Beat 2 · the alias is already filled; ← walks back into it ─────────
Left
Sleep 0.35
Left
Sleep 0.35
Left
Sleep 0.7

# ── Beat 3 · typing lands where the caret is, not at the end ───────────
Type "9"
Sleep 1.0

# ── Beat 4 · → walks right, and another character lands there ──────────
Right
Sleep 0.35
Right
Sleep 0.7
Type "2"
Sleep 1.0

# ── Beat 5 · Backspace removes the character before the caret ──────────
Backspace
Sleep 0.9

# ── Beat 6 · save the edit; the list comes back with the new alias ─────
Enter
Sleep 0.4
Down
Down
Down
Down
Down
Sleep 0.5
Enter
Sleep 1.8
