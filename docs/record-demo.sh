#!/usr/bin/env bash
# Re-record docs/demo.gif. Needs tmux, asciinema (3.x) and agg on PATH.
# The session is scripted: tmux types the commands and keypresses on a timer,
# asciinema records the terminal, and agg converts the recording to a GIF.
set -euo pipefail
cd "$(dirname "$0")"
DOCS=$PWD
COLS=90 ROWS=26
S=tmd-demo
WORK=$(mktemp -d)
trap 'tmux kill-session -t "$S" 2>/dev/null || true; rm -rf "$WORK"' EXIT

# A minimal interactive shell for the recording: plain prompt, tmd on PATH.
cat > "$WORK/rc" <<EOF
PS1='\$ '
PATH="$DOCS/..:\$PATH"
unset TMD_OPTS
cd "$DOCS"
clear
EOF

tmux kill-session -t "$S" 2>/dev/null || true
tmux new-session -d -s "$S" -x "$COLS" -y "$ROWS"
tmux set -t "$S" status off
tmux send-keys -t "$S" "TERM=xterm-256color asciinema rec -q --overwrite --window-size ${COLS}x${ROWS} -c 'bash --noprofile --rcfile $WORK/rc -i' $WORK/demo.cast" Enter
sleep 1.5

say() {  # type a command like a person would, then press Enter
    local s=$1 i
    for ((i = 0; i < ${#s}; i++)); do
        tmux send-keys -t "$S" -l "${s:i:1}"
        sleep 0.035
    done
    sleep 0.4
    tmux send-keys -t "$S" Enter
}
key() {  # press a key in tmd, then pause
    tmux send-keys -t "$S" "$1"
    sleep "${2:-0.5}"
}

say "# An LLM-written markdown table, viewed as plain text:"
say "cat backups.md"
sleep 4
say "clear"
say "# The same file in tmd: wide tables scroll sideways (h/l)"
say "tmd backups.md"
sleep 2.5
for _ in 1 2 3 4 5 6 7 8; do key l 0.3; done
sleep 1
key '$' 2
key 0 1.5
key w 4.5  # fit the table to the screen; tmd's status bar labels the mode
key q 0.5
say "exit"
sleep 1

# End the GIF on the fitted table: cut the recording where tmd quits (its exit
# restores the shell screen, which would otherwise be the final frame).
python3 - "$WORK/demo.cast" <<'EOF'
import json, sys
path = sys.argv[1]
lines = open(path, encoding='utf-8').read().splitlines()
out = lines[:1]
for line in lines[1:]:
    ev = json.loads(line)
    if ev[1] == 'o' and '\x1b[?1049l' in ev[2]:
        break
    out.append(line)
open(path, 'w', encoding='utf-8').write('\n'.join(out) + '\n')
EOF

agg -q --theme monokai --font-size 16 --line-height "${LINE_HEIGHT:-1.17}" --font-family "${FONT:-Liberation Mono}" \
    --idle-time-limit 5 --last-frame-duration 4 "$WORK/demo.cast" "$DOCS/demo.gif"
echo "wrote $DOCS/demo.gif"
