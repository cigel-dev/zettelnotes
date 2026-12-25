#!/bin/bash
# ZettelNotes & ZettelTodo installieren
set -euo pipefail
cd "$(dirname "$0")"
install -Dm755 bin/zettelnotes bin/zetteltodo -t "$HOME/.local/bin/"
mkdir -p "$HOME/.config/zettelnotes" "$HOME/.config/zetteltodo"
cp -n config/zettelnotes/*.rasi "$HOME/.config/zettelnotes/" || true
cp -n config/zetteltodo/*.rasi "$HOME/.config/zetteltodo/" || true
echo "Installiert: ~/.local/bin/zettelnotes, ~/.local/bin/zetteltodo"
echo "Themes: ~/.config/zettelnotes/, ~/.config/zetteltodo/ (vorhandene bleiben)"
