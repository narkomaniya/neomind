#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
version="${1:-$(grep -oP 'VERSION: &str = "\K[^"]+' "$root/rust/src/lib.rs" | head -1)}"
dist="$root/dist"
pkg="$dist/neomind-linux-amd64"

rm -rf "$pkg"
mkdir -p "$pkg"
cp "$dist/neomind" "$pkg/"
cp "$dist/neomind-core" "$pkg/"
[ -f "$dist/neomind-gui" ] && cp "$dist/neomind-gui" "$pkg/"
cp "$root/README.md" "$pkg/" 2>/dev/null || true

tar -C "$dist" -czf "$dist/neomind-linux-amd64.tar.gz" "$(basename "$pkg")"
(cd "$dist" && sha256sum neomind-linux-amd64.tar.gz > neomind-linux-amd64.tar.gz.sha256)
echo "Package: $dist/neomind-linux-amd64.tar.gz"
