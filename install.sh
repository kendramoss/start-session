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
echo "start-session installed. Open a new terminal, run claude, type /session."
