# kde-setup

Ein ruhiger, moderner Look für KDE Plasma 6 auf CachyOS: Graphit-Grau mit dezentem Glas, und eine Akzentfarbe, die sich bei jedem Wallpaper-Wechsel anpasst.

## Was drin ist

| Teil | Inhalt |
|---|---|
| `kde/Graphit.colors` | Neutrales dunkles Farbschema (aus Breeze Dark abgeleitet, ohne Blaustich) |
| `kde/darklyrc` | [Darkly](https://github.com/Bali10050/Darkly) als App-Stil mit leicht transparenten Menüs, Leisten und Dolphin-Seitenleiste |
| `kde/klassyrc` | [Klassy](https://github.com/paulmcauley/klassy)-Fensterrahmen: drei kleine Kreise rechts, Schließen in der Akzentfarbe |
| `kitty/graphit.conf` | kitty-Theme, 84 % Deckkraft mit Blur, Geist Mono |
| `starship/starship.toml` | Schlanker Prompt in der Akzentfarbe |
| `fastfetch/config.jsonc`, `bin/ff` | fastfetch mit Bild-Logo in kitty |
| `plymouth/graphit` | Boot-Screen: Graphit-Verlauf, drehender Ring; ein eigenes `logo.png` im Theme-Ordner erscheint mittig darüber |
| `kwin/blurfade` | Eigener KWin-Effekt: Minimieren und Desktop anzeigen (Meta+D) zeichnen Fenster weich, schrumpfen sie leicht und blenden sie aus |
| `sddm/graphit` | Login-Theme: aktuelles Wallpaper, große Uhr links, Glas-Karte rechts |
| `bin/theme-sync` | Holt die Akzentfarbe aus einem Bild und setzt sie für Plasma, kitty, Starship, Sperrbildschirm und Login |

Dazu Icons Tela Circle Grey, Cursor Bibata Modern Ice und die Schrift Geist.

## Einrichten

```sh
# 1. System (Snapshot, Pakete, Login-Theme). Vorher lesen.
sudo ./system-setup.sh
paru -S --needed darkly otf-geist

# 2. Benutzer-Teil (startet plasmashell einmal neu)
./install.sh
```

Danach in den Systemeinstellungen den App-Stil Darkly, die Fensterdeko Klassy, die Icons, den Cursor und die Schrift wählen, oder die Werte aus `kde/` übernehmen.

## Boot-Screen

```sh
sudo install -Dm644 plymouth/graphit/* -t /usr/share/plymouth/themes/graphit/
sudo install -m644 mein-logo.png /usr/share/plymouth/themes/graphit/logo.png   # optional
sudo plymouth-set-default-theme -R graphit
```

Der KDE-Splash nach dem Login ist aus (`ksplashrc`: `Engine=none`), der Desktop kommt direkt.

## Akzent folgt dem Wallpaper

Nach jedem Wallpaper-Wechsel aufrufen:

```sh
theme-sync /pfad/zum/bild.jpg
```

Ohne Argument nimmt es das aktuelle Wallpaper von Bildschirm 0. Das Login-Theme liest Bild und Farbe aus `/var/lib/sddm-wall/`. Der Ordner gehört dem Benutzer, im Alltag braucht es also kein sudo.

## fastfetch-Logo

`ff` zeigt `~/.config/fastfetch/logo.png`, wenn die Datei da ist. Sonst nimmt es ein zufälliges Bild aus `$FF_IMAGES` (Standard `~/Pictures/fastfetch`). Ohne kitty kommt das ASCII-Logo.

## Hinweise

- Panel-Eigenschaften nicht per `evaluateScript` setzen: Unter Plasma 6.8 stürzt plasmashell dabei ab. `install.sh` schreibt deshalb bei gestopptem plasmashell in `plasmashellrc`.
- Getestet auf CachyOS mit Plasma 6.8.4, Darkly 0.6.1, Klassy 6.7.4.

## Lizenz

GPL-3.0-or-later.

Design-Regeln für eigene kleine Desktop-Tools: [DESIGN.md](DESIGN.md).
