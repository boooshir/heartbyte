# 03 — Process table and signals

Goal: real process list with sort, filter, tree, selection, and safe signals. Spec Sections 4, 5, 7.

## Tasks

- [x] Parse `/proc/[pid]/stat`. Split after the last `)`. Fixture test: a process name with spaces and `)` in it.
- [x] Parse `/proc/[pid]/status` for user, threads, RSS.
- [x] Parse `/proc/[pid]/cmdline` (NUL-separated). Empty `cmdline` means kernel thread: show `[name]`.
- [x] Skip any process that vanishes mid-read. One bad pid never fails the sample.
- [x] Compute process CPU %: delta (utime + stime) / delta total jiffies * 100. 100% means the whole machine. Keep the previous sample per pid in `model/`.
- [x] Sort: default CPU descending. Clicking the active header reverses it. Text columns start ascending, numbers descending.
- [x] Filter field matches name, user, pid, command. Chips: All / My processes / Running. Show the shown count.
- [x] Tree view: indent by depth with the tree glyph, sort siblings, treat a filtered-out parent as a root.
- [x] Table via `v.list`, keyed by pid, row height 28, columns per spec Section 5. CPU cell fill at 28% alpha proportional to %.
- [x] Empty result text: "No process matches. Clear the filter to see all."
- [x] Detail panel (about 280): name, pid, ppid, full command, cpu, memory, state, threads. State as a word here (`running`); the table keeps the letter. Buttons pin to the panel bottom, Kill danger-outlined.
- [x] Strip control characters and truncate long names and commands before display.
- [x] Signals UI: Terminate (SIGTERM) and Kill (SIGKILL) buttons open an inline confirmation.
- [x] On confirm: re-read `start_time` for the pid. Abort if it changed. Refuse pid 1 and heartbyte's own pid. Send through FFI `kill`.
- [x] Show `EPERM` as a message. Never escalate. Run unprivileged.

## Acceptance

- Table stays correct with a name containing spaces and `)`, and with kernel threads present.
- Signal test passes on a spawned `sleep` only. Pid-reuse guard test: changed `start_time` aborts.
- Confirm-then-cancel sends nothing.

## Notes

- The Process table uses `v.scroll` + keyed rows, not `v.list`; 500-process perf is revisited in Plan 06.
- Signals fire from the `main` closure on `Msg.ConfirmSignal`, since `kill` needs FFI. `start_time` is captured at AskSignal and re-read at send. Only a spawned `sleep` was tested.
- Table headers are buttons (`Msg.Sort`), `sel_pid` tracks selection by pid not index.

## Verify

- `blood check`
- `blood test` (parsers, CPU delta, sort/filter/tree)
- `blood lint`
- `blood build`

## Out of scope

- `F9` signal shortcut (Plan 06). Nice levels. Any signal beyond the test `sleep`.
