# Graphit Design Guide

Rules for small desktop tools on this system: KDE customizations, plasmoids, KWin effects and scripts, login and boot screens, kitty and TUI output, small Qt/QML/GTK utilities. These rules do not apply to large applications that bring their own design.

Goal: graphite and glass, subtle like macOS, calm and minimal. Every tool should look like part of the system, not a separate theme.

## Principles

1. **Follow the system, don't copy it.** Read colours, fonts and the accent at runtime (KColorScheme, Kirigami.Theme, `kdeglobals`). Hard-code values only where there is no system access (SDDM, Plymouth, HTML). In that case `theme-sync` must update them.
2. **The accent changes every day.** It comes from the wallpaper (`theme-sync`). Never hard-code an accent colour. Use it sparingly: for one primary action, the focus, the selection, the active state and the close button.
3. **Neutral greys, no tint.** Surfaces are graphite, not blue-grey and not brown.
4. **Glass with restraint.** Translucency plus blur only for surfaces that float (panels, popups, cards, terminal). Content (text, lists) must stay readable: minimum opacity 70 %.
5. **Leave things out.** No borders when spacing already separates elements. No shadows inside a window. No gradients except for an image fade. Never more than one decorative element.
6. **Respect the keyboard.** Everything must be reachable without a mouse. Esc closes. Shortcuts follow KDE defaults.

## Colours (dark)

| Token | Value | Use |
|---|---|---|
| bg-deep | `#151619` (21,22,25) | Views, lists, editor areas |
| bg | `#1c1d21` (28,29,33) | Window, title bar |
| bg-raised | `#26272b` (38,39,43) | Buttons, header, tooltip, card |
| bg-alt | `#191a1d` (25,26,29) | Alternating rows |
| fg | `#ececee` (236,236,238) | Text |
| fg-dim | `#96979c` (150,151,156) | Secondary text, inactive items |
| line | fg at 8–12 % opacity | Divider lines, only where needed |
| accent | from `kdeglobals` `AccentColor` | See principle 2 |
| negative | `#da4453` | Errors, destructive actions |
| neutral | `#f67400` | Warnings |
| positive | `#27ae60` | Success |

Terminal palette: `kitty/graphit.conf` (bg `#18191c`, fg `#e4e4e7`). Use the accent colour through ANSI blue (`color4`), which `theme-sync` sets to the accent. TUI tools therefore use `blue` as the accent, not a fixed hex code.

The accent normalisation in `theme-sync` keeps the accent at lightness 0.62 and saturation 0.45–0.72. Text on top of the accent is `#151619`, not white.

## Typography

- UI: **Geist**. Body text 10 pt, small 8 pt, headings Medium (500) at 12–14 pt. Big display text (clock) ExtraLight.
- Monospace: **GeistMono Nerd Font**, 10 pt (11.5 in kitty). Use Nerd Font icons only in the terminal.
- At most two sizes and two weights per view. Sentence case, no ALL CAPS except short labels.

## Shape and spacing

- Spacing grid of 4 px. Standard gaps 8 / 12 / 16 px, window padding 10 px (same as the tiling gap).
- Corner radii: window 12 px, controls 10 px, small elements 6 px, pills and avatars fully round.
- Opacity: window and title bar 84 %, sidebar 70 %, menu and popup 82 %, card on an image about 55 % with blur.
- Panel 44 px high, floating.
- Icons: Tela Circle Grey (system), otherwise monochrome symbolic icons in fg or fg-dim. Never use more than one coloured icon per view.
- Cursor: Bibata Modern Ice.

## Window buttons and controls

- Window buttons: three small grey circles on the right (minimise, maximise, close). Only close uses the accent.
- One primary button per view in the accent colour. All other buttons are bg-raised, or text only.
- Input fields: bg-deep, radius 10 px, accent outline on focus, no outline otherwise.
- The selection is the accent at about 25–35 % opacity, not fully solid.

## Motion

- Short and calm: 150–250 ms, curve OutCubic or OutQuad. Nothing bounces and nothing overshoots.
- Respect the KDE `AnimationDurationFactor`, but make sure the effect stays visible at 0.5 (fixed minimum duration).
- Opacity plus slight scaling instead of flying or wobbling (see `kwin/blurfade`). No blur shader in scripted effects: it can only do a single pass, which looks blotchy and loses the rounded corners.
- Never animate anything longer than 300 ms or anything that blocks input.

## Implementation by type

| Type | How it follows the system |
|---|---|
| Qt Widgets | Darkly plus Graphit colour scheme, use `QPalette`/KColorScheme, no style sheets with fixed colours |
| QML / Plasmoid | `Kirigami.Theme` and `PlasmaCore` colours, `Kirigami.Units` for spacing and durations |
| GTK | Breeze-GTK follows the KDE colours automatically. Don't use your own CSS |
| KWin effect | Read `animationTime()`, fixed minimum duration, fragment shader `#version 140` |
| SDDM / Plymouth / HTML | Fixed values from this table. Read the accent from `theme.conf.user` or set it with `theme-sync` |
| Terminal / TUI | Use ANSI colours only (accent = blue), no truecolour hex codes |
| Notifications | Use the system notification (`notify-send`/KNotification), not your own pop-up |

## Checklist before finishing

- Does it look right with a different wallpaper or accent? (run `theme-sync <other image>`)
- Is text readable on the glass at every opacity?
- Is the accent used at most once or twice per view?
- Do the font, radii and spacing match this guide?
- Does it work with the keyboard alone, and does Esc close it?
