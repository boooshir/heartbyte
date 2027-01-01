# heartbyte: implementation spec (Blood + native `ui`)

Audience: an AI coding agent. Build a Linux system monitor with three screens: Overview, Applications, Processes.

## 0. Rules for the agent

1. Blood is pre-alpha with no backward compatibility. Do not write it from memory or by analogy with Rust.
2. Before coding, run `blood --version`, `blood guide`, `blood guide std`, `blood guide ui`, `blood guide ffi`, `blood guide effects`, `blood guide testing`, `blood guide packages`. After `blood pkg add`, read the `ui` source pinned in the workspace by `blood pkg show ui` (`README.md`, `examples/checklist.blood`). Do not trust a stray local clone: its vintage may not match your toolchain, and its examples may document a superseded API.
3. If this spec disagrees with the installed toolchain, the toolchain wins. Record the difference in `NOTES.md`.
4. Ask before running any installer.
5. After edits run `blood check` and `blood test`. Finish each milestone with `blood lint` and `blood build`.

Syntax traps: mutable bindings are `let x = 0` then `x += 1` (no `let mut`), no trailing `;`, only `//` comments, variants are `.Some(x)` / `.None`.

## 1. Setup

Linux UI requirements (unverified on the dev machine — check before installing anything, Rule 4): Clang 19+, Vulkan driver, `wgpu-native` v29 in `/usr/local`, dev packages for Wayland, XCB, xkbcommon, FreeType, HarfBuzz, Fontconfig. On the machine where this spec was reviewed, Clang was 23.x and no `wgpu-native` existed under `/usr/local`.

The package already exists (`package.blood`, `entry: "heartbyte.main"`). Do not re-run `blood new`.

```sh
blood pkg add ui --allow-ffi --allow-callback=blood_ui_live_relayout_cb
blood pkg add ui.app --allow-ffi
blood pkg show ui
```

`ui.app.run` (Section 2) needs the `ui.app` dep as well as `ui`. Check the manifest `Dep` form with `blood guide packages`.

Our own C calls also need an `ffi: Ffi { symbols: [...] }` entry in the package manifest.

## 2. Architecture

```
collect/  /proc, /sys, NVML -> Snapshot   (no ui imports)
model/    history ring buffers, CPU deltas, sort, filter, tree (pure)
view/     theme (Zed JSON loader, tokens), shell, overview, apps, processes, graph
main      State, Msg, draw, on
```

UI model (documented API):

Standardize on `ui.app.run`. Both `ui.run` and `ui.app.run` exist in toolchain 0.0.29; `blood guide ui` tables `ui.app.run` as the desktop entry, and its `on` mutates `cmds` in place and returns nothing. Do not mix the two signatures.

```blood
fn draw(s: State, mut v: ui.View<Msg>) { ... }
fn on(mut s: State, move msg: Msg, mut cmds: ui.Cmds<Msg>) { ... }

pub fn main() -> u8 { provide { ui.WindowHost } { ui.app.run("heartbyte", 1280.0, 820.0, State {}, draw, on) } }
```

Both run APIs bound `Msg: std.Clone + std.Storable`. Check `Query(text)` against that bound at Milestone 1.

- Sampling: `cmds.after(std.time.millis(1000), .Tick)`, re-armed in each `.Tick`. Send the first tick at startup with `cmds.send(.Tick)`.
- `draw` only reads `State`. No file or FFI calls inside it.
- Start by collecting inside `on`. Measure it. If a sample takes over 8 ms, move collection to a background task (`blood guide concurrency`) and confirm how results can reach the UI before designing around it.

Messages:

```
Tick, Go(screen), TogglePause, Faster, Slower,
Query(text), Scope(all|mine|running), ToggleTree, Sort(column),
SetTheme(name), SelectPid(pid), SelectApp(id), AskSignal(pid, sig), ConfirmSignal, Cancel, Quit
```

## 3. Data model

Field shapes, not compile-checked code. Adapt types to the toolchain. "optional" means the UI shows `n/a`, never 0.

