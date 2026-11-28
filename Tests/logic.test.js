// Same checks as Tests/main.swift, run against docs/logic.js:  node Tests/logic.test.js
const M = require("../docs/logic.js");
let fails = 0, n = 0;
function check(name, a, b) { n++; const ok = a !== null && Math.abs(a - b) <= 1e-9 * Math.max(1, Math.abs(b)); if (!ok) fails++; console.log(ok ? "PASS" : "FAIL", name, a, "expected", b); }
function eq(name, a, b) { n++; const ok = a === b; if (!ok) fails++; console.log(ok ? "PASS" : "FAIL", name, JSON.stringify(a), "expected", JSON.stringify(b)); }
check("parse 250", M.parseNum("250"), 250);
check("parse 1e-3", M.parseNum("1e-3"), 1e-3);
check("parse 2x10^-3", M.parseNum("2x10^-3"), 2e-3);
check("parse 0,5", M.parseNum("0,5"), 0.5);
check("parse 1,000,000", M.parseNum("1,000,000"), 1e6);
eq("parse abc", M.parseNum("abc"), null);
const C = 50 * M.unitFactor(M.concUnits, "mM"), V = 10 * M.unitFactor(M.volUnits, "mL"), FW = 250;
check("1 mass g", M.massFrom(C, FW, V), 0.125);
eq("1 mass shown", M.show(M.massFrom(C, FW, V), M.massUnits), "125 mg");
check("2 volume L", M.volumeFrom(0.125, FW, C), 0.01);
eq("2 volume shown", M.show(M.volumeFrom(0.125, FW, C), M.volUnits), "10 mL");
check("3 molarity M", M.molarityFrom(0.125, FW, V), 0.05);
eq("3 molarity shown", M.show(M.molarityFrom(0.125, FW, V), M.concUnits), "50 mM");
eq("NaCl mass", M.show(M.massFrom(0.1, 58.44, 0.05), M.massUnits), "292.2 mg");
const d = M.dilute(1, 0.05, 0.01);
check("4 stock L", d.stockVol, 5e-4); check("4 diluent L", d.diluentVol, 9.5e-3); check("4 factor", d.factor, 20);
eq("4 stock shown", M.show(d.stockVol, M.volUnits), "500 µL"); eq("4 diluent shown", M.show(d.diluentVol, M.volUnits), "9.5 mL");
eq("dilution invalid flagged", M.dilute(1e-3, 1, 1).valid, false);
eq("tiny conc", M.show(2e-16, M.concUnits), "0.2 fM");
eq("sci", M.fmt(1.234e-7), "1.234 × 10⁻⁷");
eq("autoscale µM", M.show(3.3e-6, M.concUnits), "3.3 µM");
console.log(`${n - fails}/${n} passed`);
process.exit(fails ? 1 : 0);
