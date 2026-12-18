// Run from the plugin root: node tests/clockMath.test.js
const fs = require("fs");
const assert = require("assert");
const src = fs.readFileSync(__dirname + "/../ClockMath.js", "utf8").replace(".pragma library", "");
const M = new Function(src + "return { frameAt, msToNextFrame };")();
const at = (h, m = 0) => new Date(2026, 0, 1, h, m);

// the eased sun is still low at 18:00: the same 14 the pre-26 formula gave, (2*0.25 + 0.5 - cos(pi/4)/2) / 3 * 64 = 13.8
assert.deepStrictEqual([at(12), at(18), at(0), at(6)].map(M.frameAt), [0, 14, 32, 50]);
// eased sun: the dial lingers at noon (half a frame: 16.7 min) and hurries at midnight (9.5 min)
assert.ok(M.msToNextFrame(at(12)) > 16 * 60000 && M.msToNextFrame(at(0)) < 10 * 60000);
// the timer lands just past the change, every time, over a whole day
let t = at(0, 0), changes = 0;
for (let i = 0; i < 70; i++) {
    const f = M.frameAt(t), next = new Date(t.getTime() + M.msToNextFrame(t));
    assert.notStrictEqual(M.frameAt(next), f);
    assert.strictEqual(M.frameAt(new Date(next.getTime() - 1000)), f);
    if (next.getDate() !== 1) break;
    t = next; changes++;
}
assert.strictEqual(changes, 64);
console.log("ok");