| Struct         | Fields                                                                                                       |
| -------------- | ------------------------------------------------------------------------------------------------------------ |
| Cpu            | model, total_pct, freq_ghz (optional), power_w (optional), package_c (optional), limit_c (optional), cores[] |
| Core           | id, core_id, pct, temp_c (optional)                                                                          |
| Gpu (optional) | name, pct, vram_used, vram_total, temp_c, power_w, fan_pct (optional)                                        |
| Mem            | total, used, cache, free, swap_used, swap_total                                                              |
| Mount          | path, total, used_pct, read_bps, write_bps                                                                   |
| Proc           | pid, ppid, start_time, name, user, state, cpu_pct, rss, threads, cmd                                         |
| App            | id, name, exe, main_pid, pids[], cpu_pct, rss, uptime_s, windows[] (optional)                                |

History: fixed ring buffer of 60 samples for CPU %, CPU temperature, GPU %.

## 4. Collectors

| Value           | Source and rule                                                                                                                                             |
| --------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------- |
| CPU %           | `/proc/stat` deltas. idle = idle + iowait. Total excludes guest fields (already in user)                                                                    |
| Frequency       | `/sys/devices/system/cpu/cpu*/cpufreq/scaling_cur_freq` (kHz)                                                                                               |
| CPU temperature | `/sys/class/hwmon/hwmon*/`: pick by `name`, then match `temp*_label`. Values are millidegrees                                                               |
| Intel per-core  | `coretemp` labels `Core N`; map through `cpu*/topology/core_id`. Hyperthread siblings share a value. Match `physical_package_id` on multi-socket            |
| AMD             | `k10temp` gives `Tctl`/`Tccd`, no real per-core. Leave core temp empty; do not copy package temp into rows                                                  |
| Memory          | `/proc/meminfo`: cache = Buffers + Cached + SReclaimable; free = MemFree; used = total - free - cache                                                       |
| Disks           | `/proc/mounts` + `statvfs` (FFI); rates from `/proc/diskstats` (sectors are 512 bytes)                                                                      |
| Processes       | `/proc/[pid]/stat`, `status`, `cmdline` (NUL-separated). In `stat`, split after the last `)`. Empty `cmdline` means a kernel thread: show `[name]`      |
| Process CPU %   | delta (utime + stime) / delta total jiffies * 100, so 100% = whole machine                                                                                  |
| GPU             | NVIDIA: NVML (`libnvidia-ml.so.1`) through FFI. AMD: `/sys/class/drm/card*/device` (`gpu_busy_percent`, `mem_info_vram_*`, hwmon). Intel: show n/a at first |
| Apps            | group by cgroup `app-*.scope`, match `.desktop` files for the name                                                                                          |

- A process can vanish mid-read: skip it, never fail the sample.
- Window titles depend on the compositor and are restricted on Wayland. Ship Apps without them first and hide the Windows section when empty.
- File reads: `std.sys.Fs.read_text(path)?` under `provide { std.sys.Host }` (`read_text(str) -> str fails { std.sys.IoError, Malformed }`). Directory listing exists: `std.sys.Fs.list(str) -> Vec<std.sys.DirEntry>`. Still unverified: whether `read_text` handles zero-length `/proc` files. Spike it at Milestone 0. If not, use libc through FFI.

FFI form (verify with `blood guide ffi`):

```blood
extern service Proc {
    fn kill(pid: i32, sig: i32) -> i32 = "kill";
}
```

## 5. Visual design

### Themes (Zed theme format)

Do not hardcode colours. Load Zed theme family files (`https://zed.dev/schema/themes/v0.2.0.json`): `{ name, author, themes: [{ name, appearance, style }] }`. `heartbyte-theme.json` ships Heartbyte Dark, Heartbyte Light and Gruvbox Dark.

Only standard Zed keys are used, so other Zed themes can be dropped in unchanged.

