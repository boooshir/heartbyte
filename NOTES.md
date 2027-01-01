# NOTES: spec vs toolchain (0.0.29, #60aab0c7)

## 2027-01-01 — v0.1.1 release

- `package.blood` version bumped 0.1.0 → 0.1.1. Rebuilt release tarball and published `v0.1.1` at https://github.com/boooshir/heartbyte/releases/tag/v0.1.1 (asset `heartbyte-linux-x86_64.tar.gz`, 4.4 MB).
- Verified from a non-repo directory via the raw GitHub one-liner: `latest` resolves to v0.1.1, downloads the archive, installs binary + `~/.local/lib/heartbyte/libwgpu_native.so` + desktop entry + icon; ldd resolves the bundled lib. Re-ran `./install.sh --latest` on this host.
- Note: running the one-liner from inside a checkout that contains `./heartbyte` installs the local build instead of the release (intended local-build behavior); run from elsewhere to force release, or use `--latest`.

## 2027-01-01 — Detail stat cards on grid

- Added `stat_card` helper: 62 px fixed-height card, single-line label 10.5 pt (via text_box, no wrap), single-line value 15 pt truncated, `track` bg, radius 8.
- Processes detail: 2×2 `v.grid` `[Fr 1, Fr 1]` with labels cpu / memory / state / threads; "resident memory" shortened to "memory" so it stays on one line.
- Applications detail: 2×2 grid with cpu / memory / main pid / uptime (uptime added as 4th card for symmetry).
- Verified screenshot: cards equal width/height, no text wrapping. Checks green (`blood check`, 26 tests, lint 0, build); release tarball rebuilt and re-uploaded to v0.1.0; reinstalled with `./install.sh --latest`.

## 2027-01-01 — Processes responsive + sort arrows

- Split Processes into `processes`, `procs_table_panel`, `procs_rows`, `procs_detail_panel`.
- Wide (`>= 1100`): table Fill + detail 280 side by side, table own scroll. Compact (`< 1100`): outer `v.scroll("procs_scroll")`, table panel full width (toolbar + fixed-height inner scroll `vh - 450`, min 240), detail panel full width below; compact drops user/state/thr columns and shortens toolbar chips to All/Mine/Running and Tree.
- Detail uses stat cards (2×2), command box truncated (70 chars wide / 140 compact), buttons side-by-side in compact.
- `sort_label(base, col, s)` appends `↓` / `↑` for the active sort column; applied to pid, name, user, s, cpu%, mem, thr and command headers. Header cells use `head_cell_s` with Sizing (command fills).
- Also restored `draw` function lost during refactor (re-inserted from HEAD).
- Checks: `blood check`, `blood test` (26 passed), `blood lint` 0 warnings, `blood build`; compact Processes screenshot verified. Release tarball rebuilt and re-uploaded over v0.1.0; reinstalled with `./install.sh --latest`.

## 2027-01-01 — Processes default selection fix

- Detail panel used `snap.procs[0]` (pid 1, systemd) when `sel_pid` did not match, while the table highlighted nothing.
- `processes()` now computes one effective selection: `s.sel_pid` if visible in the filtered/sorted `display`, else `display[0]`, else none. Highlight and detail both use it; empty filter result hides the detail panel instead of showing systemd.
- Verified screenshot on Processes: top CPU process highlighted, detail matches. Rebuilt release tarball and re-uploaded `v0.1.0` asset; reinstalled with `./install.sh --latest`.

## 2027-01-01 — Prebuilt release + one-line install

