#!/usr/bin/env bash
# Launch the built GTA V Legacy ISO in PCSX2 (GUI by default).
# Cross-platform: macOS .app, Linux PATH/AppImage and Flatpak.
#
# Usage:
#   tools/play.sh [--nogui] [optional-path-to.iso]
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
    [ -f "$ISO" ] || ISO="$(ls -t "$ROOT"/SLUS_209.46*.iso 2>/dev/null | head -1 || true)"
fi
[ -f "$ISO" ] || { echo "ISO not found. Build it first: python3 build.py --iso <stock.iso>" >&2; exit 2; }

# Resolve how to launch PCSX2 into a LAUNCH array.
LAUNCH=()

if [ -n "${PCSX2_APP:-}" ] && [ -x "$PCSX2_APP" ]; then
    LAUNCH=("$PCSX2_APP")
fi

if [ "${#LAUNCH[@]}" -eq 0 ]; then
    for name in pcsx2-qt pcsx2 PCSX2 pcsx2-qt6; do
        if command -v "$name" >/dev/null 2>&1; then
            LAUNCH=("$(command -v "$name")")
            break
        fi
    done
fi

if [ "${#LAUNCH[@]}" -eq 0 ]; then
    for candidate in \
        "$HOME"/Downloads/PCSX2*.AppImage \
        "$HOME/Downloads/PCSX2-v2.8.2.app/Contents/MacOS/PCSX2" \
        "$HOME"/Downloads/PCSX2*.app/Contents/MacOS/PCSX2 \
        /Applications/PCSX2.app/Contents/MacOS/PCSX2 \
        /usr/bin/pcsx2-qt /usr/bin/PCSX2 /usr/games/pcsx2-qt \
        /usr/local/bin/pcsx2-qt /opt/PCSX2/pcsx2-qt; do
        if [ -x "$candidate" ]; then
            LAUNCH=("$candidate")
            break
        fi
    done
fi

# Flatpak fallback (launch prefix differs from a plain executable path).
if [ "${#LAUNCH[@]}" -eq 0 ] && command -v flatpak >/dev/null 2>&1 \
   && flatpak info net.pcsx2.PCSX2 >/dev/null 2>&1; then
    LAUNCH=(flatpak run net.pcsx2.PCSX2)
fi

[ "${#LAUNCH[@]}" -gt 0 ] || {
    echo "PCSX2 not found. Install it (pcsx2-qt / flatpak net.pcsx2.PCSX2)," >&2
    echo "or set PCSX2_APP=/path/to/PCSX2." >&2
    exit 2
}

echo "Launching: $ISO"
# Bash 3.2 (macOS) safe expansion for a possibly empty PASS_ARGS array.
exec "${LAUNCH[@]}" ${PASS_ARGS[@]+"${PASS_ARGS[@]}"} "$ISO"
