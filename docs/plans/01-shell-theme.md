# 01 — Shell and theme (fake data)

Goal: window, shell, and theme system with fake data matching every layout. Spec Sections 2, 5.

## Tasks

- [x] Create `collect/`, `model/`, `view/` directories in `main.blood`'s package layout. `collect/` imports no `ui`. `model/` stays pure. `view/` draws.
- [x] Define `State` and `Msg`: `Tick`, `Go(screen)`, `TogglePause`, `Faster`, `Slower`, `Query(text)`, `Scope`, `ToggleTree`, `Sort(column)`, `SetTheme(name)`, `SelectPid`, `SelectApp`, `AskSignal`, `ConfirmSignal`, `Cancel`, `Quit`.
- [x] Wire `draw(s, mut v)` and `on(mut s, move msg, mut cmds)` through `ui.app.run`. `main() -> u8` under `provide { ui.WindowHost }`.
- [x] Build a fake `Snapshot` in `collect/`: fixed CPU, memory, process, and app values. `on` loads it. `draw` only reads `State`.
- [x] Header (height 52): title, tabs Overview/Applications/Processes with 2 px active underline, keys `1`/`2`/`3`. Tab switch works.
- [x] Header right side: Overview shows host, kernel, uptime, load, refresh interval. Other screens show cpu, gpu, mem, uptime.
- [x] Footer (about 32): muted mono key hints, per screen, exact strings from spec Section 5 Shell.
- [ ] Responsive rule: below about 900 wide, side-by-side panels stack. Deferred: no width-aware branch yet; needs a window-width source in `State`. Visual check also blocked on wgpu-native v29 (see `NOTES.md`).
- [x] Theme loader: parse Zed family JSON `{ name, author, themes: [{ name, appearance, style }] }`. Accept `#rrggbbaa` and `#rrggbb`. Treat `null` and unparseable values as missing. Ignore unknown keys. Accept JSON only.
- [x] Map tokens per spec Section 5 table, with the stated fallbacks. "Built-in" fallback means the Heartbyte theme with the same `appearance`.
- [x] Ship `heartbyte-theme.json` with Heartbyte Dark, Heartbyte Light, Gruvbox Dark.
- [x] Search order: built-ins, then `$XDG_CONFIG_HOME/heartbyte/themes/*.json`, default `~/.config/heartbyte/themes`. Bad file: report it, skip it, keep running.
- [x] Theme picker dropdown at the far right of the header, on every screen (`Heartbyte Dark` in the mockups). Switching applies on the next `draw`. Save the chosen name in config.
- [x] Draw the three fake layouts matching `design/` mockups: Overview panels (CPU, GPU, Memory, Disks, Top processes), Applications list/detail, Processes toolbar/table/detail. Sizes per spec Section 5.
- [x] Overview details from the mockups: CPU graph axis labels (`60s ago`, `usage 0-100%`, `now`), temperature peak/limit label at right, `All processes →` link in the Top processes header switching to the Processes screen.
- [x] Use keyed defer-block containers: `v.col("root", ui.Box { gap: 8.0 }) { mut v => ... }`.
- [x] Pick the filter field form: stateless `v.field(...)`, or `v.text_field(...)` with a `ui.TextField` stored in `State`.

## Acceptance

- All three screens render fake data at 1280x820 and below 900 wide.
- Switching theme recolours the whole window with no restart.
- A corrupt theme file in the user themes directory prints a report and the app still runs.

## Verify

- `blood check`
- `blood test`
- `blood lint`
- `blood build`

## Out of scope

- Real collectors (Plans 02-05). Signals. Keyboard shortcuts beyond `1`/`2`/`3`.
