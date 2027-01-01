This is a Blood package (`package.blood` + `.blood` files).
Run `blood guide` for syntax/laws, `blood guide std` for typed stdlib signatures, and `blood guide list` for all topics.
Run `blood check` and `blood test` after edits (both auto-sync disk).

## REFERENCE

- Read `heartbyte_IMPLEMENTATION.md` before coding. It owns layouts, collectors, themes, and milestones.
- The installed toolchain wins on conflict with the spec. Record each difference in `NOTES.md`.
- Check `design/` for mockups before view work. It holds 6 PNGs: Overview, Applications, and Processes screens, each in dark and light. Put new mockups there.

## GOALS

- Make a Linux system monitor and system manager in Blood.
- Screens: Overview, Applications, Processes.
- The package already exists. Do not re-run `blood new` without approval.

## HARD RULES

- Run `blood guide`, `blood guide std`, `blood guide ui`, `blood guide ffi`, `blood guide effects`, and `blood guide testing` before coding. Never write Blood from memory.
- `collect/` reads the system. `model/` stays pure. `view/` draws.
- `draw()` reads `State` only. Make no file or FFI calls inside `draw()`.
- Confirm every signal. Re-read `start_time` before you send a signal. Never signal pid 1 or heartbyte itself. Run unprivileged.

## VERIFY

- Run `blood check` and `blood test` after edits.
- Run `blood lint` and `blood build` at each milestone.
