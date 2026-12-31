#!/bin/sh
# zu weite Spruenge in einer Quelldatei auf jeq/jne/... umstellen: tools/lb.sh datei.s
cd "$(dirname "$0")/.."
for i in 1 2 3 4; do ca65 -I kernel -I "$(dirname "$1")" --bin-include-dir kernel --bin-include-dir "$(dirname "$1")" -o /dev/null "$1" 2>&1 | grep "Range error" | grep "$(basename "$1")(" | sed -E 's/.*\(([0-9]+)\).*/\1/' | while read n; do sed -i -E "${n}s/\bb(eq|ne|cc|cs|mi|pl)\b/j\1/" "$1"; done; done