| heartbyte token             | Zed `style` key                                    | Fallback if missing           |
| --------------------------- | -------------------------------------------------- | ----------------------------- |
| bg                          | `background`                                       | built-in                      |
| panel                       | `panel.background`                                 | `surface.background`, then bg |
| grid / line                 | `border.variant`                                   | `border`                      |
| control_border              | `border`                                           | built-in                      |
| track                       | `element.background`                               | line                          |
| row_selected                | `element.selected`                                 | track                         |
| text                        | `text`                                             | built-in                      |
| muted, link                 | `text.muted`                                       | text                          |
| cpu / cpu_hot               | `terminal.ansi.blue` / `terminal.ansi.bright_blue` | `text.accent` / cpu           |
| gpu                         | `terminal.ansi.magenta`                            | `text.accent`                 |
| memory                      | `terminal.ansi.yellow`                             | `warning`                     |
| disk                        | `terminal.ansi.cyan`                               | `success`                     |
| temperature                 | `warning`                                          | `terminal.ansi.yellow`        |
| danger (text, fill, border) | `error`                                            | `terminal.ansi.red`           |

Derived: memory cache = 55% memory over panel; graph fill = series at 12% alpha; cpu cell fill = cpu at 28%; text on a danger fill = bg. "built-in" means the Heartbyte theme with the same `appearance`.

Loader rules:

- Colours are `#rrggbbaa` or `#rrggbb`. `null` or an unparseable value means missing.
- Blend alpha over the surface underneath.
- Ignore unknown keys (`syntax`, `players`, `editor.*`). Accept JSON only.
- Search built-ins, then `$XDG_CONFIG_HOME/heartbyte/themes/*.json` (default `~/.config/heartbyte/themes`). A bad file is reported and skipped.
- Save the chosen theme name in config. Switching applies on the next `draw`, no restart.
- Neovim colorschemes are Lua or Vimscript, so they are not loaded directly. Convert them to this JSON format.
- Third-party themes may have low contrast; do not rely on colour alone for state.

### Shell (all screens)

- Window 1280×820. Panel gap and outer padding 12. Panel padding 14 vertical, 16 horizontal.
- Header 52: `heartbyte`, tabs `Overview 1`, `Applications 2`, `Processes 3` (active has a 2 px underline). Right side on Overview: host, kernel, uptime, load, refresh interval. Other screens: cpu, gpu, mem, uptime, as colour-coded mono text (cpu blue, gpu purple, mem amber). The theme picker dropdown sits at the far right of the header on every screen.
- Footer about 32: key hints in muted mono, per screen. Overview: `1·2·3 switch view  +/- refresh rate  p pause  ? keys  q quit`. Applications: `↑↓ select  enter show processes  del quit app  ? keys`. Processes: `/ filter  t tree  ←→ sort column  F9 signal  F7/F8 nice  state: R running · S sleeping · I idle`.
- Below about 900 wide, side-by-side panels stack.

### Overview

```
+ CPU ------------------------------------------------------+
| 29%  58°C  model          GHz W | C0 [bar] 62% 58°C  C1 .. |
| usage graph, h=116              | 16 rows in 2 columns     |
| temperature line, h=40, peak/limit                        |
+ GPU -----------------------+ Memory ----------------------+
| %, name, temp, W, fan      | %, used of total             |
| graph h=88, VRAM bar       | stacked used/cache/free, swap|
+ Disks ---------------------+ Top processes (5) -----------+
```

Graphs: 1.5 px line, 12% alpha area fill, three faint grid lines on CPU usage, 0-100% scale. Temperature scale 40-80 °C in the mockup; in the app use 30 °C to the sensor limit. CPU usage graph carries axis labels `60s ago`, `usage 0-100%`, `now`. The temperature line label reads `package temperature` at left and `60s peak <peak> °C · limit <limit> °C` at right. The Top processes panel header carries an `All processes →` link to the Processes screen.

### Applications

- Left: list under the title `Running applications`, with the open count at the panel's top right (`7 open`). Row height 58: 32×32 monogram, name + window title, procs (50), cpu% (60), memory bar and value (220), uptime (60). Selected row has a 3 px `cpu` bar on the left.
- Right, about 320: name, exe, cpu / memory / main pid, windows, "Show in processes", "Quit application…". The two buttons pin to the bottom of the panel; the space above them stays empty.
- Quit needs inline confirmation, then sends SIGTERM to the app's processes.

### Processes

