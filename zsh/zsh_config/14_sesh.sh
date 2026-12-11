# https://github.com/joshmedeski/sesh
function sesh-sessions() {
  {
    exec </dev/tty
    exec <&1
    local session
    session=$(sesh list -t -c | fzf --height 40% --reverse --border-label ' sesh ' --border --prompt '⚡  ')
    [[ -z "$session" ]] && return
    sesh connect $session
  }
}

# Register the widget and bind Ctrl+F only when sesh is installed
if command -v sesh >/dev/null 2>&1; then
  zle -N sesh-sessions
  bindkey -M emacs '^F' sesh-sessions
  bindkey -M vicmd '^F' sesh-sessions
  bindkey -M viins '^F' sesh-sessions
fi
