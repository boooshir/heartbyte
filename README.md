# heartbyte

Linux system monitor and system manager written in Blood with the native `ui` toolkit.

Three screens:

- **Overview** — CPU usage/temperature, per-core grid, GPU, memory, disks, top processes.
- **Applications** — processes grouped by cgroup `app-*.scope`, named from `.desktop` files. Quit sends confirmed SIGTERM.
- **Processes** — sortable, filterable, tree-capable process table. Terminate/kill signals are confirmed and guarded.

Headers, theme picker, and layouts adapt to window width. Themes use the Zed theme JSON format.

## Quick install (prebuilt, no build needed)

Linux x86_64 desktop with a Vulkan driver and the usual Wayland/XCB, xkbcommon, FreeType, HarfBuzz, and Fontconfig runtime libraries. No Blood toolchain, compiler, or Rust needed.

```sh
curl -fsSL https://raw.githubusercontent.com/boooshir/heartbyte/master/install.sh | sh
```

This downloads the latest release (`heartbyte` + bundled `libwgpu_native.so`) and installs:

- `~/.local/bin/heartbyte`
- `~/.local/lib/heartbyte/libwgpu_native.so`
- `~/.local/share/applications/heartbyte.desktop`
- `~/.local/share/icons/hicolor/512x512/apps/heartbyte.png`

Make sure `~/.local/bin` is on `PATH`, then run `heartbyte`. System-wide install:

```sh
curl -fsSL https://raw.githubusercontent.com/boooshir/heartbyte/master/install.sh | sh -s -- --system
```

Direct release download:

<https://github.com/boooshir/heartbyte/releases/latest/download/heartbyte-linux-x86_64.tar.gz>

## Requirements (build from source)

Building from source needs Linux with:

- Blood toolchain `0.0.29` or newer (`blood --version`)
- Clang, a Vulkan driver, and development packages for Wayland, XCB, xkbcommon, FreeType, HarfBuzz, Fontconfig
- `wgpu-native` v29 headers and `libwgpu_native.so`

The `ui` package is already declared in `package.blood`. Do not re-run `blood new`.

## Setup wgpu-native

Unpack the prebuilt release into `~/.local/wgpu-native`:

```sh
mkdir -p ~/.local/wgpu-native
curl -L -o /tmp/wgpu.zip https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.0.0/wgpu-linux-x86_64-release.zip
unzip -o /tmp/wgpu.zip -d ~/.local/wgpu-native
```

Create the Clang wrapper `~/.local/wgpu-native/bin/wgpu-clang` (no `.sh` suffix) and make it executable:

```sh
mkdir -p ~/.local/wgpu-native/bin
cat > ~/.local/wgpu-native/bin/wgpu-clang <<'EOF'
#!/bin/sh
prefix="$HOME/.local/wgpu-native"
exec clang -DUI_LINUX_HAS_WGPU=1 -I"$prefix/include" -L"$prefix/lib" -Wl,-rpath,"$prefix/lib" "$@"
EOF
chmod +x ~/.local/wgpu-native/bin/wgpu-clang
```

Fish shell users can persist the wrapper in `~/.config/fish/config.fish`:

```fish
set -gx BLOOD_CC "$HOME/.local/wgpu-native/bin/wgpu-clang"
```

## Build

From the repository root:

```sh
BLOOD_CC="$HOME/.local/wgpu-native/bin/wgpu-clang" blood build
```

This produces the binary `./heartbyte` in the repository root. Run it from there:

```sh
./heartbyte
```

Optional checks:

```sh
blood check
blood test
blood lint
```

Build a release tarball (`dist/heartbyte-linux-x86_64.tar.gz`, binary + bundled wgpu lib):

```sh
./package-release.sh
```

## Install

Use `install.sh`. No package manager is involved; it installs the binary directly.

Install the locally built `./heartbyte` into `~/.local/bin` (when `./heartbyte` exists, no download happens):

```sh
./install.sh
heartbyte
```

Install the latest GitHub release instead (works with no local build; also the default when `./heartbyte` is missing):

```sh
./install.sh --latest
# or from a clone with no local binary:
./install.sh
```

Install a published binary or release `.tar.gz` from any link:

```sh
./install.sh https://example.com/heartbyte
./install.sh https://example.com/heartbyte-linux-x86_64.tar.gz
```

System-wide install to `/usr/local/bin` and `/usr/local/lib/heartbyte` (uses `sudo` when needed):

