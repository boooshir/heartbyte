#!/bin/sh
# Builds a portable heartbyte tarball: heartbyte + libwgpu_native.so.
# The binary gets rpath "$ORIGIN/../lib/heartbyte" so the installed app finds
# the bundled library next to its install prefix (e.g. ~/.local/bin ->
# ~/.local/lib/heartbyte).
set -eu

WGPU_PREFIX="${WGPU_PREFIX:-$HOME/.local/wgpu-native}"
APP="heartbyte"
ARCH="$(uname -m)"
OUT_DIR="${OUT_DIR:-dist}"
VERSION="$(sed -n 's/.*version: "\([^"]*\)".*/\1/p' package.blood | head -1)"
VERSION="${VERSION:-0.0.0}"

if ! command -v blood >/dev/null 2>&1; then
    echo "error: blood toolchain not found" >&2
    exit 1
fi
if [ ! -f "$WGPU_PREFIX/lib/libwgpu_native.so" ] || [ ! -f "$WGPU_PREFIX/include/webgpu/webgpu.h" ]; then
    echo "error: wgpu-native v29 not found at $WGPU_PREFIX" >&2
    echo "       set WGPU_PREFIX or run ./install.sh once to fetch it" >&2
    exit 1
fi

# Wrapper must live inside $WGPU_PREFIX/bin so Blood treats $WGPU_PREFIX/include
# as a toolchain header root.
mkdir -p "$WGPU_PREFIX/bin"
WRAPPER="$WGPU_PREFIX/bin/wgpu-clang-release"
cat > "$WRAPPER" <<'EOF'
#!/bin/sh
prefix="$HOME/.local/wgpu-native"
exec clang -DUI_LINUX_HAS_WGPU=1 -I"$prefix/include" -L"$prefix/lib" -Wl,-rpath,"\$ORIGIN/../lib/heartbyte:$prefix/lib" "$@"
EOF
chmod +x "$WRAPPER"

BLOOD_CC="$WRAPPER" blood build

if ! readelf -d "./$APP" 2>/dev/null | grep -q '\$ORIGIN'; then
    echo "error: built $APP has no \$ORIGIN runpath; packaging aborted" >&2
    exit 1
fi

STAGE="$(mktemp -d "${TMPDIR:-/tmp}/heartbyte-release.XXXXXX")"
trap 'rm -rf "$STAGE"' EXIT
PKG="heartbyte-linux-$ARCH"
mkdir -p "$STAGE/$PKG" "$OUT_DIR"
cp "./$APP" "$STAGE/$PKG/$APP"
cp "$WGPU_PREFIX/lib/libwgpu_native.so" "$STAGE/$PKG/libwgpu_native.so"
if [ -f LICENSE ]; then
    cp LICENSE "$STAGE/$PKG/LICENSE"
fi
chmod 755 "$STAGE/$PKG/$APP" "$STAGE/$PKG/libwgpu_native.so"

TARBALL="$OUT_DIR/heartbyte-linux-$ARCH.tar.gz"
tar -czf "$TARBALL" -C "$STAGE" "$PKG"

echo "packaged heartbyte v$VERSION: $TARBALL"
tar -tzf "$TARBALL"
