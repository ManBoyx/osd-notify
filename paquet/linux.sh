#!/bin/bash
# Archive et .deb à partir de target/release/osd-notify. Usage : paquet/linux.sh <version> <sortie>
set -euo pipefail
version=$1; mkdir -p "$2"; sortie=$(realpath "$2")
cd "$(dirname "$0")/.."
travail=$(mktemp -d); trap 'rm -rf "$travail"' EXIT

nom="osd-notify-$version-linux-x86_64"
install -Dm755 target/release/osd-notify "$travail/$nom/osd-notify"
install -m644 README.md LICENSE "$travail/$nom/"
tar -C "$travail" --owner=0 --group=0 --numeric-owner -czf "$sortie/$nom.tar.gz" "$nom"

install -Dm755 target/release/osd-notify "$travail/deb/usr/bin/osd-notify"
install -Dm644 README.md "$travail/deb/usr/share/doc/osd-notify/README.md"
install -Dm644 LICENSE "$travail/deb/usr/share/doc/osd-notify/copyright"
mkdir "$travail/deb/DEBIAN"
cat > "$travail/deb/DEBIAN/control" <<CONTROLE
Package: osd-notify
Version: $version
Architecture: amd64
Maintainer: ManBoyx <ManBoyx@users.noreply.github.com>
Section: utils
Priority: optional
Installed-Size: $(du -sk "$travail/deb/usr" | cut -f1)
Depends: libc6 (>= 2.35), libgcc-s1, pulseaudio-utils, fonts-noto-core | fontconfig
Recommends: fonts-noto-core
Suggests: socat
Homepage: https://github.com/ManBoyx/osd-notify
Description: Affichage du volume et de messages à l'écran, pour Wayland
 Montre le volume quand il change, et les lignes de texte reçues par un
 socket. Demande un bureau qui gère wlr-layer-shell : KDE Plasma, Sway,
 Hyprland. GNOME ne le gère pas.
CONTROLE
# gzip : lisible par les anciennes versions de dpkg.
dpkg-deb --root-owner-group -Zgzip --build "$travail/deb" "$sortie/osd-notify_${version}_amd64.deb"
