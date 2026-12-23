**Français** · [English](#english)

# osd-notify

Petit affichage à l'écran (OSD) pour **Wayland**, écrit en Rust avec `smithay-client-toolkit` et la couche `layer-shell`. Il montre :
- le **volume** (suivi via `pactl`, avec indicateur de sourdine) ;
- des **messages texte** envoyés par un socket Unix : `$XDG_RUNTIME_DIR/osd-notify.sock`.

## Installer
Les fichiers sont sur la [page des versions](https://github.com/ManBoyx/osd-notify/releases), pour Linux 64 bits (Ubuntu 22.04 ou plus récent, ou équivalent).

| Fichier | Pour qui | Comment le lancer |
|---|---|---|
| `osd-notify-0.1.0-linux-x86_64.tar.gz` | Toutes les distributions (Arch, CachyOS, Fedora…) | `tar xf osd-notify-0.1.0-linux-x86_64.tar.gz`, puis `./osd-notify-0.1.0-linux-x86_64/osd-notify &` |
| `osd-notify_0.1.0_amd64.deb` | Debian et Ubuntu | `sudo apt install ./osd-notify_0.1.0_amd64.deb`, puis `osd-notify &` |

Il n'y a ni fenêtre ni icône : le programme attend, et n'affiche quelque chose que quand le volume change ou qu'un message arrive. Pour l'avoir à chaque session, ajoutez-le au démarrage automatique de votre bureau. Un seul exemplaire à la fois. `SHA256SUMS` permet de vérifier les fichiers.

Ce qui manque : GNOME ne gère pas `wlr-layer-shell`, le programme s'y arrête donc avec une erreur. La luminosité n'est suivie que sur les portables à écran Intel (`intel_backlight`). Les fichiers ont été essayés sous Sway, pas sous KDE Plasma ni Hyprland.

## Compiler et lancer
```bash
cargo build --release
./target/release/osd-notify &
echo "Bonjour" | socat - UNIX-CONNECT:$XDG_RUNTIME_DIR/osd-notify.sock
```
Une ligne envoyée sur le socket = un message affiché.

## Prérequis
- Un compositeur Wayland qui gère `wlr-layer-shell` (KDE Plasma, Sway, Hyprland…).
- `pactl` (PulseAudio ou PipeWire-pulse).
- La police Noto Sans (paquet `noto-fonts` sous Arch, `fonts-noto-core` sous Debian et Ubuntu, `google-noto-sans-fonts` sous Fedora). Sans elle, `fc-match` (fontconfig) en propose une autre ; sans aucune police, le programme le dit et s'arrête.

Le socket est accessible en écriture à tous les utilisateurs locaux (`0666`) : n'importe quel utilisateur de la machine peut afficher un message.

## Licence
[MIT](LICENSE).

---

# English

# osd-notify

A small on-screen display (OSD) for **Wayland**, written in Rust with `smithay-client-toolkit` and the `layer-shell` protocol. It shows:
- the **volume** (tracked through `pactl`, with a mute indicator);
- **text messages** sent through a Unix socket: `$XDG_RUNTIME_DIR/osd-notify.sock`.

## Install
The files are on the [releases page](https://github.com/ManBoyx/osd-notify/releases), for 64-bit Linux (Ubuntu 22.04 or newer, or equivalent).

| File | For | How to run it |
|---|---|---|
| `osd-notify-0.1.0-linux-x86_64.tar.gz` | Every distribution (Arch, CachyOS, Fedora…) | `tar xf osd-notify-0.1.0-linux-x86_64.tar.gz`, then `./osd-notify-0.1.0-linux-x86_64/osd-notify &` |
| `osd-notify_0.1.0_amd64.deb` | Debian and Ubuntu | `sudo apt install ./osd-notify_0.1.0_amd64.deb`, then `osd-notify &` |

There is no window and no icon: the program waits, and only shows something when the volume changes or a message arrives. To have it in every session, add it to your desktop's autostart. Run only one at a time. Use `SHA256SUMS` to check the files.

What is missing: GNOME does not support `wlr-layer-shell`, so the program stops there with an error. Brightness is only tracked on laptops with an Intel screen (`intel_backlight`). The files were tried under Sway, not under KDE Plasma or Hyprland. The volume and mute labels are in French.

## Build and run
```bash
cargo build --release
./target/release/osd-notify &
echo "Hello" | socat - UNIX-CONNECT:$XDG_RUNTIME_DIR/osd-notify.sock
```
One line sent to the socket = one message displayed.

## Requirements
- A Wayland compositor that supports `wlr-layer-shell` (KDE Plasma, Sway, Hyprland…).
- `pactl` (PulseAudio or PipeWire-pulse).
- The Noto Sans font (package `noto-fonts` on Arch, `fonts-noto-core` on Debian and Ubuntu, `google-noto-sans-fonts` on Fedora). Without it, `fc-match` (fontconfig) suggests another one; with no font at all, the program says so and stops.

The socket is writable by every local user (`0666`): any user on the machine can display a message.

## License
[MIT](LICENSE).
