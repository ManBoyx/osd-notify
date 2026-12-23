#!/bin/bash
# Lance les paquets dans un vrai compositeur Wayland (sway, sans écran) avec un vrai serveur de son (sortie factice),
# et vérifie sur des captures que l'affichage apparaît puis disparaît.
# Usage : paquet/essai-linux.sh <version> <paquets> <captures>
set -euo pipefail
version=$1; paquets=$(realpath "$2"); mkdir -p "$3"; essais=$(realpath "$3")
nom="osd-notify-$version-linux-x86_64"
unset DISPLAY WAYLAND_DISPLAY
XDG_RUNTIME_DIR=$(mktemp -d); chmod 700 "$XDG_RUNTIME_DIR"; export XDG_RUNTIME_DIR
trap 'kill $(jobs -p) 2>/dev/null || true; pulseaudio --kill 2>/dev/null || true' EXIT

echo 'output * resolution 1280x720 bg #204060 solid_color' > "$XDG_RUNTIME_DIR/sway.conf"
WLR_BACKENDS=headless WLR_LIBINPUT_NO_DEVICES=1 WLR_RENDERER=pixman \
  sway -c "$XDG_RUNTIME_DIR/sway.conf" > "$essais/sway.txt" 2>&1 &
for _ in $(seq 50); do ls "$XDG_RUNTIME_DIR"/wayland-? >/dev/null 2>&1 && break; sleep 0.2; done
WAYLAND_DISPLAY=$(basename "$(ls -d "$XDG_RUNTIME_DIR"/wayland-? | head -1)"); export WAYLAND_DISPLAY
pulseaudio --start --exit-idle-time=-1 -n -L "module-null-sink sink_name=essai" -L module-native-protocol-unix
pactl set-default-sink essai; pactl set-sink-volume essai 70%
sleep 2

# clarte : pixel le plus clair (0 à 100) à l'endroit de l'affichage, en haut à droite. Le fond de l'écran vaut environ 38.
clarte() {
  grim "$essais/$1.png"
  convert "$essais/$1.png" -crop 300x64+968+12 +repage -colorspace Gray -format '%[fx:int(100*maxima)]' info:
}
visible() { local c; c=$(clarte "$1"); echo "       clarté $c ($1)"; [ "$c" -gt 80 ] || { echo "Rien ne s'affiche"; exit 1; }; }
invisible() { local c; c=$(clarte "$1"); echo "       clarté $c ($1)"; [ "$c" -lt 60 ] || { echo "L'affichage reste à l'écran"; exit 1; }; }

essaie() {
  local quoi=$1 programme=$2 pid
  echo "--- $quoi"
  "$programme" > "$essais/$quoi-journal.txt" 2>&1 &
  pid=$!
  sleep 2
  invisible "$quoi-1-avant"
  echo "Bonjour, été à Noël" | socat - "UNIX-CONNECT:$XDG_RUNTIME_DIR/osd-notify.sock"
  sleep 0.7; visible "$quoi-2-message"
  sleep 2; invisible "$quoi-3-message-parti"
  pactl set-sink-volume essai 40%
  sleep 0.7; visible "$quoi-4-volume"
  sleep 2
  pactl set-sink-mute essai 1
  sleep 0.7; visible "$quoi-5-son-coupe"
  sleep 2; invisible "$quoi-6-fin"
  pactl set-sink-mute essai 0; pactl set-sink-volume essai 70%
  sleep 2
  kill -0 "$pid" || { echo "Le programme s'est arrêté"; cat "$essais/$quoi-journal.txt"; exit 1; }
  kill "$pid"; wait "$pid" || true
  test ! -s "$essais/$quoi-journal.txt" || { echo "Messages inattendus :"; cat "$essais/$quoi-journal.txt"; exit 1; }
}

sudo apt-get install -y --no-install-recommends fonts-noto-core "$paquets/osd-notify_${version}_amd64.deb"
ldd /usr/bin/osd-notify
essaie deb /usr/bin/osd-notify
sudo apt-get remove -y osd-notify
test ! -e /usr/bin/osd-notify

# L'archive, sans la police Noto : fontconfig doit en proposer une autre.
sudo apt-get remove -y fonts-noto-core
test ! -e /usr/share/fonts/truetype/noto/NotoSans-Bold.ttf
echo "Police proposée : $(fc-match -f '%{file}' 'Noto Sans:bold:scalable=true')"
tar -C "$XDG_RUNTIME_DIR" -xzf "$paquets/$nom.tar.gz"
essaie archive "$XDG_RUNTIME_DIR/$nom/osd-notify"

echo "--- sans aucune police"
code=0; PATH=/inexistant "$XDG_RUNTIME_DIR/$nom/osd-notify" 2> "$essais/sans-police.txt" || code=$?
cat "$essais/sans-police.txt"
[ "$code" = 1 ] && grep -q "aucune police trouvée" "$essais/sans-police.txt"
echo "Essai Linux réussi"
