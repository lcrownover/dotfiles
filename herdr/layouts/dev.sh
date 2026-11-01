#!/bin/sh
# Dev layout for the active workspace:
#   tab 1 "terminal": the current tab, renamed
#   tab 2 "code":     claude | nvim .   (50/50 side by side)
#   tab 3 "git":      lazygit
set -e
ws="$HERDR_ACTIVE_WORKSPACE_ID"
cwd="${HERDR_ACTIVE_PANE_CWD:-$PWD}"

herdr tab rename "$HERDR_ACTIVE_TAB_ID" terminal >/dev/null

# `pane run` types into the pane's interactive shell, so the `claude` alias is used
code=$(herdr tab create --workspace "$ws" --cwd "$cwd" --label code --focus)
left=$(echo "$code" | jq -r .result.root_pane.pane_id)
right=$(herdr pane split "$left" --direction right --ratio 0.5 --cwd "$cwd" --no-focus | jq -r .result.pane.pane_id)
herdr pane run "$left" claude
herdr pane run "$right" "nvim ."

git=$(herdr tab create --workspace "$ws" --cwd "$cwd" --label git --no-focus)
herdr pane run "$(echo "$git" | jq -r .result.root_pane.pane_id)" lazygit
