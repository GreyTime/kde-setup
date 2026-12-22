"use strict";

// Blur Fade: Minimieren und "Desktop anzeigen" schrumpfen Fenster leicht und blenden sie aus. Wiederherstellen laeuft rueckwaerts.

const blurFade = {
    duration: 150,
    scale: 0.96,

    loadConfig() {
        blurFade.duration = 150;
    },

    // Animationsteile fuer "weg" (forward = true) oder "zurueck".
    // Ein echter Blur braucht mehrere Render-Durchgaenge, die Skript-Effekte nicht koennen;
    // ein Einzel-Shader wirkt fleckig. Deshalb nur kurzes Ausblenden mit leichtem Schrumpfen.
    parts(forward) {
        const a = forward ? 0 : 1;
        const b = forward ? 1 : 0;
        const s = blurFade.scale;
        const d = blurFade.duration;
        return [
            { type: Effect.Opacity, from: 1 - a, to: 1 - b,
              curve: QEasingCurve.OutQuad },
            { type: Effect.Scale, from: { value1: 1 - a * (1 - s), value2: 1 - a * (1 - s) },
                                  to:   { value1: 1 - b * (1 - s), value2: 1 - b * (1 - s) } },
        ];
    },

    stop(w) {
        for (const key of ["blurAway", "blurBack"]) {
            if (w[key]) {
                cancel(w[key]);
                delete w[key];
            }
        }
    },

    away(w, persistent) {
        blurFade.stop(w);
        const spec = {
            window: w,
            duration: blurFade.duration,
            curve: QEasingCurve.OutCubic,
            animations: blurFade.parts(true),
        };
        if (persistent) {
            w.blurAway = set(spec);       // bleibt im Endzustand, solange der Desktop gezeigt wird
        } else {
            spec.keepAlive = false;
            w.blurAway = animate(spec);
        }
    },

    back(w) {
        blurFade.stop(w);
        w.blurBack = animate({
            window: w,
            duration: blurFade.duration,
            curve: QEasingCurve.OutCubic,
            animations: blurFade.parts(false),
        });
    },

    eligible(w) {
        return w && !w.dock && !w.desktopWindow && !w.splash && !w.popupWindow;
    },

    onMinimized(w) {
        if (effects.hasActiveFullScreenEffect || !blurFade.eligible(w)) return;
        blurFade.away(w, false);
    },

    onUnminimized(w) {
        if (effects.hasActiveFullScreenEffect) return;
        blurFade.back(w);
    },

    onShowingDesktop(showing) {
        for (const w of effects.stackingOrder) {
            if (showing) {
                if (w.hiddenByShowDesktop && blurFade.eligible(w)) blurFade.away(w, true);
            } else if (w.blurAway) {
                blurFade.back(w);
            }
        }
    },

    init() {
        blurFade.loadConfig();
        effect.configChanged.connect(blurFade.loadConfig);
        // KWin 6.8: Minimieren meldet jedes Fenster selbst
        const watch = (w) => w.minimizedChanged.connect(() =>
            w.minimized ? blurFade.onMinimized(w) : blurFade.onUnminimized(w));
        effects.windowAdded.connect(watch);
        effects.stackingOrder.forEach(watch);
        effects.showingDesktopChanged.connect(blurFade.onShowingDesktop);
        effect.animationEnded.connect((w) => {
            if (w.blurBack) delete w.blurBack;
        });
    },
};

blurFade.init();
