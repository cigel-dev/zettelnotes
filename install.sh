#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_BIN="${HOME}/.local/bin"
INSTALL_CONFIG="${HOME}/.config/zettelnotes"
ORG_DIR="${ZETTELNOTES_ORG_DIR:-${HOME}/org}"

mkdir -p "$INSTALL_BIN" "$INSTALL_CONFIG" "$ORG_DIR" "$ORG_DIR/projects" "$ORG_DIR/denote"
cp "$SCRIPT_DIR/bin/zettelnotes" "$INSTALL_BIN/zettelnotes"
chmod +x "$INSTALL_BIN/zettelnotes"
cp "$SCRIPT_DIR/config/theme.rasi" "$INSTALL_CONFIG/theme.rasi"
cp "$SCRIPT_DIR/config/quick.rasi" "$INSTALL_CONFIG/quick.rasi"

echo "✓ zettelnotes installiert nach $INSTALL_BIN/zettelnotes"