- Portable release build: wrapper at `$WGPU_PREFIX/bin/wgpu-clang-release` adds `-Wl,-rpath,"\$ORIGIN/../lib/heartbyte:$prefix/lib"` (Blood only accepts wrappers inside `$prefix/bin`). RUNPATH recorded by readelf: `$ORIGIN/../lib/heartbyte:/home/boshir/.local/wgpu-native/lib:/usr/local/lib`.
- `package-release.sh` builds `dist/heartbyte-linux-x86_64.tar.gz` (4.2 MB) containing `heartbyte` + patched `libwgpu_native.so`; engine adds `/dist/` to `.gitignore`.
- `install.sh`: no args with no local `./heartbyte` → downloads latest GitHub release tarball; `--latest` forces it; `.tar.gz` URLs accepted; archive installs binary to `$INSTALL_DIR` and lib to `<parent>/lib/heartbyte/libwgpu_native.so`, skipping the wgpu fetch. Uninstall removes the bundled lib too.
- Published `v0.1.0` at https://github.com/boooshir/heartbyte/releases/tag/v0.1.0 (asset `heartbyte-linux-x86_64.tar.gz`). README has the quick-install one-liner `curl -fsSL https://raw.githubusercontent.com/boooshir/heartbyte/master/install.sh | sh`.
- End-to-end tested in a temp HOME via the raw GitHub one-liner: downloaded release, installed binary+lib+desktop+icon, ldd resolved `../lib/heartbyte/libwgpu_native.so`; uninstall cleaned all files. Also ran `./install.sh --latest` on this host.

## 2027-01-01 — 15 built-in themes + scrollable theme dropdown

- `theme.builtin_json()` now has 15 Zed-format themes: Heartbyte Dark, Heartbyte Light, Gruvbox Dark, Gruvbox Light, One Dark, Catppuccin Mocha, Tokyo Night, Dracula, Nord, Solarized Dark, Ayu Dark, Kanagawa, Rose Pine, Everforest, One Light (3 light, 12 dark).
- Theme dropdown: height capped to `min(80 + n*36, vh - 110)`, list wrapped in `v.scroll("theme_list_scroll")` inside the panel, item font 12 pt*scale; all 15 fit at 941x1024 and scrolls on smaller windows.
- Test updated to expect 15 themes and last name One Light.
- Checks green: `blood check`, `blood test` (26 passed), `blood lint` (0 warnings), `blood build`. Screenshot verified all 15 entries render in the dropdown. Reinstalled to `~/.local/bin`.

## 2027-01-01 — Graph refresh + OpenMono default font

- Graph bug after memory cleanup: removing fake history exposed `x = i/(n-1)*w` stretching, so each new sample rescaled the whole chart. `graph()` now uses a fixed 60-slot right-aligned time axis (`x = (60-n+i)/59 * w`): samples scroll in from the right, no rescale.
- Graph style: gradient area fill via `Ctx.tri` per-vertex colours (top `over_srgb(panel, color, 0.42)`, bottom 0.03), 3 faint grid lines at 25/50/75 %, 1.5 px round-cap line, 2 px current-value square at newest sample. Temperature graph y-scale now 30 °C to the real `limit_c` (fallback 80). Triangle count: 59*2 fill + 2 marker = 120 of 128.
- Default font: registered OpenMono as user face with `r.font(ui.FACE_USER, "OpenMono", 0u8)` and set `face: ui.FACE_USER` on every `ui.Font` in `main.blood` (txt, cells, headers, labels, field spec). All buttons switched from plain `v.button` to themed `button_styled` with the OpenMono face added.
- Re-ran `./install.sh` so `~/.local/bin/heartbyte` has the changes.
- Checks: `blood check`, `blood test` (26 passed), `blood lint` (0 warnings), `blood build` ok. Screenshot verified: graph fills right-aligned and text renders in OpenMono.
- Font scale: `const FONT_SCALE: f32 = 1.18` with `fs(pt)` applied to every `ui.Font` size in `main.blood`. Header adjusted: compact threshold now `vw < 1100`; when labels are shown in compact (900–1100) the brand text hides (logo only, brand width 28) and tab widths are [108,142,118] (row 384, label 12 pt*scale); compact stats cells 64 px in a 208 px row; non-compact brand width 160.
- A wide window (1896 px) was captured with another window overlapping; under it the 50/50 CPU chart/cores split and side-by-side GPU/Memory, Disks/Top panels render as expected.

## 2027-01-01 — Memory panel redesign + local install

- Memory panel: header row (Memory label + 28 pt pct left, "used of total" right), 16 px stacked bar, 3 equal legend columns (colour dot + label + value via `legend_item`), divider line, swap row with "disabled" when no swap, full-width 6 px swap bar.
- `install.sh` installs binary + `.desktop` + 512 px icon under `$XDG_DATA_HOME` (or `/usr/local/share` with `--system`); icon embedded as base64 fallback for remote installs.
- Installed on this host: `~/.local/bin/heartbyte`, `~/.local/share/applications/heartbyte.desktop`, `~/.local/share/icons/hicolor/512x512/apps/heartbyte.png`. Installed binary launched and rendered.

