# heartbyte: build plans

Source of truth: `heartbyte_IMPLEMENTATION.md`. This folder breaks it into small tasks.
One file per milestone. Work in order. Tick tasks off as you finish them.

| # | Plan | Covers |
|---|------|--------|
| 0 | [00-spike.md](00-spike.md) | Dependencies, API checks, open questions |
| 1 | [01-shell-theme.md](01-shell-theme.md) | Window, shell, theme loader, fake layouts |
| 2 | [02-cpu-memory.md](02-cpu-memory.md) | CPU and memory collectors, graphs |
| 3 | [03-processes.md](03-processes.md) | Process table, sort/filter/tree, signals |
| 4 | [04-disks-temp-gpu.md](04-disks-temp-gpu.md) | Disks, temperatures, GPU |
| 5 | [05-applications.md](05-applications.md) | Applications screen |
| 6 | [06-polish.md](06-polish.md) | Keys, pause, refresh rate, performance |

Rules for every plan:

- Run `blood check` and `blood test` after edits.
- Run `blood lint` and `blood build` before you close a milestone.
- Log spec/toolchain differences in `NOTES.md` (created in Plan 00).
- Ask before you run any installer.
