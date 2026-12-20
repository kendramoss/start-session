# start-session

Claude Code skill: `/session` switches between your saved sessions with an arrow-key menu, without leaving the terminal.


- `/session` closes the current session and opens a menu of every saved session.
  Use ↑ ↓ to move, type to search, Enter to open, Esc to go back to where you were.
- `/session <words>` opens the same menu, already searched.
- `/session 3` switches to number 3 straight away.

The menu stays fast with hundreds of sessions: titles are cached, and search
looks at titles, first messages and folders.

Outside Claude, `claude-sessions` shows the same menu.

### How the switch works

A skill can't restart Claude by itself. `install.sh` adds a small `claude`
shell function (`claude-wrapper.bash`). When `/session` picks a session,
it writes the choice to a file and closes Claude; the function sees the file,
clears the screen and opens the chosen session with `claude --resume`.

Claude Code never saves trust for the home folder, so it asks "trust this
folder?" every time you start there. To avoid that, the `claude` function
starts in `~/chat` when you launch it from home, and a session that ran in home
is copied (freshly, each time) into `~/chat` when you open it, with the home
folder's memory notes shared. Trust `~/chat` once and it never asks again.
Set `CLAUDE_HOME_CHAT=""` to turn this off; nothing happens if `~/chat` doesn't exist.

## Konsole tab titles

On KDE's Konsole, `install.sh` also sets your default profile's tab title to
the title the program sets (`%w`), so each tab shows the Claude session's name,
and updates when `/session` switches. The profile is backed up first
(`*.bak-start-session`). Set `START_SESSION_NO_KONSOLE=1` to skip this.

## Install

```bash
git clone https://github.com/kendramoss/start-session ~/code/start-session
~/code/start-session/install.sh
```

Then `mkdir ~/chat` (optional, see above) and open a new terminal. Needs bash,
Python 3 and Linux (`wl-copy` is optional, for the copy-to-clipboard fallback).

Part of [start-skills](https://github.com/kendramoss/start-skills), which installs all of them at once.