## 2027-01-01 — Memory reduction pass

Baseline idle RSS: ~93.1 MB after 3 s, 93.4 MB after 15 s (stable, no leak). smaps: Mesa/LLVM/Vulkan ~33 MB, `libwgpu_native.so` ~5 MB code, heap ~17 MB, rest binary/fonts.

Option 1 — app-side allocations (committed in working tree):
- Removed `State`/`Snapshot` clones at draw call sites (`header`, `footer`, screens, theme popover, overview sub-panels).
- `display_procs` now filters and sorts by index (`model.filter_indices`, `sort_indices`) and materializes only matching `Proc` clones once; table iterates by index clone per row instead of cloning the whole display list; `top_procs` selects top N by sorted indices (no full `procs.clone()`).
- `find_proc` → `find_proc_index` (index lookup, no full snapshot clone); `depth_of` uses borrowed procs.
- `collect_procs` / `collect_apps` / `collect_mounts` called without cloning prev ticks, desktops, procs, disks.
- Removed `fake_snapshot` and dead `sorted_procs`/`filter_procs`; production starts from `collect.blank_snapshot()` with empty histories, seeded by one real `collect_and_update` before the window loop.
- Result: RSS essentially unchanged (93.1 → 91.0 MB after both options). Heap retention is largely wgpu/UI caches, not our transient clones; change still cuts allocation churn.

Option 2 — wgpu-native rebuilt with `memory_hints: wgt::MemoryHints::MemoryUsage`:
- Source: git clone `gfx-rs/wgpu-native` tag `v29.0.0.0` (plus `ffi/webgpu-headers` submodule), patch `src/conv.rs:481` from `Default::default()` to `wgt::MemoryHints::MemoryUsage`, `cargo build --release`.
- Installed over `~/.local/wgpu-native/lib/libwgpu_native.so`; original kept at `libwgpu_native.so.orig-v29` (restore by copying back).
- Result: idle RSS ~91.0 MB (from 93.1 MB); GPU memory blocks now start at 8 MiB device / 4 MiB CPU instead of 128/64 MiB per `pkg/ui/README.md`. App renders normally (screenshot verified).
- Note: `install.sh` still fetches the official release archive for other machines; this patched library lives only in this user's `~/.local/wgpu-native`.

## 2027-01-01 — Theme dropdown no longer shifts content

- Cause: opening the menu added a zero-height `theme_anchor` row into the root column; the root's `gap: 12` then added one extra 12 px gap, pushing content down.
- Fix: root column is `gap: 0.0`; explicit `gap_top` / `gap_bottom` spacers (12 px) sit around the screen content, and `theme_menu_popover` renders between header and `gap_top`. Menu closed renders no node; open renders a 0-height anchor row.
- Verified by pixel comparison at the same window geometry: panel background starts at y=77 with the menu closed and open. Also learned: `grim -g` with a stale geometry string can capture an unrelated window; always re-query `hyprctl clients` after relaunching.
- Checks: `blood check`, `blood test` (26 passed), `blood lint` (0 warnings), `blood build` ok.

## 2027-01-01 — Applications screen responsive redesign

- Split into `apps_rows`, `apps_list_panel`, `apps_detail_panel`, `applications`.
- Wide (`vw >= 1100`): list panel Fill + detail panel fixed 320 side by side; list rows in their own `v.scroll`; columns procs 50 / cpu 60 / memory 232 (140 bar + 84 value) / uptime 60, header aligned with rows via shared widths + spacer 45.
- Compact (`vw < 1100`): whole screen in `v.scroll("apps_scroll")`; list panel hug above detail panel full width; rows drop memory bar and uptime, keep procs 36 / cpu 52 / mem 76; header spacer 43.
- Row polish: 3 px `cpu` accent bar when selected (reserved slot otherwise), 32×32 rounded monogram box (`track` bg), name 13/sub 11 truncated, selected row `row_selected` radius 8.
- Detail polish: stat cards (cpu/memory/main pid) on `track` cards, window title rows on `bg` cards, neutral outline `Show in processes`, danger outline `Quit application…`, confirm box tinted `danger` 12% with solid red Confirm + Cancel buttons. Empty state text when no app scopes.
- Verified screenshot at 941 px (Applications): columns aligned, selected row readable, detail stacked below. Wide layout checked by width math (list inner 712 at 1100 px vs 497 fixed + name fill).
- Checks: `blood check`, `blood test` (26 passed), `blood lint` (0 warnings), `blood build` ok.

