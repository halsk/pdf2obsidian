#!/usr/bin/env bash
# pdf2obsidian — macOS one-shot installer
#
# Installs Marker self-hosted server as a launchd user agent.
# Prereqs: Python 3.10+, uv (brew install uv)

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INSTALL_DIR="${INSTALL_DIR:-$HOME/workspace/marker-server}"
PORT="${PORT:-8001}"
LABEL="com.geolonia.marker-server"

echo "==> pdf2obsidian macOS installer"
echo "    install dir: $INSTALL_DIR"
echo "    port:        $PORT"

# 1. Check prerequisites
command -v uv >/dev/null || { echo "uv not found. Install: brew install uv"; exit 1; }
command -v launchctl >/dev/null || { echo "launchctl not found (not macOS?)"; exit 1; }

# 2. Create venv and install
mkdir -p "$INSTALL_DIR" && cd "$INSTALL_DIR"
[ -d ".venv" ] || uv venv
uv pip install -r "$REPO_DIR/requirements.txt"

# 3. Prepare log dir
mkdir -p "$HOME/Library/Logs"

# 4. Deploy launchd plist (replace hardcoded /Users/hal with current $HOME)
PLIST_DEST="$HOME/Library/LaunchAgents/$LABEL.plist"
mkdir -p "$HOME/Library/LaunchAgents"
sed -e "s|/Users/hal|$HOME|g" -e "s|--port</string>\\s*<string>8001|--port</string><string>$PORT|g" \
  "$REPO_DIR/launchd/$LABEL.plist" \
  > "$PLIST_DEST"

# 5. (Re)load and start
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$PLIST_DEST"
launchctl kickstart -k "gui/$(id -u)/$LABEL"

echo ""
echo "==> launchd status:"
launchctl list | grep "$LABEL" || echo "(not yet listed, may take a moment)"

cat <<EOF

==> Done.

Initial model download may take 5-15 minutes on first start.
Watch progress with:

  tail -f ~/Library/Logs/marker-server.log

Verify endpoint after model load:

  curl http://localhost:$PORT/

If macOS firewall asks about incoming connections to marker_server, click "Allow"
(required for Tailscale-based cross-device access).

Next step: install the obsidian-marker plugin in Obsidian.
See docs/obsidian-plugin-setup.md.
EOF
