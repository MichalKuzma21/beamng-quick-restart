#!/usr/bin/env bash
# Package the mod for the BeamNG repository.
#  - zip root = top-level folders (lua/, scripts/), as BeamNG requires
#  - unique file name WITHOUT a version number; it must never change between updates
#  - no readme/licence inside the zip (the repository overview is the description)
set -euo pipefail
cd "$(dirname "$0")"
NAME=quick_restart_mk
mkdir -p dist
rm -f "dist/$NAME.zip"
(cd quick_restart && zip -qrX "../dist/$NAME.zip" lua scripts)
echo "dist/$NAME.zip"
unzip -l "dist/$NAME.zip"
