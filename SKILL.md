---
name: session
description: List, search and switch to saved Claude Code sessions on this machine. Use when the user types /session.
argument-hint: "[number | search words | all]"
allowed-tools: Bash(claude-sessions --skill:*)
disable-model-invocation: true
---

!`claude-sessions --skill "$ARGUMENTS"`

Show the output above to the user exactly as is, in a code block. Do not run anything else and add nothing.
