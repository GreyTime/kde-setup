#!/usr/bin/env bash
# System-Teil von kde-setup (braucht sudo). Vorher lesen.
set -euo pipefail
R="$(cd "$(dirname "$0")" && pwd)"
U="${SUDO_USER:-$(id -nu "${PKEXEC_UID:-0}")}"
[[ $EUID -eq 0 ]] || { echo "Mit sudo oder pkexec starten" >&2; exit 1; }

command -v snapper >/dev/null && snapper create -d "vor kde-setup (Graphit)"

pacman -S --needed --noconfirm tela-circle-icon-theme-grey bibata-cursor-theme otf-geist-mono-nerd

# Login-Theme
install -d /usr/share/sddm/themes/graphit
install -m644 "$R"/sddm/graphit/{Main.qml,Link.qml,metadata.desktop,theme.conf,background.jpg} /usr/share/sddm/themes/graphit/

# Ordner fuer das aktuelle Wallpaper, den der Benutzer ohne sudo beschreiben darf
install -d -m755 -o "$U" -g "$U" /var/lib/sddm-wall
ln -sfn /var/lib/sddm-wall/theme.conf.user /usr/share/sddm/themes/graphit/theme.conf.user

# Theme aktivieren (vorher Sicherung)
CONF=/etc/sddm.conf.d/kde_settings.conf
# Sicherung ausserhalb von sddm.conf.d, sonst liest SDDM sie mit ein
[[ -f "$CONF" ]] && install -d /var/backups && cp -n "$CONF" /var/backups/sddm-kde_settings.conf.bak-kde-setup
if grep -q '^Current=' "$CONF" 2>/dev/null; then
  sed -i 's/^Current=.*/Current=graphit/' "$CONF"
else
  printf '\n[Theme]\nCurrent=graphit\n' >> "$CONF"
fi
echo "System-Teil fertig. Danach als Benutzer: paru -S --needed darkly otf-geist"