## 2027-01-01 — Labeled tabs ([icon] Title) with responsive hiding

- Tab format is now `[icon] Title` inside the pill: 24 px canvas + 6 px gap + 13 pt label, centered. Active: icon/label/underline `#ff4655`, pill `over_srgb(t.bg, #ff4655, 0.16)`, underline spans the tab minus 20 px. Inactive: muted icon+label. Whole pill clickable (`Msg.Go`).
- Responsive labels: `vw >= 900` shows titles; below 900 falls back to icon-only tabs (32 px each, row 112 px), same as before.
- Fixed tab geometry by width band (labels never move tabs): normal [116,140,120] row 392; compact (900–1000 px) [96,124,108] row 344; icon-only [32,32,32] row 112. Brand row fixed 132 (120 compact). Compact header gap 8, theme button padding 8/5.
- Compact stats on non-Overview used to wrap and overlap the theme button: they now use fixed 56 px cells inside a fixed 180 px row (`w: .Fixed(180.0)`), `cpu % / gpu % / mem %`, no wrap. Verified screenshot at 941 px on Processes: all three stats visible, tabs at the same x as Overview.
- Tab icons shrunk to 18 px (24 px design scaled by k = 18/24, stroke 2*k = 1.5). Brand mark stays 28 px. Verified header screenshot.
- Checks: `blood check`, `blood test` (26 passed), `blood lint` (0 warnings), `blood build` ok.

## 2027-01-01 — Asset icons, real host info, 50/50 CPU

- Assets: the three SVGs are lucide `layout-grid` (overview), `monitor-dot` (application), `cpu` (process). `ui` cannot load SVG files directly (`v.image` needs an uploaded ImageId), so the exact lucide geometry is drawn on a 24×24 canvas (stroke 2, round caps, quadratic corners, arc circle).
- Logo `heartbyte-mark-bits.png`: 8 vertical red `#ff4655` bars (measured geometry in 512 space, scaled to 28×28 canvas as triangles), no white background.
- Header: brand row fixed 132 px, tabs row fixed 112 px, so differing right-side stats (Overview uptime vs cpu/gpu/mem) never shift tabs. Header pad y 8 so 30 px pill + 2 px underline fits 52 px.
- Active tab: icon + 2 px underline in `#ff4655`, pill bg = `over_srgb(t.bg, #ff4655, 0.16)`. Inactive: `muted` icon, clear pill slot (same size) to keep icons fixed.
- Real identity: `collect_and_update` sets host from `/proc/sys/kernel/hostname`, kernel = `"Linux " + /proc/sys/kernel/osrelease`, load from `/proc/loadavg`. On this host: `boshir`, `Linux 7.4.0-6-cachyos`, load 3 floats. Uptime was already real (`btime`). Test added.
- Overview CPU wide layout: `half_w = (inner_w - 16)/2`; `graph_w = cores_w = half_w` (min 200), so chart and core grid split the panel 50/50; below 1100 px they stack full-width.
- Checks: `blood check`, `blood test` (26 passed), `blood lint` (0 warnings), `blood build` ok. Header verified by screenshot; wide CPU split verified by geometry math (window is tiled at 941 px on this desktop).

## 2027-01-01 — Vector header icons + heart-beat brand mark

