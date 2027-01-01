#!/usr/bin/env bash
# Launch the built GTA V Legacy ISO in PCSX2 (GUI by default).
#
# Usage:
#   tools/play.sh                 # launch the ISO from config.ini / repo root
#   tools/play.sh --nogui         # headless run (logs to stdout via PCSX2)
#   PCSX2_APP=/path/to/PCSX2 tools/play.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

ISO=""
PASS_ARGS=()
for arg in "$@"; do
    case "$arg" in
        -*) PASS_ARGS+=("$arg") ;;
        *)  [ -z "$ISO" ] && ISO="$arg" ;;
    esac
done

if [ -z "$ISO" ]; then
    configured="$(grep -E '^[[:space:]]*output[[:space:]]*=' "$ROOT/config.ini" 2>/dev/null \
        | head -1 | sed -E 's/^[^=]*=[[:space:]]*//; s/[[:space:]]*$//')"
    ISO="$ROOT/${configured:-SLUS_209.46.GTA V Legacy NTSC-U Alpha.iso}"
    [ -f "$ISO" ] || ISO="$(ls -t "$ROOT"/SLUS_209.46*.iso 2>/dev/null | head -1)"
fi
[ -f "$ISO" ] || { echo "ISO not found. Build it first: python3 build.py --iso <stock.iso>" >&2; exit 2; }

BIN="${PCSX2_APP:-}"
if [ -z "$BIN" ] || [ ! -x "$BIN" ]; then
    for candidate in \
        "$HOME/Downloads/PCSX2-v2.8.2.app/Contents/MacOS/PCSX2" \
        "$HOME"/Downloads/PCSX2*.app/Contents/MacOS/PCSX2 \
        /Applications/PCSX2.app/Contents/MacOS/PCSX2; do
        [ -x "$candidate" ] && BIN="$candidate" && break
    done
fi
[ -n "$BIN" ] && [ -x "$BIN" ] || { echo "PCSX2 not found. Set PCSX2_APP=/path/to/PCSX2" >&2; exit 2; }

echo "Launching: $ISO"
# Bash 3.2 (macOS) safe expansion for a possibly empty array.
exec "$BIN" ${PASS_ARGS[@]+"${PASS_ARGS[@]}"} "$ISO"
