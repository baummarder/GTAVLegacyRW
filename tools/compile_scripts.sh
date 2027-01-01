#!/usr/bin/env bash
#
# Compile the project's small replacement scripts with the open-source
# GTA3script compiler (gta3sc), targeting GTA San Andreas.
#
# The resulting .SCM files are committed next to their .sc sources, so a
# normal ISO build does NOT require this tool or a compiler. Run this only
# after editing a .sc source.
#
# Usage:
#   tools/compile_scripts.sh
#
# Environment:
#   GTA3SC   Path to an existing gta3sc binary. If unset, the script builds
#            gta3sc from source into a local cache directory.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SCRIPT_DIR_GAME="$ROOT/src/data/SCRIPT"

GTA3SC="${GTA3SC:-}"

if [ -z "$GTA3SC" ]; then
    if command -v gta3sc >/dev/null 2>&1; then
        GTA3SC="$(command -v gta3sc)"
    else
        CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/gtavlegacy-gta3sc"
        SRC="$CACHE/gta3sc"
        BUILD="$SRC/build"
        if [ ! -x "$BUILD/gta3sc" ]; then
            echo "Building gta3sc in $CACHE ..."
            mkdir -p "$CACHE"
            if [ ! -d "$SRC/.git" ]; then
                git clone --depth 1 https://github.com/thelink2012/gta3sc.git "$SRC"
            fi
            mkdir -p "$BUILD"
            (
                cd "$BUILD"
                # Newer CMake removed compatibility with the project's old minimum.
                cmake .. -DCMAKE_BUILD_TYPE=Release -DCMAKE_POLICY_VERSION_MINIMUM=3.5
                cmake --build . --parallel 2
            )
        fi
        GTA3SC="$BUILD/gta3sc"
    fi
fi

echo "Using compiler: $GTA3SC"

# Minimal no-story free-roam entry. Uses standard opcodes only; the
# --guesser flag matches the project's existing GTA3script workflow.
"$GTA3SC" compile "$SCRIPT_DIR_GAME/freeroam.sc" \
    --config=gtasa --guesser \
    -o "$SCRIPT_DIR_GAME/MAIN_FREEROAM.SCM"

echo "Wrote $SCRIPT_DIR_GAME/MAIN_FREEROAM.SCM"
