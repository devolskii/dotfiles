#!/usr/bin/env bash
# Builds Nemo with type-to-jump for the installed nemo version. Re-run after nemo updates.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
pkgver="$(pacman -Q nemo | cut -d' ' -f2)"
ver="${pkgver%-*}"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
curl -fsSL "https://github.com/linuxmint/nemo/archive/refs/tags/$ver.tar.gz" | tar xz -C "$tmp"
cd "$tmp/nemo-$ver"
patch -p1 < "$here/type-to-jump.patch"
meson setup build --prefix=/usr --libexecdir=lib/nemo --buildtype=release
ninja -C build
DESTDIR="$tmp/stage" meson install -C build --no-rebuild >/dev/null
install -m755 "$tmp/stage/usr/bin/nemo" "$here/nemo.new"
mv "$here/nemo.new" "$here/nemo"
echo "$pkgver" > "$here/version"
echo "Installed patched nemo $pkgver. Run 'nemo -q' and reopen Nemo to use it."
