#!/usr/bin/env bash
# Builds dist/lune_<version>_amd64.deb and dist/lune-<version>-linux-x64.tar.gz.
set -euo pipefail
cd "$(dirname "$0")/.."
version="$1"
root="$(mktemp -d)"
trap 'rm -rf "$root"' EXIT

make install DESTDIR="$root" PREFIX=/usr
mkdir -p "$root/DEBIAN" dist
# The C library must be at least as new as the one it was built against.
libc_version="$(getconf GNU_LIBC_VERSION | cut -d' ' -f2)"
cat > "$root/DEBIAN/control" <<CONTROL
Package: lune
Replaces: paroles
Conflicts: paroles
Version: $version
Architecture: amd64
Maintainer: elkhaligy <noreply@github.com>
Depends: libc6 (>= $libc_version), libstdc++6, libgtk-3-0t64 | libgtk-3-0
Section: sound
Priority: optional
Description: Spotify lyrics with English translation
 Shows the lyrics of the song playing in Spotify, in time with the music,
 with an English translation under each line.
CONTROL
chmod 755 "$root" "$root/DEBIAN"
dpkg-deb --root-owner-group --build "$root" "dist/lune_${version}_amd64.deb"
tar -czf "dist/lune-${version}-linux-x64.tar.gz" \
  -C build/linux/x64/release/bundle --transform "s,^\.,lune-${version}," .
