# claude: lets /session switch sessions in place (see ~/.local/bin/claude-sessions).
# /session <n> writes the next session to $CLAUDE_SWITCH_FILE and closes Claude; this reopens it.
claude() {
  local next="${XDG_RUNTIME_DIR:-/tmp}/claude-switch-$$" rc dir sid query
  rm -f "$next"
  # Claude Code never remembers trust for the home folder: start in ~/chat instead.
  local chat="${CLAUDE_HOME_CHAT-$HOME/chat}"
  if [ "$PWD" = "$HOME" ] && [ -n "$chat" ] && [ -d "$chat" ]; then cd "$chat"; fi
  CLAUDE_SWITCH_FILE="$next" command claude "$@"; rc=$?
  while [ -s "$next" ]; do
    IFS=$'\t' read -r dir sid query < "$next"; rm -f "$next"
    stty sane 2>/dev/null; printf '\e[?25h'; clear
    if [ "$dir" = pick ]; then  # /session with no number: arrow-key menu, Esc goes back
      command claude-sessions --pick "$next" "$sid" $query
      continue
    fi
    [ -d "$dir" ] && cd "$dir"
    CLAUDE_SWITCH_FILE="$next" command claude --resume "$sid"; rc=$?
  done
  return $rc
}