- Replaced unicode tab glyphs with canvas-drawn outline icons (22×22, 1.7 px round-cap strokes): Overview = tall left panel + two stacked right panels; Applications = 2×2 square grid; Processes = three dot+line rows. Active tab uses `t.text`, inactive `t.muted`; underline unchanged.
- Added brand mark: outline heart (4 cubic beziers) with ECG pulse line through it, 22×22, Blood-red `#dc1f3a`, placed left of the "heartbyte" text in a centered brand row.
- Helpers in `main.blood`: `icon_stroke`, `icon_rect`, `paint_icon_overview`, `paint_icon_apps`, `paint_icon_procs`, `paint_brand_heart`.
- Verified by screenshot: both icon set and heart mark render cleanly at 1×. Checks green: `blood check`, `blood test` 25 passed, `blood lint` 0 warnings, `blood build` ok.

## 2027-01-01 — Header icons, absolute theme dropdown, disk columns

- Tabs are icon-only unicode glyphs: `▦` Overview, `▤` Applications, `☰` Processes, each in a 36 px centered column with a 24x24 glyph box and a 20 px underline for the active tab. Header row and tabs row use `align: .Center`.
- Theme dropdown floats absolutely over content: `theme_menu_popover` anchors a zero-height row directly under the header (`h: .Fixed(0.0)`), then a `v.stack` with an overlay `v.rect` background (fixed 240 x computed height) plus overlay children (buttons/close). No content shift. Note: an overlay *container* `bg` paints below normal content in this ui build; the opaque background must be an overlay `v.rect` leaf with an explicit height, and each child needs `overlay: true` to stay above normal content.
- Disks panel uses fixed columns shared by header and rows: mount Fill left, used group 140 (90 bar + 44 pct right), size 70 right, read/s 60 right, write/s 60 right, gap 10. Header labels right-aligned with values; paths truncated to 24 chars.
- Verified live: header centered, icons align, dropdown floats opaque over CPU panel, disk columns line up. `blood check`, `blood test` 25 passed, `blood lint` 0 warnings, `blood build` ok.

## 2027-01-01 — UI fixes after first live run

- Intel iGPU: `collect_gpu(prev_rc6, dt_ms) -> (Option<Gpu>, Option<u64>)` now detects DRM cards with driver `i915`/`xe`. Name via `lspci -s <PCI_SLOT_NAME> -mm` (bracket marketing name, vendor prefix), e.g. "Intel UHD Graphics 620". Utilization estimated as `100 - Δrc6_residency_ms * 100 / dt_ms` from `<card>/gt/gt0/rc6_residency_ms`; clamped 0-100. `vram_total = 0` renders "VRAM: shared system memory" instead of a bar. Temp/power/fan stay `n/a` when no hwmon. RC6 estimate is coarse; labelled nowhere in UI, kept in the pct value.
- Tabs: labels are now `Overview`, `Applications`, `Processes` (no numbers); keys unchanged.
- Theme picker: single header button `<name> ▾` → `Msg.ToggleThemeMenu`. `theme_menu_panel` renders an inline right-aligned dropdown under the header (Theme buttons + Close, Escape closes via `CloseTheme`). An overlay/scrim version was tried first and did not size to the viewport reliably, so inline panel chosen. `Msg.SetTheme` closes the menu and saves config.
- Responsive: `overview` / `header` / `processes` read `v.width()`. Below 1100 px: header gaps shrink, overview stacks cores under graphs, GPU over Memory, Disks over Top processes; overview wrapped in `v.scroll("ov_scroll")` so the stack scrolls instead of overlapping the footer. Canvas widths derive from viewport (`vw - 88`, mid panels). Tab text uses fixed-width `text_box` to stop wrapping.
- Processes table: fixed column widths (pid 52 right, name 190, user 64, state 20, cpu 60 right, mem 64 right, thr 32 right, command fills) via `v.text_box` + `text_align`; strings truncated with `model.truncate` (name 22, cmd fitted to width); below 1100 px drops user/state/thr and shrinks detail to 240. Filter field styled with theme colors + placeholder label.
- Wide overview fix: `inner_w = vw - 82` (root/panel padding + scroll gutter); cores column fixed at 360 px; `graph_w = inner_w - 360 - 16` (min 200). Graph and cores now fit exactly inside the panel at wide sizes; no fixed 720 canvas.
- All checks green: `blood check`, `blood test` (25 passed, incl. live Intel detection), `blood lint` (0 warnings), `blood build`.

## 2027-01-01 — wgpu-native v29 installed, window opens

## 2027-01-01 — wgpu-native v29 installed, window opens

