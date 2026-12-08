#!/usr/bin/env bash
# Regenerate the README screenshots (docs/*.png) from tmd's real output.
# Needs tmux, agg and ffmpeg on PATH. Each capture is wrapped in a one-frame
# asciinema recording, rendered by agg, and the frame is saved as a PNG.
set -euo pipefail
cd "$(dirname "$0")"
DOCS=$PWD
TMD="$DOCS/../tmd"
WORK=$(mktemp -d)
S=tmd-shots
trap 'tmux kill-session -t "$S" 2>/dev/null || true; rm -rf "$WORK"' EXIT
unset TMD_OPTS

# png NAME COLS ROWS < ansi-text
png() {
    cat > "$WORK/$1.txt"  # save the capture; python's stdin is its own script below
    python3 - "$WORK/$1.cast" "$2" "$3" "$WORK/$1.txt" <<'EOF'
import json, sys
path, cols, rows = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
text = open(sys.argv[4], encoding='utf-8').read().rstrip('\n').replace('\n', '\r\n')
with open(path, 'w', encoding='utf-8') as f:
    f.write(json.dumps({'version': 2, 'width': cols, 'height': rows}) + '\n')
    f.write(json.dumps([0.0, 'o', '\x1b[?25l' + text]) + '\n')  # cursor hidden
    f.write(json.dumps([0.5, 'o', '']) + '\n')
EOF
    agg -q --theme monokai --font-size 16 --line-height 1.17 --font-family "Liberation Mono" \
        --last-frame-duration 1 "$WORK/$1.cast" "$WORK/$1.gif"
    ffmpeg -v error -y -i "$WORK/$1.gif" -update 1 "$DOCS/$1.png"
    echo "wrote docs/$1.png"
}

# 1. The cleaned-up deployment checklist (printed output).
COLUMNS=62 "$TMD" -c --color=always deploy.md | png cleaned 62 15

# 2. The wide table in the pager, scrolled right with the first column frozen.
tmux kill-session -t "$S" 2>/dev/null || true
tmux new-session -d -s "$S" -x 80 -y 13
tmux set -t "$S" status off
tmux resize-window -t "$S" -x 80 -y 13
tmux send-keys -t "$S" "TERM=xterm-256color $TMD -p backups.md" Enter
sleep 1
tmux send-keys -t "$S" l l l l l l
sleep 0.5
tmux capture-pane -t "$S" -e -p | png scrolled 80 13
tmux send-keys -t "$S" q

# 3. The same table fitted to 80 columns (w in the pager, -t on the command line).
COLUMNS=80 "$TMD" -c -t --color=always backups.md | png fitted 80 28
