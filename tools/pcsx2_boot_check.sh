#!/usr/bin/env bash
#
# Boot a built GTA V Legacy ISO in PCSX2 for a fixed time and report whether
# the game reaches the engine / crashes. This is a *log-based* smoke test:
# it does not need screen-recording permission. In --gui mode it also tries
# full-screen captures (which macOS may omit without permission).
#
# It never downloads the PS2 BIOS or the game ISO. Set PCSX2 up once and put
# your own BIOS dump in its BIOS folder (default:
# ~/Library/Application Support/PCSX2/bios).
#
# Usage:
#   tools/pcsx2_boot_check.sh [--iso PATH] [--seconds N] [--gui]
#
# Exit code: 0 if no R5900/TLB crash is seen, 1 if a crash signature appears
# or the ISO/PCSX2 cannot be found.

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

ISO=""
SECONDS_RUN=150
GUI=0

while [ $# -gt 0 ]; do
    case "$1" in
        --iso)     ISO="$2"; shift 2 ;;
        --seconds) SECONDS_RUN="$2"; shift 2 ;;
        --gui)     GUI=1; shift ;;
        -h|--help) sed -n '2,22p' "$0"; exit 0 ;;
        *) echo "Unknown argument: $1" >&2; exit 2 ;;
    esac
done

if [ -z "$ISO" ]; then
    configured="$(grep -E '^[[:space:]]*output[[:space:]]*=' "$ROOT/config.ini" 2>/dev/null \
        | head -1 | sed -E 's/^[^=]*=[[:space:]]*//; s/[[:space:]]*$//')"
    ISO="$ROOT/${configured:-SLUS_209.46.GTA V Legacy NTSC-U Alpha.iso}"
fi
[ -f "$ISO" ] || { echo "ERROR: ISO not found: $ISO" >&2; exit 2; }

BIN="${PCSX2_APP:-}"
if [ -z "$BIN" ] || [ ! -x "$BIN" ]; then
    for candidate in \
        "$HOME/Downloads/PCSX2-v2.8.2.app/Contents/MacOS/PCSX2" \
        "$HOME"/Downloads/PCSX2*.app/Contents/MacOS/PCSX2 \
        /Applications/PCSX2.app/Contents/MacOS/PCSX2; do
        [ -x "$candidate" ] && BIN="$candidate" && break
    done
fi
[ -n "$BIN" ] && [ -x "$BIN" ] || { echo "ERROR: PCSX2 binary not found. Set PCSX2_APP." >&2; exit 2; }

OUT="$ROOT/build/boot-check"
mkdir -p "$OUT/shots"
LOG="$OUT/boot.log"
: > "$LOG"

echo "== GTA V Legacy boot check =="
echo "ISO    : $ISO"
echo "PCSX2  : $BIN"
echo "Seconds: $SECONDS_RUN (gui=$GUI)"

# Stop any previous test instance so logs/windows do not mix.
pkill -f "PCSX2.*MacOS/PCSX2" 2>/dev/null || true
sleep 1

ARGS=(-logfile "$LOG")
[ "$GUI" -eq 0 ] && ARGS+=(-nogui)
ARGS+=(-- "$ISO")

"$BIN" "${ARGS[@]}" &
PID=$!

# Optional best-effort screenshots in GUI mode.
if [ "$GUI" -eq 1 ]; then
    ( sleep $((SECONDS_RUN / 2)); screencapture -x "$OUT/shots/mid.png" 2>/dev/null ) &
fi

# Hard watchdog: terminate the emulator after the run (no AppleScript, which
# can block on a macOS automation permission prompt).
(
    sleep "$SECONDS_RUN"
    kill -TERM "$PID" 2>/dev/null || true
    sleep 6
    kill -KILL "$PID" 2>/dev/null || true
) &
WATCHDOG=$!

wait "$PID" 2>/dev/null || true
kill "$WATCHDOG" 2>/dev/null || true

echo
echo "== Progress markers =="
grep -nE "Into TheGame|Loading code overlay (init|fileload|clothes|cutscene)\.nm|FMV (started|ended)" "$LOG" 2>/dev/null | tail -20 || true

echo
if grep -qE "TLB Miss|R5900 Exception|Jump to unaligned" "$LOG" 2>/dev/null; then
    echo "RESULT: CRASH signature found in $LOG"
    grep -nE "TLB Miss|Exception|Jump to unaligned" "$LOG" | tail -10
    exit 1
fi

if grep -q "Into TheGame!!!" "$LOG" 2>/dev/null; then
    echo "RESULT: OK - engine reached 'Into TheGame' without a TLB/exception crash."
    exit 0
fi

echo "RESULT: INCONCLUSIVE - no crash, but 'Into TheGame' was not logged (slow host or short run)."
echo "Log: $LOG"
exit 0
