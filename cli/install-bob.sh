#!/bin/sh
# Install bob (3D engine for agents, github.com/Bndrwe/bob) for the current Linux user, WSL included.
set -eu

version=v2.0
binary=bob-linux-x86_64
base=https://github.com/Bndrwe/bob/releases/download/$version
bin=$HOME/.local/bin

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
curl -fsSLO "$base/$binary"
curl -fsSLO "$base/SHA256SUMS"
awk -v f="$binary" '$2 == f || $2 == "*" f' SHA256SUMS | sha256sum -c -
mkdir -p "$bin"
install -m 755 "$binary" "$bin/bob"
echo "bob installed: $bin/bob"
