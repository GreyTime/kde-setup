#!/usr/bin/env bash
# Benutzer-Teil von kde-setup einrichten (kein sudo). Mehrfach ausfuehrbar.
set -euo pipefail
R="$(cd "$(dirname "$0")" && pwd)"
C="${XDG_CONFIG_HOME:-$HOME/.config}"
mkdir -p "$HOME/.local/bin" "$HOME/.local/share/color-schemes" "$C/kitty" "$C/fastfetch"

ln -sf "$R/bin/theme-sync" "$HOME/.local/bin/theme-sync"
ln -sf "$R/bin/ff" "$HOME/.local/bin/ff"

# Farbschema
cp "$R/kde/Graphit.colors" "$HOME/.local/share/color-schemes/"
plasma-apply-colorscheme Graphit >/dev/null || true

# kitty: eigenes Theme ans Ende der bestehenden Config haengen
cp "$R/kitty/graphit.conf" "$C/kitty/graphit.conf"
touch "$C/kitty/accent.conf"
grep -q '^include graphit.conf' "$C/kitty/kitty.conf" 2>/dev/null || \
  printf '\n# kde-setup\ninclude graphit.conf\ninclude accent.conf\n' >> "$C/kitty/kitty.conf"

# Starship und fastfetch nur anlegen, wenn noch nicht vorhanden
[[ -e "$C/starship.toml" ]] || cp "$R/starship/starship.toml" "$C/starship.toml"
[[ -e "$C/fastfetch/config.jsonc" ]] || cp "$R/fastfetch/config.jsonc" "$C/fastfetch/config.jsonc"

# KWin: Kachel-Luecken 10 px, KRunner mittig
for g in $(grep -oE '^\[Tiling\]\[[^]]+\](\[[^]]+\])?' "$C/kwinrc" | sort -u); do
  IFS=']' read -ra parts <<< "${g//[/}"
  args=(); for p in "${parts[@]}"; do [[ -n "$p" ]] && args+=(--group "$p"); done
  kwriteconfig6 --file kwinrc "${args[@]}" --key padding 10
done
# Keine Minimier-Animation (Magic Lamp und Fenster beiseite aus)
kwriteconfig6 --file kwinrc --group Plugins --key magiclampEnabled false
kwriteconfig6 --file kwinrc --group Plugins --key windowapertureEnabled false
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSize None
kwriteconfig6 --file kwinrc --group Effect-blur --key BlurStrength 15
kwriteconfig6 --file kwinrc --group Effect-blur --key NoiseStrength 0
kwriteconfig6 --file krunnerrc --group General --key FreeFloating true
qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true

# Panels: schwebend, 44 px, durchscheinend. Nicht per evaluateScript (plasmashell 6.8 stuerzt dabei ab),
# sondern bei gestopptem plasmashell in plasmashellrc schreiben.
systemctl --user stop plasma-plasmashell.service
for p in $(grep -oE '^\[PlasmaViews\]\[Panel [0-9]+\]$' "$C/plasmashellrc" | grep -oE '[0-9]+'); do
  kwriteconfig6 --file plasmashellrc --group PlasmaViews --group "Panel $p" --key floating 1
  kwriteconfig6 --file plasmashellrc --group PlasmaViews --group "Panel $p" --key panelOpacity 2
  kwriteconfig6 --file plasmashellrc --group PlasmaViews --group "Panel $p" --group Defaults --key thickness 44
done
systemctl --user start plasma-plasmashell.service
sleep 5

theme-sync >/dev/null
echo "Benutzer-Teil fertig."

# Plasma-Stil graphit (Darkly-Basis, ruhige Fensteranzeige im Panel)
mkdir -p "$HOME/.local/share/plasma/desktoptheme"
ln -sfn "$R/plasma/graphit" "$HOME/.local/share/plasma/desktoptheme/graphit"
plasma-apply-desktoptheme graphit || true
