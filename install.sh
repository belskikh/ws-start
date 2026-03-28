#!/usr/bin/env bash
set -euo pipefail

# ─────────────────────────────────────────────────────────
# install.sh — install ws-start, ws-edit, ws-stop to PATH
# ─────────────────────────────────────────────────────────

INSTALL_DIR="${1:-$HOME/.local/bin}"

GREEN='\033[0;32m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

mkdir -p "$INSTALL_DIR"

for cmd in ws-start ws-edit ws-stop; do
    cp "$SCRIPT_DIR/$cmd" "$INSTALL_DIR/$cmd"
    chmod +x "$INSTALL_DIR/$cmd"
    echo -e "${GREEN}✓${NC} Installed $cmd → $INSTALL_DIR/$cmd"
done

# Check if INSTALL_DIR is in PATH
if [[ ":$PATH:" != *":$INSTALL_DIR:"* ]]; then
    echo ""
    echo -e "${CYAN}Add this to your shell profile (~/.zshrc or ~/.bashrc):${NC}"
    echo ""
    echo "  export PATH=\"$INSTALL_DIR:\$PATH\""
    echo ""
fi

echo ""
echo -e "${BOLD}${GREEN}Installed!${NC} Commands available: ws-start, ws-edit, ws-stop"
echo ""
echo -e "${BOLD}Quick start:${NC}"
echo "  cd ~/your-project"
echo "  ws-start feature-auth      # create workspace"
echo "  claude                     # or codex, opencode, aider..."
echo ""
echo -e "${BOLD}Prerequisites:${NC}"
echo "  brew install cmux          # or already installed"
echo "  npm i -g diffity           # or use npx (auto-fallback)"
echo "  VS Code / Cursor with CLI  # for ws-edit"
