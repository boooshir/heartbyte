# 05 — Applications screen

Goal: group processes into apps, list them, act on them. Spec Sections 4, 5.

## Tasks

- [x] Group processes by cgroup `app-*.scope` under `/proc/[pid]/cgroup`.
- [x] Match each group to a `.desktop` file for the display name. Scan the standard desktop directories. No match means fall back to the executable name.
- [x] Aggregate per app: cpu %, RSS, main pid, pid list, uptime from the main process `start_time`.
- [x] List under the title "Running applications" with the open count at the top right (`7 open` in the mockup). Rows (height 58): 32x32 monogram, name, procs count 50, cpu % 60, memory bar + value 220, uptime 60. Selected row gets the 3 px `cpu` bar on the left.
- [x] Detail panel (about 320): name, exe, cpu, memory, main pid, windows, "Show in processes", "Quit application...". Buttons pin to the panel bottom, Quit danger-outlined.
- [x] Keys: arrows select, `enter` shows the selected app in Processes, `del` opens the quit confirmation. Key handling lands in Plan 06; the actions reuse this plan's two functions.
- [x] "Show in processes": switch to the Processes screen, set the filter to the app's main pid, select it.
- [x] Quit: inline confirmation, then SIGTERM to every pid in the app. Apply the Plan 03 guards per pid: re-read `start_time`, refuse pid 1 and self, show `EPERM` as a message.
- [x] Windows: show titles only when the compositor provides them. Empty list hides the Windows section. Never fail the screen over missing window data.

## Acceptance

- A launched desktop app appears as one row with summed CPU and memory.
- Quit terminates only that app's processes after confirmation.
- No window titles on Wayland: screen still renders, Windows section hidden.

## Notes

- Grouping: cgroup path segment `app-*.scope` → app id; exe = first cmd token; name matched against `.desktop` files from `/usr/share/applications`, `/usr/local/share/applications`, `~/.local/share/applications`, `$XDG_DATA_DIRS/applications` by Exec basename then StartupWMClass substring; fallback is exe basename.
- main_pid = lowest pid in the group; uptime = now − boot(btime) − start_time/100.
- `ShowAppInProcs { ix }` sets `sel_pid`, sets query to the pid string, switches screen to Processes.
- Quit captures all app pids + start_times at `AskSignal`; `ConfirmSignal` sends guarded SIGTERM to each. Cancel clears them.
- Windows stays empty (Wayland); the section hides itself.
- Live verified on this host: Hyprland `app-graphical.slice/app-*.scope` scopes grouped; `.desktop` name matched (`Luciole File Chooser`); every app has ≥1 pid and non-empty name. Fixture tests cover cgroup id, desktop parse, collect_apps.

## Verify

- `blood check`
- `blood test` (cgroup grouping fixture, `.desktop` name match)
- `blood lint`
- `blood build`

## Out of scope

- Window titles on Wayland. App icons beyond text monograms.
