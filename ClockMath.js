.pragma library

// The 26.x client jar drives the clock with items/clock.json: range_dispatch on minecraft:time,
// source "daytime", scale 64, thresholds 0, 0.5, 1.5 ... 63.5 (clock_00 again at 63.5).
// daytime = sun_angle / 360, and timeline/day.json eases sun_angle from 0 at tick 6000 (noon)
// to 360 one day later with cubic_bezier(0.362, 0.241, 0.638, 0.759).
const X1 = 0.362, Y1 = 0.241, X2 = 0.638, Y2 = 0.759;
const DAY_MS = 86400000;

function bezier(a, b, s) {
    const u = 1 - s;
    return 3 * u * u * s * a + 3 * u * s * s * b + s * s * s;
}

// Bezier parameter where coordinate (a, b) reaches v; both curves are monotonic.
function solve(a, b, v) {
    let lo = 0, hi = 1;
    for (let i = 0; i < 32; i++) {
        const mid = (lo + hi) / 2;
        if (bezier(a, b, mid) < v)
            lo = mid;
        else
            hi = mid;
    }
    return (lo + hi) / 2;
}

// Fraction of the day since local noon, the game's tick 6000.
function dayProgress(date) {
    const ms = ((date.getHours() * 60 + date.getMinutes()) * 60 + date.getSeconds()) * 1000 + date.getMilliseconds();
    return (ms / DAY_MS + 0.5) % 1;
}

function sunFraction(p) {
    return bezier(Y1, Y2, solve(X1, X2, p));
}

function frameAt(date) {
    return Math.floor(sunFraction(dayProgress(date)) * 64 + 0.5) % 64;
}

// Milliseconds until frameAt() changes, so one timer shot per frame is enough.
function msToNextFrame(date) {
    const f = frameAt(date);
    const target = bezier(X1, X2, solve(Y1, Y2, (f + 0.5) / 64));
    const delta = (target - dayProgress(date) + 1) % 1;
    return Math.max(1000, Math.ceil(delta * DAY_MS) + 50);
}
