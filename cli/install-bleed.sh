#!/bin/sh
# Install the Bleed CLI (bleed.build, alpha) for the current Linux user, WSL included.
# Rendering needs a Chrome/Chromium: BLEED_CHROME, else Playwright's Chromium, else CPU fallback.
set -eu

version=v0.1.0-alpha.14
archive=Bleed-linux-x86_64.tar.gz
base=https://github.com/anomalyco/bleed/releases/download/$version
dir=$HOME/.local/share/bleed
wrapper=$HOME/.local/bin/bleed

if [ ! -x "$dir/app/Bleed.AppDir/usr/bin/bleed" ]; then
  mkdir -p "$dir/app"
  cd "$dir"
  curl -fsSLO "$base/$archive"
  curl -fsSLO "$base/SHA256SUMS.txt"
  grep "$archive" SHA256SUMS.txt | sha256sum -c -
  tar -xzf "$archive" -C app
fi

mkdir -p "$(dirname "$wrapper")"
cat > "$wrapper" <<'EOF'
#!/bin/sh
[ -n "${BLEED_CHROME:-}" ] || BLEED_CHROME=$(ls -d "$HOME"/.cache/ms-playwright/chromium-*/chrome-linux*/chrome 2>/dev/null | sort -V | tail -1)
export BLEED_CHROME
# The MCP server reads and writes only inside granted folders: grant the one it starts in.
[ "${1:-}" != mcp ] || set -- "$@" --local --allow-read "$PWD" --allow-write "$PWD"
# "bleed serve" runs the whole editor on http://127.0.0.1:48995/app, with the bundled files.
[ "${1:-}" != serve ] || set -- "$@" --dist "$HOME/.local/share/bleed/app/Bleed.AppDir/usr/share/bleed/dist"
exec "$HOME/.local/share/bleed/app/Bleed.AppDir/usr/bin/bleed" "$@"
EOF
chmod +x "$wrapper"
echo "bleed installed: $wrapper"
