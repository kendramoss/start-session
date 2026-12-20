# claude: lets skills switch sessions in place (see claude-sessions and start-issues).
# A skill writes one line to $CLAUDE_SWITCH_FILE and closes Claude; this reads it and goes on:
#   <dir>\t<session id>          resume that session in that folder
#   new\t<dir>\t<effort>\t<prompt> start a new session there (effort - for the default)
#   pick\t<session id>\t<query>  show the /session menu (Esc goes back to that session)
#   run\t<program>\t<args>       run <program> --wrapped <file> <args>; it writes the next line
claude() {
  local next="${XDG_RUNTIME_DIR:-/tmp}/claude-switch-$$" rc kind a b c
  rm -f "$next"
  # Claude Code never remembers trust for the home folder: start in ~/chat instead.
  local chat="${CLAUDE_HOME_CHAT-$HOME/chat}"
  if [ "$PWD" = "$HOME" ] && [ -n "$chat" ] && [ -d "$chat" ]; then cd "$chat"; fi
  CLAUDE_SWITCH_FILE="$next" command claude "$@"; rc=$?
  while [ -s "$next" ]; do
    IFS=$'\t' read -r kind a b c < "$next"; rm -f "$next"
    stty sane 2>/dev/null; printf '\e[?25h'; clear
    case "$kind" in
      pick) command claude-sessions --pick "$next" "$a" $b ;;
      run)  command "$a" --wrapped "$next" "$b${c:+$'\t'$c}" ;;
      new)  [ -d "$a" ] && cd "$a"
            CLAUDE_SWITCH_FILE="$next" command claude $([ "$b" != - ] && printf -- "--effort %s" "$b") "$c"; rc=$? ;;
      *)    [ -d "$kind" ] && cd "$kind"
            CLAUDE_SWITCH_FILE="$next" command claude --resume "$a"; rc=$? ;;
    esac
  done
  return $rc
}