- Toolbar (height 44): filter field (name, user, pid, command), chips All / My processes / Running, Tree view toggle, shown count.
- Table row 28. Columns: pid 52 right, name 190, user 64, state 20, cpu% 60 right with a proportional `cpu` fill at 28% alpha, mem 64 right, threads 32 right, command fills.
- Default sort cpu descending; clicking the active header reverses it. Text columns start ascending, numbers descending.
- Tree: indent by depth with `└`, sort siblings, treat a filtered-out parent as a root.
- Detail panel about 280: name, pid, ppid, full command, cpu, memory, state, threads, "Terminate (SIGTERM)", "Kill (SIGKILL)". Buttons pin to the bottom of the panel. Terminate is neutral, Kill uses the `danger` outline. The table shows state as a letter; the detail panel shows it as a word (`running`, `sleeping`, `idle`).
- Use `v.list` for the table so only visible rows are built. Key rows by pid.
- Empty result: "No process matches. Clear the filter to see all."

### Keys

`1` `2` `3` screens, `+`/`-` refresh rate, `p` pause, `q` quit, `/` focus filter, `t` tree, arrows select and change sort column, `F9` signal, `F7`/`F8` nice, `?` help. On Applications: arrows select, `enter` shows the app in Processes, `del` quits the app (with the usual confirmation). Plain-letter shortcuts must not fire while the filter has focus. The mockup shows `F7`/`F8` and `?` only as hints, so implement them last.

## 6. `ui` notes

- Containers are defer-scoped blocks and take a key: `v.col("root", ui.Box { gap: 8.0 }) { mut v => ... }`. Same shape for `v.row`, `v.scroll(key, ..)`, `v.grid`, `v.list`. Sizes via `ui.Box { w, h, gap, pad, style }` with `.Fill`, `.Hug`, `.Fixed(pt)`. `ui.Box` defaults to `w: .Fill, h: .Hug`; `pad` is `ui.Insets` (`ui.Insets.unset()` when omitted).
- Controls: `v.text`, `v.button(key, label, msg)`, `ui.kit.switch(mut v, key, label, checked, msg, appearance)`. Filter field: either `v.field(key, label, value, spec, send)` stateless, or `v.text_field(key, label, field, spec, send)` with a `ui.TextField` stored in `State` and updated via `apply_change`. Pick one at Milestone 1.
- Shortcuts: `v.on_click(move msg)`, `v.key(ui.KeyIn.Char { ch: 's' }, ui.Mods {}, msg)`. Verify the `Char` payload: 0.0.29 signatures show `ch: u32`, older docs show a char literal.
- Graphs: `v.canvas(key, size, paint)`. Limits are 256 strokes and 128 triangles per canvas, and extras are dropped (use `v.tris` for larger triangle meshes). A 60-sample line with area fill uses 59 strokes and 118 triangles. Use one canvas per series. Read the pinned `pkg/ui` source for painter method names.
- External strings (process names, commands): truncate long values and strip control characters.
- The README reports no screen reader support on Linux.

## 7. Safety

- Before sending a signal, re-read `start_time` for the pid; abort if it changed (pid reuse).
- Every signal needs confirmation. Never signal pid 1 or heartbyte itself.
- Run unprivileged. Show `EPERM` as a message; do not escalate.

## 8. Milestones and acceptance

0. Spike: `ui`/`ui.app` deps added, checklist app builds and runs (`blood run ui.checklist.main` in the pinned `pkg/ui` source), `Msg` bound checked, `read_text` on zero-length `/proc` files tested. Log every spec/toolchain difference in `NOTES.md`.
1. Window, shell, tab switching, theme loader and picker (header), with fake data matching the layouts.
2. CPU and memory collectors, graphs. Total CPU within 3 points of `btop` under steady load.
3. Process table: sort, filter, tree, selection, signals. Test signals on a spawned `sleep` only.
4. Disks, temperatures, GPU. Machines without a sensor or GPU show `n/a` and do not crash.
5. Applications screen.
6. Polish: keys, pause, refresh rate. Target under 2% of total CPU at 1 s refresh with 500 processes.

Tests: theme loading (missing keys, alpha, bad file), parsers against fixture text (including a process name containing spaces and `)`), CPU delta math, tree/sort/filter, and UI interactions with `ui.Scene` and `ui.FakeShell`.
