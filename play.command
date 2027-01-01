#!/bin/bash
# macOS double-click launcher for GTA V Legacy (PS2).
# Resolves its own folder so it works from Finder / Dock / Desktop alias.
cd "$(dirname "$0")" || exit 1
exec ./tools/play.sh "$@"
