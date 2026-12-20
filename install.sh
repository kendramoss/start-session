#!/usr/bin/env bash
# Installs /session: links this folder as the skill, claude-sessions into ~/.local/bin,
# and loads the claude() wrapper from ~/.bashrc. Safe to run again.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
mkdir -p ~/.claude/skills ~/.local/bin
dest=~/.claude/skills/session
if [ -e "$dest" ] && [ ! -L "$dest" ]; then mv "$dest" ~/.claude/session-skill.bak.$(date +%s); fi
ln -sfn "$here" "$dest"
ln -sf "$here/claude-sessions" ~/.local/bin/claude-sessions
# one line in ~/.bashrc that loads the wrapper; replace an older one pointing elsewhere
sed -i '/claude-wrapper\.bash/d' ~/.bashrc
printf '[ -f "%s/claude-wrapper.bash" ] && . "%s/claude-wrapper.bash"\n' "$here" "$here" >> ~/.bashrc

# Konsole: show the title the program sets in each tab, so a tab shows the Claude
# session's name. Skip with START_SESSION_NO_KONSOLE=1.
if [ -z "${START_SESSION_NO_KONSOLE:-}" ] && command -v konsole >/dev/null && command -v kwriteconfig6 >/dev/null; then
  pdir=~/.local/share/konsole
  profile="$(kreadconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile)"
  if [ -z "$profile" ] || [ ! -f "$pdir/$profile" ]; then  # Konsole's built-in profile: make one to edit
    profile=Claude.profile
    mkdir -p "$pdir"
    [ -f "$pdir/$profile" ] || printf '[General]\nName=Claude\nParent=FALLBACK/\n' > "$pdir/$profile"
    kwriteconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile "$profile"
  fi
  if [ "$(kreadconfig6 --file "$pdir/$profile" --group General --key LocalTabTitleFormat)" != "%w" ]; then
    cp "$pdir/$profile" "$pdir/$profile.bak-start-session"
    kwriteconfig6 --file "$pdir/$profile" --group General --key LocalTabTitleFormat "%w"
    kwriteconfig6 --file "$pdir/$profile" --group General --key RemoteTabTitleFormat "%w"
    echo "Konsole: tabs in profile ${profile%.profile} now show the Claude session's name (new tabs)."
  fi
fi

echo "start-session installed. Open a new terminal, run claude, type /session."
