// Reveal the auto-hidden top bar at the top edge and move windows out of its way.
const BAR = 28;
let shown = false;
let saved = [];   // floating windows we moved: {win, before, after}
function rect(x, y, width, height) { return { x: x, y: y, width: width, height: height }; }

function setBar(mode) {
    callDBus("org.kde.plasmashell", "/PlasmaShell", "org.kde.PlasmaShell", "evaluateScript",
        "panels().filter(p => p.location == 'top').forEach(p => p.hiding = '" + mode + "')");
}
function screenTop() { return workspace.screens[0].geometry; }
function same(a, b) {
    return Math.abs(a.x - b.x) < 2 && Math.abs(a.y - b.y) < 2 &&
           Math.abs(a.width - b.width) < 2 && Math.abs(a.height - b.height) < 2;
}
function menuOpen() {
    const s = screenTop();
    return workspace.windowList().some(w =>
        (w.popupWindow || w.appletPopup || w.popupMenu || w.dropdownMenu) && !w.tooltip &&
        w.frameGeometry.y >= s.y && w.frameGeometry.y <= s.y + BAR + 12);
}
function fullscreenActive() {
    return workspace.activeWindow && workspace.activeWindow.fullScreen;
}

function push() {
    const limit = screenTop().y + BAR;
    workspace.windowList().forEach(w => {
        if (!w.normalWindow || w.minimized || w.fullScreen || w.move || w.resize || w.tile) return;
        const g = w.frameGeometry;
        if (g.y >= limit) return;
        // maximized windows follow the reserved space by themselves
        const area = workspace.clientArea(KWin.MaximizeArea, w);
        if (w.maximizeMode === 3 || (g.width >= area.width && g.height >= area.height - BAR)) return;
        const before = rect(g.x, g.y, g.width, g.height);
        const height = Math.min(g.height, g.y + g.height - limit);
        if (height < 100) return;
        w.frameGeometry = rect(g.x, limit, g.width, height);
        const a = w.frameGeometry;
        saved.push({ win: w, before: before, after: rect(a.x, limit, a.width, height) });
    });
}
// Returns true while a window is still being held below the bar's reserved space.
function restore() {
    saved = saved.filter(e => {
        if (!e.win || e.win.deleted) return false;
        // keep the new size if the window was moved or resized while the bar was down
        if (!e.tried && !same(e.win.frameGeometry, e.after)) return false;
        e.tried = true;
        e.win.frameGeometry = e.before;
        return !same(e.win.frameGeometry, e.before);
    });
    return saved.length > 0;
}

// Retry quickly until Plasma has released the bar's space.
const restoreTimer = new QTimer();
restoreTimer.interval = 16;
let tries = 0;
restoreTimer.timeout.connect(() => {
    if (!restore() || ++tries > 30) { restoreTimer.stop(); saved = []; }
});

function show() { if (shown) return; shown = true; restoreTimer.stop(); saved.forEach(e => e.tried = false); setBar("none"); push(); }
function hide() { if (!shown) return; shown = false; setBar("autohide"); tries = 0; restoreTimer.start(); }

const timer = new QTimer();
timer.singleShot = true;
timer.interval = 0;
timer.timeout.connect(() => {
    const p = workspace.cursorPos;
    if (p.y <= screenTop().y + BAR + 4) return;
    if (menuOpen()) { timer.start(150); return; }
    hide();
});

workspace.cursorPosChanged.connect(() => {
    const p = workspace.cursorPos;
    const top = screenTop().y;
    if (!shown) {
        if (p.y <= top + 1 && !fullscreenActive()) show();
    } else if (p.y <= top + BAR + 4) {
        timer.stop();
    } else if (!timer.active) {
        timer.start(0);
    }
});

setBar("autohide");
