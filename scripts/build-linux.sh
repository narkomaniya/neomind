#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
dist="$root/dist"
mkdir -p "$dist"

echo '==> building Rust core'
cargo build --release --manifest-path "$root/rust/Cargo.toml"

echo '==> building Go CLI'
cd "$root"
CGO_ENABLED=0 go build -trimpath -o "$dist/neomind" ./cmd/neomind
cp -f "$root/rust/target/release/neomind-core" "$dist/neomind-core"
chmod +x "$dist/neomind" "$dist/neomind-core"

if [ "${NEOMIND_SKIP_GUI:-0}" != "1" ]; then
  if pkg-config --exists gtk+-3.0 webkit2gtk-4.1 2>/dev/null; then
    echo '==> building desktop GUI (webkit2gtk-4.1)'
    CGO_ENABLED=1 go build -trimpath -tags webkit2_41 -o "$dist/neomind-gui" ./cmd/neomind-gui
    chmod +x "$dist/neomind-gui"
  elif pkg-config --exists gtk+-3.0 webkit2gtk-4.0 2>/dev/null; then
    echo '==> building desktop GUI (webkit2gtk-4.0)'
    CGO_ENABLED=1 go build -trimpath -o "$dist/neomind-gui" ./cmd/neomind-gui
    chmod +x "$dist/neomind-gui"
  else
    echo '==> skipping GUI (install libgtk-3-dev libwebkit2gtk-4.1-dev or libwebkit2gtk-4.0-dev)'
  fi
fi

echo "NeoMind is ready: $dist"
