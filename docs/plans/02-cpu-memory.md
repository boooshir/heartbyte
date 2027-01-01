# 02 — CPU and memory collectors

Goal: real CPU and memory numbers, graphs fed by history. Spec Sections 3, 4, 8.2.

## Tasks

- [x] Parse `/proc/stat`. Compute total CPU % from deltas: idle = idle + iowait, exclude guest fields (already counted in user). Unit-test the delta math.
- [x] Collect per-core CPU % from `/proc/stat` cpu lines.
- [x] Read frequency from `/sys/devices/system/cpu/cpu*/cpufreq/scaling_cur_freq` (kHz). Missing file shows `n/a`, never 0.
- [x] Read CPU model from `/proc/cpuinfo`.
- [x] Parse `/proc/meminfo`: cache = Buffers + Cached + SReclaimable, free = MemFree, used = total - free - cache.
- [x] Add a 60-sample ring buffer in `model/` for CPU %, CPU temperature, GPU %. Temperature and GPU stay empty until Plan 04.
- [x] Sample on `.Tick` (1 s), re-arm with `cmds.after`. Measure the sample time inside `on`. Over 8 ms means Plan 06 background collection: check `blood guide concurrency` first.
- [x] Draw the CPU usage graph: 1.5 px line, 12% alpha fill, three faint grid lines, 0-100% scale, height 116. One `v.canvas` per series. 60 samples fit the 256-stroke / 128-triangle limit.
- [x] Draw the memory panel: used/cache/free stacked bar, swap used/total, percent and used-of-total text.
- [ ] Compare total CPU % against `btop` under steady load. Record both readings in `NOTES.md`. Deferred: window-open blocked on wgpu-native v29, so no steady-load UI reading yet. Fixture math exact, real-`/proc` test in range, `top` cross-check same ballpark (see `NOTES.md`).

## Acceptance

- Total CPU % stays within 3 points of `btop` under steady load.
- Missing frequency file shows `n/a`. No crash.

## Verify

- `blood check`
- `blood test` (delta math, meminfo parser fixture)
- `blood lint`
- `blood build`

## Out of scope

- Temperatures, GPU, disks (Plan 04). Process CPU % (Plan 03).
