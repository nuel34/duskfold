#!/bin/bash
# Build packages into dist/. Duskfold has nothing to compile, so one package fits every processor.
# Usage: packaging/build.sh deb | rpm | arch
set -euo pipefail
cd "$(dirname "$(realpath "$0")")/.."
version=$(sed -n 's/^version=//p' duskfold)
summary="Folding clock screensaver"
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
chmod 755 "$work"
mkdir -p dist

case "${1:-}" in
  deb)
    packaging/stage.sh "$work"
    install -Dm644 LICENSE "$work/usr/share/doc/duskfold/copyright"
    mkdir "$work/DEBIAN"
    cat >"$work/DEBIAN/control" <<END
Package: duskfold
Version: $version
Architecture: all
Maintainer: nuel34 <119863605+nuel34@users.noreply.github.com>
Section: x11
Priority: optional
Homepage: https://github.com/nuel34/duskfold
Depends: bash, mawk | gawk, procps, qml-qt6, qml6-module-qtquick, qml6-module-qtquick-window, qml6-module-qtqml-models, qml6-module-qtqml-workerscript
Recommends: qt6-wayland, swayidle, xprintidle
Description: $summary
 Fills the screen with the time, on two glossy black cards that fold when it
 changes. Shows on every display and closes at any key press or mouse movement.
END
    dpkg-deb --root-owner-group --build "$work" "dist/duskfold_${version}_all.deb"
    ;;
  rpm)
    cat >"$work/duskfold.spec" <<END
Name: duskfold
Version: $version
Release: 1
Summary: $summary
License: MIT AND LPPL-1.3c
URL: https://github.com/nuel34/duskfold
BuildArch: noarch
AutoReqProv: no
Requires: bash gawk procps-ng qt6-qtdeclarative-devel
Recommends: qt6-qtwayland swayidle python3 libXScrnSaver
%description
Fills the screen with the time, on two glossy black cards that fold when it
changes. Shows on every display and closes at any key press or mouse movement.
%install
$PWD/packaging/stage.sh %{buildroot}
%files
/usr/bin/duskfold
/usr/share/duskfold
/usr/share/applications/duskfold.desktop
/usr/share/applications/duskfold-settings.desktop
/usr/share/icons/hicolor/scalable/apps/duskfold.svg
/usr/share/licenses/duskfold
END
    rpmbuild -bb --define "_topdir $work/rpm" --define "_rpmdir $work/out" "$work/duskfold.spec"
    cp "$work"/out/noarch/*.rpm dist/
    ;;
  arch)
    sed "s/@VERSION@/$version/" packaging/arch/PKGBUILD >"$work/PKGBUILD"
    (cd "$work" && DUSKFOLD_SOURCE=$OLDPWD PKGDEST=$work PKGEXT=.pkg.tar.zst makepkg --nodeps)
    cp "$work"/*.pkg.tar.zst dist/
    ;;
  *) echo "Usage: packaging/build.sh deb | rpm | arch" >&2; exit 1 ;;
esac
