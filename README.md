# Claude Code session tools

Small tools for keeping several Claude Code sessions alive across restarts and usage limits on a Linux desktop.

| File | What it does |
|---|---|
| `claude-sessions` | `list`, `save`, `restore`: remembers which conversations are open and reopens each in its own terminal window after a restart. |
| `restart-when-sessions-idle` | Waits until no session has worked for 10 minutes, shows a 2-minute warning, saves the sessions and restarts the machine. Refuses to restart under a running game or VR session. |
| `claude-resume-after-limit` + `systemd/` | A timer that reminds you of sessions whose terminal was closed while they waited for the usage limit, with the command to reopen each. |
| `statusline.sh` | Status line showing model, effort, 5-hour and weekly usage, session name and id. |

Written for a PS5 running Linux (the restart script uses a kexec restart), but only `restart-when-sessions-idle` depends on that.
