"use strict";
// Animate the 28px resize that happens when the top bar slides in or out.
const BAR = 28;

function glide(window, old) {
    const now = window.geometry;
    if (!window.visible || !window.normalWindow || window.move || window.resize) return;
    const top = now.y - old.y;
    // only our case: top edge moved by up to the bar height, sides unchanged
    if (top === 0 || Math.abs(top) > BAR || now.x !== old.x || now.width !== old.width) return;
    if (window.glideAnimation) cancel(window.glideAnimation);
    window.glideAnimation = animate({
        window: window,
        duration: animationTime(500),
        curve: QEasingCurve.OutCubic,
        animations: [{
            type: Effect.Size,
            from: { value1: old.width, value2: old.height },
            to: { value1: now.width, value2: now.height }
        }, {
            type: Effect.Translation,
            from: { value1: 0, value2: old.y - now.y - (now.height - old.height) / 2 },
            to: { value1: 0, value2: 0 }
        }]
    });
}
function manage(window) { window.windowFrameGeometryChanged.connect(glide); }

effects.windowAdded.connect(manage);
effects.stackingOrder.forEach(manage);