- Cause of the stub: `pkg/ui` compiles `linux/shell_linux.c` with `UI_LINUX_HAS_WGPU` only when `<webgpu/webgpu.h>` and `<webgpu/wgpu.h>` are on the include path. They were absent, so the build compiled the stub that returns exit 2 with the runtime message.
- Fix: downloaded `wgpu-linux-x86_64-release.zip` from `gfx-rs/wgpu-native` tag `v29.0.0.0` into `~/.local/wgpu-native` (contains `include/webgpu/*.h`, `lib/libwgpu_native.so`). Wrapper at `~/.local/wgpu-native/bin/wgpu-clang` with `-DUI_LINUX_HAS_WGPU=1 -I.../include -L.../lib -Wl,-rpath,.../lib`, per `pkg/ui/README.md`. Persisted as `BLOOD_CC` in `~/.config/fish/config.fish`. Build with `BLOOD_CC=... blood build` or a new fish shell.
- Window opens and renders on Hyprland (Wayland). `ldd ./heartbyte` shows `libwgpu_native.so` from `~/.local/wgpu-native/lib`.
- Tick bug found by opening the window: `on` armed the timer inside `on`, but `on` is never called without a first message, so the UI stayed on fake data. Rewired `main` to `ui.app.Runner.open` + `Runner.next` with shell `sh.every("tick", std.time.millis(s.interval_ms), Msg.Tick)` (skipped while paused). An initial `collect_and_update` seeds real data before the first frame. `on` no longer arms timers or uses `booted`.
- Fixes found from live data: overview core grid uses `cores.len()` (8 logical on this host, not 16); Top processes sorted by CPU desc; `/proc/<pid>/status` tabs normalized in `parse_status` (mem column was 0); `power_w` no longer inherited from the fake seed (shown as `n/a`).
- Known: `BLOOD_CC` is only in fish config; non-fish invocations need the env var explicitly.
- Checks after changes: `blood check`, `blood test` (24 passed), `blood lint` (0 warnings), `blood build` ok.

## 2027-01-01 — Plan 00 spike

## 2027-01-01 — Plan 01 (shell, theme, fake data)

- `theme.blood`, `collect.blood` (fake snapshot), `model.blood` (history + formatters), `main.blood` (State/Msg/draw/on) implemented. `blood check`, `blood test` (7 passed), `blood lint` (0 findings), `blood build` all pass.
- Binary still exits 2 at runtime: wgpu-native v29 missing (Plan 00 blocker). All verification is compile + unit tests this milestone.
- `ui.Color.srgb` stores linear RGBA. sRGB 17/255 becomes `r ≈ 0.0056`. Test bounds account for this.
- `try` needs `?` inside to catch: `try { expr? } catch { std.NotFound { .. } => ... }`.
- `for x in xs.iter()` does not exist. Plain `for x in xs` walks a `Vec` by borrow; `for x in move xs` consumes it.
- `main` must not list `ui.WindowHost` in `needs`. Wrap the body in `provide { ui.WindowHost, std.sys.Host }`. `std.sys.Env`/`Stdio` come from default layers via `needs` on helpers, not from `provide`.
- Config save from inside `on` needs an inline closure in `main` (callbacks cannot write `needs`). Pattern: `ui.app.run(..., draw, |mut s, move m, mut cmds| { on(mut s, move m, mut cmds); save if theme changed })`.
- Enum payloads are struct-style: `Msg.Go { ix: 2 }`, pattern `Msg.Query { text }`.
- Deferred: responsive stacking below 900 wide (no width source in `State` yet).

## 2027-01-01 — Plan 05 (Applications screen)

