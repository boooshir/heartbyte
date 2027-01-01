# 00 — Spike

Goal: prove the `ui` stack builds and runs. Close every open question in the spec before real code.

## Tasks

- [x] Ask the user before you run `blood pkg add ui --allow-ffi --allow-callback=blood_ui_live_relayout_cb`.
- [x] Ask before you run `blood pkg add ui.app --allow-ffi`. `ui.app.run` needs this dep.
- [x] Run `blood pkg show ui` and `blood pkg show ui.app`. Read the pinned `pkg/ui` source in the workspace. Ignore any stray clone on disk.
- [x] Run `blood guide packages`. Check the manifest `Dep` form the add commands produced.
- [ ] Build and run the checklist app: `blood run ui.checklist.main` from the pinned `pkg/ui` source. Blocked: the cached `ui` package ships no `examples/`. A scratch `ui.app.run` app builds instead (see `NOTES.md`).
- [x] Check the host: Clang version, Vulkan driver, `wgpu-native` under `/usr/local`, Wayland/XCB/xkbcommon/Freetype/HarfBuzz/Fontconfig dev packages. Record results in `NOTES.md`.
- [x] Write a throwaway `Msg` enum with `Query(text: str)`, `Go(screen)`, `SelectPid(pid: i64)`. Check it satisfies the `Msg: std.Clone + std.Storable` bound of `ui.app.run`.
- [x] Test `std.sys.Fs.read_text` on a zero-length `/proc` file (for example `/proc/[pid]/cmdline` of a kernel thread). Record pass/fail in `NOTES.md`. Fail means read `/proc` through libc FFI later.
- [x] Confirm the `ui.KeyIn.Char` payload form (`ch: u32` in 0.0.29 signatures). Record the working form in `NOTES.md`.
- [x] Confirm the first-tick path: `cmds.send(.Tick)` at startup, `cmds.after(std.time.millis(1000), .Tick)` re-arm. No startup hook exists: seed `State` in `main`, arm from the first `on` call.
- [x] Create `NOTES.md` with every answer above, dated.

## Acceptance

- Checklist app opens a window and closes cleanly. NOT MET: window-open is blocked on wgpu-native v29 (see `NOTES.md`). Scratch app builds and links.
- Every unverified item in the spec has a recorded answer or a recorded blocker. Met, except wgpu-native install, which needs user approval.

## Verify

- `blood check`
- `blood test`

## Out of scope

- Any collector, layout, or theme code.
