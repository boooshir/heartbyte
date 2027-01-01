# 06 — Polish: keys, pause, performance

Goal: full keyboard control and the performance target. Spec Sections 5, 6, 8.6.

## Tasks

- [ ] Keys: `1`/`2`/`3` screens, `+`/`-` refresh rate, `p` pause, `q` quit, `/` focus filter, `t` tree toggle.
- [ ] Keys: arrows move selection. Arrow keys on a focused header change the sort column.
- [ ] Check every per-screen footer hint string against the `design/` mockups, word for word. Processes footer includes the state legend.
- [ ] Guard: plain-letter shortcuts never fire while the filter field has focus.
- [ ] `Faster`/`Slower` messages adjust the tick interval. Bounds: never below 250 ms, never above 10 s. Show the interval in the header.
- [ ] `TogglePause` stops sampling and re-arming. Header or footer shows the paused state.
- [ ] Last, in this order: `F9` signal (opens the Plan 03 confirmation), `?` help overlay listing every key, `F7`/`F8` nice.
- [ ] Measure: 500 processes, 1 s refresh, steady state. Record heartbyte CPU % in `NOTES.md`.
- [ ] If over target: move collection off `on` into a background task per `blood guide concurrency`. Confirm how results reach `State` before you redesign around channels.
- [ ] Reconcile `NOTES.md` against `heartbyte_IMPLEMENTATION.md`. Patch the spec where the toolchain settled a question (KeyIn form, FFI form, `/proc` reads).
- [ ] Final pass: every `n/a` case from Plans 02 and 04 re-checked on this machine.

## Acceptance

- Every key in spec Section 5 works. No letter shortcut fires inside the filter.
- Under 2% of total CPU at 1 s refresh with 500 processes.

## Verify

- `blood check`
- `blood test`
- `blood lint`
- `blood build`

## Out of scope

- Screen reader support on Linux (upstream `ui` has none). Multi-window.