```sh
./install.sh --system
./install.sh --system --latest
./install.sh --system https://example.com/heartbyte-linux-x86_64.tar.gz
```

Custom directory (bundled lib goes to `<parent>/lib/heartbyte`):

```sh
INSTALL_DIR=/opt/heartbyte ./install.sh --latest
```

The script also installs desktop integration so launchers show the Heartbyte logo:

- `~/.local/share/applications/heartbyte.desktop` (or `/usr/local/share/applications/` with `--system`)
- `~/.local/share/icons/hicolor/512x512/apps/heartbyte.png` (embedded in `install.sh`, or copied from `assets/` when run from the repo)

Release installs bundle `libwgpu_native.so` next to the binary (`~/.local/lib/heartbyte/`, found via `$ORIGIN/../lib/heartbyte`), so nothing else is downloaded. Local-build and direct-binary installs instead check for wgpu-native v29 in `~/.local/wgpu-native` and download it if missing (`--skip-wgpu` or `SKIP_WGPU=1` skips this). Keep `~/.local/wgpu-native/lib/libwgpu_native.so` in place for those installs.

Manual install without the script (release tarball), for reference:

```sh
tar -xzf heartbyte-linux-x86_64.tar.gz
install -Dm755 heartbyte-linux-x86_64/heartbyte ~/.local/bin/heartbyte
install -Dm755 heartbyte-linux-x86_64/libwgpu_native.so ~/.local/lib/heartbyte/libwgpu_native.so
```

First run writes the chosen theme name to `~/.config/heartbyte/theme.txt` and reads user themes from `~/.config/heartbyte/themes/*.json`.

## Update

Re-run the installer with `--update` (or `--latest`):

```sh
curl -fsSL https://raw.githubusercontent.com/boooshir/heartbyte/master/install.sh | sh -s -- --update
```

For a system-wide install:

```sh
curl -fsSL https://raw.githubusercontent.com/boooshir/heartbyte/master/install.sh | sh -s -- --system --update
```

From a local clone:

```sh
./install.sh --update
```

Your saved theme and user themes under `~/.config/heartbyte/` are preserved.

## Uninstall

```sh
./install.sh --uninstall            # removes binary, bundled lib, desktop entry, and icon
./install.sh --system --uninstall   # same under /usr/local
```

Or remove it manually: `rm -f ~/.local/bin/heartbyte ~/.local/lib/heartbyte/libwgpu_native.so ~/.local/share/applications/heartbyte.desktop ~/.local/share/icons/hicolor/512x512/apps/heartbyte.png`.

Optional cleanup of saved config and themes:

```sh
rm -rf ~/.config/heartbyte
```

Optional cleanup of the build artifact, release tarball, and wgpu-native:

```sh
rm -f heartbyte
rm -rf dist ~/.local/wgpu-native
```

If you added `BLOOD_CC` to your shell config, remove that line as well.

## Keys

| Key | Action |
| --- | --- |
| `1` `2` `3` | Switch screen (Overview, Applications, Processes) |
| `+` `-` | Change refresh interval |
| `p` | Pause/resume sampling |
| `q` | Quit |
| `?` | Help (planned) |

Mouse and in-app buttons cover selection, sorting, theme selection, confirmations, and app actions.

## Project layout

| Path | Purpose |
| --- | --- |
| `main.blood` | `State`, `Msg`, `draw`, `on`, screens and theme popover |
| `collect.blood` | `/proc`, `/sys`, FFI collectors (CPU, memory, processes, disks, thermal, GPU, apps) |
| `model.blood` | History ring buffer, formatters, process sort/filter/tree |
| `theme.blood` | Zed theme JSON loader, fallbacks, built-in themes |
| `assets/` | Tab icons and heartbyte logo |
| `design/` | Screen mockups (dark/light) |
| `heartbyte_IMPLEMENTATION.md` | Implementation spec |
| `docs/plans/` | Milestone task plans |
| `NOTES.md` | Toolchain findings and deviations from the spec |

## Safety

- Every signal opens a confirmation first.
- `start_time` is re-read before sending a signal; pid reuse aborts.
- pid 1 and heartbyte's own pid are refused.
- Runs unprivileged; `EPERM` is shown as a message.

## License

heartbyte is licensed under the MIT License. See [LICENSE](LICENSE).

Copyright (c) 2027 @boooshir.

Prebuilt release tarballs bundle `libwgpu_native.so` from wgpu-native v29, which is dual-licensed under MIT OR Apache-2.0. The Blood toolchain and `pkg/ui` remain under their own licenses.
