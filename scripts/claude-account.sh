#!/bin/bash

PERSONAL_DIR="$HOME/.claude-personal"
WORK_DIR="$HOME/.claude-work"

setup() {
    mkdir -p "$PERSONAL_DIR" "$WORK_DIR"

    local zshrc="$HOME/.zshrc"
    local marker="# Claude Code multi-account"

    if ! grep -q "$marker" "$zshrc" 2>/dev/null; then
        cat >> "$zshrc" << 'EOF'

# Claude Code multi-account
claude-work() {
    CLAUDE_CONFIG_DIR=~/.claude-work claude "$@"
}
EOF
        source "$zshrc"
    fi
}

share_history() {
    [ -d ~/.claude/projects ] && [ ! -L ~/.claude-work/projects ] && {
        rm -rf ~/.claude-work/projects
        ln -sf ~/.claude/projects ~/.claude-work/projects
    }
    echo "History linked!"
}

case "$1" in
    setup) setup ;;
    share-history) share_history ;;
    work) CLAUDE_CONFIG_DIR="$WORK_DIR" claude "${@:2}" ;;
    *) claude "$@" ;;
esac