- `collect.blood`: `cgroup_app_id` extracts `app-*.scope` segment from `/proc/<pid>/cgroup`; `parse_desktop` reads Name/Exec/StartupWMClass; `load_desktops` scans `/usr/share/applications`, `/usr/local/share/applications`, `~/.local/share/applications`, `$XDG_DATA_DIRS/applications`; `match_desktop` by Exec basename then StartupWMClass containment; `collect_apps` groups procs, sums cpu/rss, main pid = lowest pid, uptime from `/proc/stat` btime, sorts by cpu desc. `read_boot_time` parses `btime`.
- `main.blood`: State caches `desktops` at startup and `boot_time` on first tick. `collect_and_update` refreshes `snap.apps` and `snap.uptime_s` each tick. New Msg `ShowAppInProcs { ix }` sets `sel_pid`, query to main pid string, screen 2. Quit app captures all pids + `start_time`s into `confirm_app_pids/starts` at `AskSignal`; `confirm_signal` sends guarded SIGTERM to each, records first error; `Cancel` clears them.
- Tests: cgroup app id parse, desktop entry parse, collect_apps fixture, collect_apps live on this host (Hyprland `app-*.scope` scopes; matched a `.desktop` name "Luciole File Chooser"), plus prior tests. All green: `blood check`, `blood test` (24 passed), `blood lint` (0 warnings), `blood build`.

## 2027-01-01 — Plan 04 (disks, temperatures, GPU)

- Mounts: `/proc/mounts` filtered to `/dev/*` real filesystems (skip pseudo/hidden mounts), totals via `statvfs` FFI (`@repr(C) struct Statvfs`, manifest `symbols: ["kill", "statvfs"]`), rates from `/proc/diskstats` sector deltas * 512 / dt. Cross-checked on this host: `/` total 495810760704 bytes equals `df -B1 /` exactly.
- Thermal: hwmon scan picks `coretemp` first, then `k10temp`/`zenpower`, then first hwmon with a temp input. Intel: `Package id 0` gives package_c and `temp1_crit` gives limit_c; `Core N` labels map through `cpu*/topology/core_id` filtered by `physical_package_id`. AMD: `Tctl`/`Tdie` package only, core temps left empty (never copied). Verified live: 8 logical CPUs share 4 core values (73/72/77/73/73/72/77/73 °C), package ~70 °C.
- GPU: AMD/any sysfs via `/sys/class/drm/card*/device` (`gpu_busy_percent`, `mem_info_vram_*`, hwmon temp/power/fan). Intel has no `gpu_busy_percent` → `n/a`. NVIDIA: NVML FFI not used because `libnvidia-ml.so.1` is absent on this host and a hard link would break the build on non-NVIDIA machines. Instead `nvidia-smi --query-gpu=... --format=csv,noheader,nounits` is parsed when `/proc/driver/nvidia/gpus` exists. Fixture test covers `[N/A]` fan.
- Wiring: `collect_and_update` calls `collect_mounts`, `collect_thermal`, `collect_gpu` each Tick. Package temp pushes to `temp_hist`; GPU % pushes to `gpu_hist`. Core temps fill `cpu.cores[i].temp_c`.
- All checks green: `blood check`, `blood test` (20 passed), `blood lint` (0 warnings), `blood build`.

## 2027-01-01 — Plan 03 (process table and signals)

- `collect.blood`: `parse_proc_stat` splits after the last `)`, so names with spaces/parens work. Test fixture: `my proc (x)`. `parse_status` gets uid, threads, VmRSS. `cmdline` NULs become spaces; empty cmdline waits as `[name]` (kernel threads). `collect_procs` skips vanishing pids, maps uid via `/etc/passwd`, computes cpu % as delta jiffies / delta total jiffies * 100.
- `model.blood`: `sorted_procs` (text asc, numbers desc default), `filter_procs` (scope + query), `tree_order`/`depth_of` (roots + missing parents as roots), tests pass.
- Signals: `extern service ProcKill { fn kill(pid, sig) -> i32 fails { std.os.Errno } = "kill" }`; manifest `ffi: .Some { value: Ffi { symbols: ["kill"] } }`. `guarded_kill` refuses pid <= 1, own pid, missing pid, changed start_time; sends via FFI and surfaces EPERM as text. Tested on a spawned `sleep`: changed start_time aborts, matching start_time sends SIGTERM, process reaches Z.
- Wiring: Tick calls `collect_procs` with previous ticks + delta total jiffies; `Msg.AskSignal` in the closure records `confirm_start`; `Msg.ConfirmSignal` in the closure calls `confirm_signal`; `on` handles state.
- Deviations: Process table uses `v.scroll` (all rows built), not `v.list`. Sort headers are buttons. State shows as word in detail, letter in table. Tree indent uses `└ `.
- All checks green: `blood check`, `blood test` (16 passed), `blood lint` (0 warnings), `blood build`.

