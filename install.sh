#!/bin/bash
# butternotes installer

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_BIN="${HOME}/.local/bin"
INSTALL_CONFIG="${HOME}/.config/butternotes"
BUTTER_DIR="${HOME}/.butter"

echo "Installing butternotes..."

# Check for rofi
if ! command -v rofi &> /dev/null; then
    echo "Warning: rofi is not installed"
    echo "The CLI will work, but the GUI requires rofi"
    echo "Install with: sudo apt install rofi (Debian/Ubuntu)"
    echo "              sudo pacman -S rofi (Arch)"
    echo "              sudo dnf install rofi (Fedora)"
    echo ""
fi

# Check for notify-send (optional)
if ! command -v notify-send &> /dev/null; then
    echo "Note: notify-send not installed (optional)"
    echo ""
fi

# Create directories
mkdir -p "$INSTALL_BIN"
mkdir -p "$INSTALL_CONFIG"
mkdir -p "$BUTTER_DIR"
mkdir -p "$BUTTER_DIR/projects"

# Install script
cp "$SCRIPT_DIR/bin/butternotes" "$INSTALL_BIN/butternotes"
chmod +x "$INSTALL_BIN/butternotes"

# Install themes
cp "$SCRIPT_DIR/config/theme.rasi" "$INSTALL_CONFIG/theme.rasi"
cp "$SCRIPT_DIR/config/quick.rasi" "$INSTALL_CONFIG/quick.rasi"

# Install templates (optional)
if [ -d "$SCRIPT_DIR/config/templates" ]; then
    mkdir -p "$INSTALL_CONFIG/templates"
    cp "$SCRIPT_DIR/config/templates/"*.md "$INSTALL_CONFIG/templates/" 2>/dev/null || true
fi

# Check if ~/.local/bin is in PATH
if [[ ":$PATH:" != *":$INSTALL_BIN:"* ]]; then
    echo ""
    echo "Note: $INSTALL_BIN is not in your PATH"
    echo "Add this to your shell rc file:"
    echo "  export PATH=\"\$HOME/.local/bin:\$PATH\""
fi

echo "Done!"
echo ""
echo "Installed:"
echo "  $INSTALL_BIN/butternotes"
echo "  $INSTALL_CONFIG/theme.rasi"
echo "  $INSTALL_CONFIG/quick.rasi"
echo ""
echo "Data: $BUTTER_DIR/"
