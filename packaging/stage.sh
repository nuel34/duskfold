#!/bin/bash
# Put Duskfold's files where a package has them. Usage: packaging/stage.sh FOLDER
set -euo pipefail
cd "$(dirname "$(realpath "$0")")/.."
to=$1/usr
install -Dm755 duskfold "$to/bin/duskfold"
install -Dm644 -t "$to/share/duskfold" qml/*.qml
install -Dm644 -t "$to/share/duskfold/fonts" qml/fonts/*
install -Dm644 -t "$to/share/applications" share/*.desktop
install -Dm644 -t "$to/share/icons/hicolor/scalable/apps" share/duskfold.svg
install -Dm644 -t "$to/share/licenses/duskfold" LICENSE qml/fonts/GUST-FONT-LICENSE.txt
