#!/usr/bin/env bash
# Check a built GTA V Legacy ISO for the common PS2 distribution targets:
#   * single-layer DVD-R image size (< 4.707.319.808 bytes)
#   * FAT32 USB file-size limit (< 4.294.967.295 bytes) for OPL over USB
#   * OPL-style serial prefix (SLUS_209.46)
#   * MD5 checksum for burn verification
#
# Usage: tools/dvd_ready.sh [path-to.iso]
set -u

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ISO="${1:-}"
if [ -z "$ISO" ]; then
    configured="$(grep -E '^[[:space:]]*output[[:space:]]*=' "$ROOT/config.ini" 2>/dev/null \
        | head -1 | sed -E 's/^[^=]*=[[:space:]]*//; s/[[:space:]]*$//')"
    ISO="$ROOT/${configured:-SLUS_209.46.GTA V Legacy NTSC-U Alpha.iso}"
    [ -f "$ISO" ] || ISO="$(ls -t "$ROOT"/SLUS_209.46*.iso 2>/dev/null | head -1)"
fi

[ -f "$ISO" ] || { echo "ISO not found: $ISO" >&2; exit 2; }

BYTES="$(stat -f%z "$ISO" 2>/dev/null || stat -c%s "$ISO")"
DVD5=4707319808
FAT32=4294967295
NAME="$(basename "$ISO")"

echo "=============================================================="
echo " GTA V Legacy - disc / OPL readiness"
echo "=============================================================="
echo " File : $NAME"
echo " Size : $BYTES bytes  ($(awk "BEGIN{printf \"%.2f GiB / %.2f GB\", $BYTES/1073741824, $BYTES/1000000000}"))"
echo

if [ "$BYTES" -lt "$DVD5" ]; then
    echo " [OK] Fits a single-layer DVD-R (4.7 GB)."
else
    echo " [!!] Larger than DVD5 - needs DVD+R DL / dual layer."
fi

if [ "$BYTES" -lt "$FAT32" ]; then
    echo " [OK] Fits the FAT32 4 GiB file limit for USB OPL."
else
    echo " [!!] Exceeds FAT32 max file size - use exFAT/ext or SMB."
fi

case "$NAME" in
    SLUS_209.46*) echo " [OK] OPL serial prefix SLUS_209.46 present." ;;
    *) echo " [!!] Name should start with SLUS_209.46 for OPL compatibility." ;;
esac

echo
echo " MD5  : $(md5 -q "$ISO" 2>/dev/null || md5sum "$ISO" | awk '{print $1}')"
echo
echo " Burn : write the .iso as an IMAGE (not extracted files) to a"
echo "        DVD-R at 4x and verify the disc. A stock PS2 needs a modchip,"
echo "        FreeDVDBoot or ESR to run burned media."
echo " OPL  : copy the .iso to the DVD/ folder of a FAT32 USB drive or an"
echo "        SMB share, keep the SLUS_209.46.* name, then launch via OPL."
echo "=============================================================="
