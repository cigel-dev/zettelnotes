#!/bin/bash
# Tests fuer ZettelNotes/ZettelTodo, ohne echte Daten anzufassen.
set -euo pipefail
cd "$(dirname "$0")/.."

bash -n bin/zettelnotes bin/zetteltodo install.sh
echo "Syntax ok"

if command -v shellcheck >/dev/null; then
    shellcheck -S error bin/zettelnotes bin/zetteltodo install.sh
    echo "ShellCheck (error) ok"
else
    echo "ShellCheck nicht installiert, uebersprungen"
fi

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
export BUTTER_DIR="$TMP/org"
export ZETTELTODO_FILE="$TMP/org/todo.org"

bin/zetteltodo add "Testaufgabe" >/dev/null
grep -q '^\* TODO Testaufgabe' "$ZETTELTODO_FILE"
bin/zetteltodo list | grep -q 'Testaufgabe'
bin/zetteltodo done 1 >/dev/null
grep -q '^\* DONE Testaufgabe' "$ZETTELTODO_FILE"
echo "ZettelTodo add/list/done ok"

grep -q 'GNU GENERAL PUBLIC LICENSE' LICENSE
grep -q 'Licensed under GPL-2.0' bin/zettelnotes
grep -q 'Licensed under GPL-2.0' bin/zetteltodo
echo "Lizenz ok"
echo "Alle Tests bestanden."
