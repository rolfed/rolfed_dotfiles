#!/usr/bin/env bash
# Recreate the ecocoach tmux environment in a fixed order.
#
#   tmux-ecocoach.sh          structure + dirs; heavy commands pre-typed, not run
#   RUN_HEAVY=1 tmux-ecocoach.sh   also execute dev servers / claude
#
# Session names carry a numeric prefix so `choose-tree -O name` (prefix + w)
# always lists them as: api, ui, e2e, sdk, caffeinate.
set -euo pipefail

R="$HOME/repos"
RUN_HEAVY="${RUN_HEAVY:-0}"

have() { tmux has-session -t "=$1" 2>/dev/null; }

# type a command into a pane; run it only when RUN_HEAVY=1
feed() {
  local target=$1 cmd=$2
  if [ "$RUN_HEAVY" = "1" ]; then
    tmux send-keys -t "$target" "$cmd" Enter
  else
    tmux send-keys -t "$target" "$cmd"
  fi
}

# ---------------------------------------------------------------- 1-api
if ! have 1-api; then
  tmux new-session  -d -s 1-api -n ecocoach-api -c "$R/ecocoach-api-ojj-491"
  tmux split-window -t 1-api:1 -v -c "$R/ecocoach-api-ojj-491"
  tmux split-window -t 1-api:1 -v -c "$R/ecocoach-api-ojj-491"
  tmux select-layout -t 1-api:1 '4e97,178x59,0,0[178x20,0,0,9,178x6,0,21,20,178x31,0,28,10]'
  feed 1-api:1.1 'bun run api'
  feed 1-api:1.3 'claude'
  tmux new-window  -t 1-api -n authsecret -c "$R/ecocoach-api-ojj-491"
  tmux select-window -t 1-api:1
fi

# ---------------------------------------------------------------- 2-ui
if ! have 2-ui; then
  tmux new-session  -d -s 2-ui -n ecocoach-ui -c "$R/ecocoach-ui"
  tmux split-window -t 2-ui:1 -v -c "$R/ecocoach-ui"
  tmux select-layout -t 2-ui:1 'd549,178x59,0,0[178x11,0,0,0,178x47,0,12,11]'
  feed 2-ui:1.1 'npm run dev'
  feed 2-ui:1.2 'claude'
  tmux new-window  -t 2-ui -c "$R/ecocoach-ui"
  tmux select-window -t 2-ui:1
fi

# ---------------------------------------------------------------- 3-ecocoach-e2e
if ! have 3-ecocoach-e2e; then
  tmux new-session  -d -s 3-ecocoach-e2e -n ecocoach-e2e -c "$R/ecocoach-e2e"
  tmux split-window -t 3-ecocoach-e2e:1 -v -c "$R/ecocoach-ui-e2e-tests"
  tmux split-window -t 3-ecocoach-e2e:1 -v -c "$R/ecocoach-e2e"
  tmux select-layout -t 3-ecocoach-e2e:1 'ae81,178x59,0,0[178x12,0,0,70,178x15,0,13,74,178x30,0,29,71]'
  feed 3-ecocoach-e2e:1.1 'npx playwright test --ui'
  feed 3-ecocoach-e2e:1.3 'claude'
fi

# ---------------------------------------------------------------- 4-ecocoach-sdk
if ! have 4-ecocoach-sdk; then
  tmux new-session  -d -s 4-ecocoach-sdk -n ecocoach-sdk -c "$R/ecocoach-sdk"
  tmux split-window -t 4-ecocoach-sdk:1 -v -c "$R/ecocoach-sdk"
  tmux select-layout -t 4-ecocoach-sdk:1 '1d95,178x59,0,0[178x29,0,0,77,178x29,0,30,78]'
  feed 4-ecocoach-sdk:1.2 'claude'
fi

# ---------------------------------------------------------------- 5-caffeinate
if ! have 5-caffeinate; then
  tmux new-session  -d -s 5-caffeinate -n coffee -c "$HOME"
  tmux split-window -t 5-caffeinate:1 -v -c "$HOME"
  tmux split-window -t 5-caffeinate:1 -v -c "$R"
  tmux select-layout -t 5-caffeinate:1 '71c6,178x59,0,0[178x14,0,0,13,178x14,0,15,79,178x29,0,30,14]'
  tmux send-keys -t 5-caffeinate:1.1 'caffeinate -d' Enter   # always runs; harmless
  feed 5-caffeinate:1.3 'claude'
fi

# ---------------------------------------------------------------- attach
if [ -n "${TMUX:-}" ]; then
  tmux switch-client -t 1-api
else
  tmux attach-session -t 1-api
fi