## 2027-01-01 — Plan 02 (CPU and memory collectors)

- Real `/proc/stat` delta math in `collect.blood`: idle = idle + iowait, guest fields excluded. Fixture test exact (40.0%).
- Real `/proc/meminfo` parser passes fixture test. Frequency from cpu0 `scaling_cur_freq`; missing file keeps previous value, `n/a` when never seen.
- Tick path: closure in `main` intercepts `Msg.Tick`, calls `collect_and_update` (needs `std.sys.Host`), then `on`. Failed reads keep last snapshot values.
- Histories now live in `State` (`model.History`, cap 60), seeded from fake data. CPU history gets real samples per tick. Temp/GPU histories stay fake until Plan 04.
- Cross-check (busy dev machine, short windows, not steady load): collector test read 38.6% over a ~200 ms window; `top` showed ~30% busy in its window; independent Python `/proc/stat` delta read 27.0%. Same ballpark. The within-3-points-of-`btop` acceptance item stays open until the window opens (wgpu blocker) and a steady-load comparison can run.
- Host facts: CPU Intel i7-8550U, `scaling_cur_freq` present (800171 kHz at idle).

## 2027-01-01 — Plan 00 spike

### Dependencies

- `blood pkg add ui --allow-ffi --allow-callback=blood_ui_live_relayout_cb` — done.
- `blood pkg add ui.app --allow-ffi` — done.
- Pinned source: `blood pkg info ui` reports tag `v0.0.29`, rev `e81cbcb1b714`, cached under `~/.cache/blood/v1/pkgs/`.
- The cached `ui` package has no `examples/` folder. `blood run ui.checklist.main` fails with "expected exactly one build entry". Use a scratch app instead (below).

### Host check (CachyOS Linux)

- Clang 23.1.7. Spec said 19+. Newer is present.
- Vulkan: API 1.4.363, Intel UHD 620 present, `/dev/dri/renderD128` present.
- pkg-config present: wayland-client 1.26.0, xcb 1.17.0, xkbcommon 1.13.3, freetype2 26.7.20, harfbuzz 15.2.0, fontconfig 2.19.0.
- BLOCKER: no `wgpu-native` v29 on this machine. No `webgpu.h` or `wgpu.h` anywhere under `/usr`, `/opt`, or the blood cache.

### UI build spike (scratch app in /tmp/opencode/spike-ui, not shipped)

- Minimal `ui.app.run` app compiles and links: `blood build` ok.
- `Msg` with a `str` payload satisfies `Msg: std.Clone + std.Storable`. Variant form is struct-style: `Query { text: str }`, pattern `Msg.Query { text }`. Tuple form `Query(text: str)` is a syntax error.
- `ui.KeyIn.Char { ch: 's' }` compiles as written, even though signatures show `ch: u32`.
- `cmds.send(msg)` and `cmds.after(delay, msg)` compile.
- `on` for `ui.app.run` is `(mut s, move msg, mut cmds) -> ()`. No startup hook exists. Seed the first sample into `State` in `main`, and arm the timer from the first `on` call (guard with a `booted` flag) or collect before `run`.
- At runtime the spike exits 2 (open failed): `ui linux: built without the wgpu-native v29 renderer; rebuild with webgpu/webgpu.h and webgpu/wgpu.h on the include path.` Window-open stays blocked until wgpu-native v29 headers + lib are installed. Needs user approval (installer).
- The pinned `pkg/ui/README.md` still documents the older `ui.run` / `on -> ui.Cmds<Msg>` form. Both APIs exist in 0.0.29. This project standardizes on `ui.app.run` per `blood guide ui`.

### /proc read spike (scratch app in /tmp/opencode/spike-fs)

- `std.sys.Fs.read_text("/proc/stat")` returns 4827 bytes. Size-0 `/proc` files read fine. No libc FFI fallback needed.
- `std.sys.Fs.read_text("/proc/2/cmdline")` returns `""` (len 0). Kernel-thread detection by empty cmdline works.
- `std.sys.Fs.list("/proc")` returns 386 entries. Directory listing works.
