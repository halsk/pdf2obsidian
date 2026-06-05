#!/usr/bin/env bash
# pdf2obsidian — WSL2 (Linux) one-shot installer
#
# Installs Marker self-hosted server as a systemd user service.
# Prereqs: Python 3.10+, uv (https://docs.astral.sh/uv/)

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INSTALL_DIR="${INSTALL_DIR:-$HOME/workspace/marker-server}"
PORT="${PORT:-8001}"

echo "==> pdf2obsidian WSL2 installer"
echo "    install dir: $INSTALL_DIR"
echo "    port:        $PORT"

# 1. Check prerequisites
command -v uv >/dev/null || { echo "uv not found. Install: curl -LsSf https://astral.sh/uv/install.sh | sh"; exit 1; }
command -v systemctl >/dev/null || { echo "systemd not found"; exit 1; }

# 2. Create venv and install
mkdir -p "$INSTALL_DIR" && cd "$INSTALL_DIR"
[ -d ".venv" ] || uv venv
uv pip install -r "$REPO_DIR/requirements.txt"

# 3. Deploy systemd user unit
mkdir -p "$HOME/.config/systemd/user"
sed -e "s|/home/hal|$HOME|g" -e "s|--port 8001|--port $PORT|g" \
  "$REPO_DIR/systemd/marker-server.service" \
  > "$HOME/.config/systemd/user/marker-server.service"

# 4. Enable + start
systemctl --user daemon-reload
systemctl --user enable --now marker-server.service

echo ""
echo "==> Service status:"
systemctl --user status marker-server.service --no-pager | head -10

cat <<EOF

==> Done.

Initial model download may take 5-15 minutes on first start.
Watch progress with:

  journalctl --user -u marker-server -f

Verify endpoint after model load:

  curl http://localhost:$PORT/

Next step: install the obsidian-marker plugin in Obsidian.
See docs/obsidian-plugin-setup.md.
EOF
