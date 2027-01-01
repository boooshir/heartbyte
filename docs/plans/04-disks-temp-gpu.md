# 04 — Disks, temperatures, GPU

Goal: disk panel, real temperatures, real GPU. Missing hardware shows `n/a`, never crashes. Spec Sections 3, 4.

## Tasks

- [x] Parse `/proc/mounts`. Get totals with `statvfs` through FFI. Record the FFI form from `blood guide ffi` in `NOTES.md`.
- [x] Compute read/write rates from `/proc/diskstats` deltas. Sectors are 512 bytes.
- [x] Draw the disks panel: path, total, used %, read/write rates per spec Section 5.
- [x] CPU temperature from `/sys/class/hwmon/hwmon*/`: select by chip `name`, then match `temp*_label`. Values are millidegrees. Convert once, at collection.
- [x] Intel per-core: `coretemp` labels `Core N`, mapped through `cpu*/topology/core_id`. Hyperthread siblings share one value. Match `physical_package_id` on multi-socket.
- [x] AMD: `k10temp` gives `Tctl`/`Tccd` only. Leave per-core temperature empty. Never copy package temperature into core rows.
- [x] Temperature graph: height 40, scale 30 °C to the sensor limit, peak and limit marked. Feed the ring buffer from Plan 02.
- [x] GPU on NVIDIA: implemented via `nvidia-smi --query-gpu=... --format=csv,noheader,nounits` instead of NVML FFI. Reason: `libnvidia-ml.so.1` is absent on this host and a hard FFI link would break builds on machines without NVIDIA. CSV parse tested; live NVIDIA path untested here. Recorded in `NOTES.md`.
- [x] GPU on AMD: `/sys/class/drm/card*/device` (`gpu_busy_percent`, `mem_info_vram_*`, hwmon).
- [x] GPU on Intel: show `n/a` for now.
- [x] GPU graph: height 88, VRAM bar. Feed the ring buffer from Plan 02.
- [x] Every optional field (frequency, power, temperatures, fan) renders `n/a` when the source file or library is absent.

## Acceptance

- Machine with no sensor or no GPU: panel shows `n/a`, app keeps running.
- Intel machine: per-core temperatures match `sensors` output.
- AMD machine: core rows show `n/a`, package temperature still shows in the CPU panel.

## Verify

- `blood check`
- `blood test` (hwmon parser fixtures, diskstats delta)
- `blood lint`
- `blood build`

## Notes

- Verified on this host (Intel i7-8550U, Intel UHD 620): `/` total from `statvfs` equals `df -B1`; coretemp labels `Package id 0` + `Core 0..3` mapped through `topology/core_id`; 8 logical CPUs share 4 core temperature values; Intel GPU shows `n/a`. No NVIDIA or AMD hardware here, so those paths are code + fixture tests only.

## Out of scope

- Intel GPU metrics. Multi-GPU selection UI.
