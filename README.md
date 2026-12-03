<img src="./assets/banner.svg" alt="unit-guard: a self healing watchdog for the systemd user manager" width="100%" />

**unit-guard** keeps `systemd --user` honest. Every now and then the user manager gets stuck:
it spins at full CPU, or its job queue freezes with jobs marked `waiting` that wait for
nothing. Timers stop firing, services never start, and nothing tells you.

unit-guard notices, saves a diagnostic snapshot, runs `systemctl --user daemon-reexec`
(running services keep running) and calls your hook so you hear about it.

One bash file. Built after a real incident where every scheduled job on a workstation
silently stopped for hours.

## How it decides

Every 30 seconds it checks two signs:

| Sign | Source |
|---|---|
| Manager CPU above 50% of a core | `/proc/<pid>/stat`, measured over the interval |
| A job is `waiting` but waits for no other job | `systemctl --user list-jobs --after` |

If either sign holds for 4 checks in a row (2 minutes), it heals. A single slow moment never
triggers it.

## Install

```bash
install -m 755 unit-guard ~/.local/bin/
install -m 644 unit-guard.service ~/.config/systemd/user/
systemctl --user enable --now unit-guard
```

## Settings

| Variable | Default | Meaning |
|---|---|---|
| `UNIT_GUARD_STEP` | `30` | Seconds between checks |
| `UNIT_GUARD_NEED` | `4` | Checks in a row before healing |
| `UNIT_GUARD_CPU` | `50` | CPU percent that counts as spinning |
| `UNIT_GUARD_LOG` | `~/.local/state/unit-guard.log` | Diagnostic snapshots |
| `UNIT_GUARD_ON_HEAL` | empty | Command to run after healing, gets `UNIT_GUARD_REASON` |

Set them with `systemctl --user edit unit-guard`, for example to send a phone notification:

```ini
[Service]
Environment=UNIT_GUARD_ON_HEAL=%h/bin/notify-me
```

## Test

```bash
./test.sh
```

Feeds real shaped `list-jobs` output to the stuck queue detector: healthy waits, stuck
jobs, several stuck jobs, and a stuck job at the end of the list.

MIT license.
