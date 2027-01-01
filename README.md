# heartbyte

Linux system monitor and system manager written in Blood with the native `ui` toolkit.

Three screens:

- **Overview** — CPU usage/temperature, per-core grid, GPU, memory, disks, top processes.
- **Applications** — processes grouped by cgroup `app-*.scope`, named from `.desktop` files. Quit sends confirmed SIGTERM.
- **Processes** — sortable, filterable, tree-capable process table. Terminate/kill signals are confirmed and guarded.

Headers, theme picker, and layouts adapt to window width. Themes use the Zed theme JSON format.

## Requirements

Linux with:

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

## Install

Use `install.sh`. No package manager is involved; it installs the binary directly.

Install the locally built `./heartbyte` into `~/.local/bin`:

```sh
./install.sh
heartbyte
```

Install a published binary from a link (downloads the file, then installs it):

```sh
./install.sh https://example.com/heartbyte
```

System-wide install to `/usr/local/bin` (uses `sudo` when needed):

```sh
./install.sh --system
./install.sh --system https://example.com/heartbyte
```

Custom directory:

```sh
INSTALL_DIR=/opt/heartbyte ./install.sh
```

The script also installs desktop integration so launchers show the Heartbyte logo:

- `~/.local/share/applications/heartbyte.desktop` (or `/usr/local/share/applications/` with `--system`)
- `~/.local/share/icons/hicolor/512x512/apps/heartbyte.png` (embedded in `install.sh`, or copied from `assets/` when run from the repo)

The script checks for wgpu-native v29 in `~/.local/wgpu-native` and downloads it if missing (`--skip-wgpu` or `SKIP_WGPU=1` skips this). The binary links `libwgpu_native.so` through the rpath baked in by the wrapper, so keep `~/.local/wgpu-native/lib/libwgpu_native.so` in place. For a different wgpu-native prefix, build with a wrapper whose `prefix` points there before installing.

Manual install without the script, for reference:

```sh
install -Dm755 ./heartbyte ~/.local/bin/heartbyte
# or system-wide:
sudo install -Dm755 ./heartbyte /usr/local/bin/heartbyte
```

First run writes the chosen theme name to `~/.config/heartbyte/theme.txt` and reads user themes from `~/.config/heartbyte/themes/*.json`.

## Uninstall

```sh
./install.sh --uninstall            # removes binary, desktop entry, and icon
./install.sh --system --uninstall   # same under /usr/local
```

Or remove it manually: `rm -f ~/.local/bin/heartbyte ~/.local/share/applications/heartbyte.desktop ~/.local/share/icons/hicolor/512x512/apps/heartbyte.png`.

Optional cleanup of saved config and themes:

```sh
rm -rf ~/.config/heartbyte
```

Optional cleanup of the build artifact and wgpu-native:

```sh
rm -f heartbyte
rm -rf ~/.local/wgpu-native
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
