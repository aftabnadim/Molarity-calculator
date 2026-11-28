import Foundation
var fails = 0, n = 0
func check(_ name: String, _ a: Double?, _ b: Double) {
    n += 1; let ok = a != nil && abs(a! - b) <= 1e-9 * max(1, abs(b)); if !ok { fails += 1 }
    print(ok ? "PASS" : "FAIL", name, a as Any, "expected", b)
}
func eq(_ name: String, _ a: String, _ b: String) { n += 1; let ok = a == b; if !ok { fails += 1 }; print(ok ? "PASS" : "FAIL", name, a, "expected", b) }

check("parse 250", parseNum("250"), 250)
check("parse 1e-3", parseNum("1e-3"), 1e-3)
check("parse 2x10^-3", parseNum("2x10^-3"), 2e-3)
check("parse 0,5", parseNum("0,5"), 0.5)
check("parse 1,000,000", parseNum("1,000,000"), 1e6)
n += 1; if parseNum("abc") != nil { fails += 1; print("FAIL parse abc") } else { print("PASS parse abc nil") }
// GraphPad-style examples: 50 mM, FW 250, 10 mL
let C = 50 * unitFactor(concUnits, "mM"), V = 10 * unitFactor(volUnits, "mL"), FW = 250.0
check("1 mass g", massFrom(conc: C, fw: FW, vol: V), 0.125)
eq("1 mass shown", show(massFrom(conc: C, fw: FW, vol: V), massUnits), "125 mg")
check("2 volume L", volumeFrom(mass: 0.125, fw: FW, conc: C), 0.01)
eq("2 volume shown", show(volumeFrom(mass: 0.125, fw: FW, conc: C), volUnits), "10 mL")
check("3 molarity M", molarityFrom(mass: 0.125, fw: FW, vol: V), 0.05)
eq("3 molarity shown", show(molarityFrom(mass: 0.125, fw: FW, vol: V), concUnits), "50 mM")
// NaCl 0.1 M, 50 mL, 58.44 → 292.2 mg
eq("NaCl mass", show(massFrom(conc: 0.1, fw: 58.44, vol: 0.05), massUnits), "292.2 mg")
// dilution 1 M → 50 mM in 10 mL: 500 µL stock + 9.5 mL diluent, 20-fold
let d = dilute(stock: 1, desired: 0.05, finalVol: 0.01)
check("4 stock L", d.stockVol, 5e-4); check("4 diluent L", d.diluentVol, 9.5e-3); check("4 factor", d.factor, 20)
eq("4 stock shown", show(d.stockVol, volUnits), "500 µL"); eq("4 diluent shown", show(d.diluentVol, volUnits), "9.5 mL")
n += 1; if dilute(stock: 1e-3, desired: 1, finalVol: 1).valid { fails += 1; print("FAIL dilution invalid") } else { print("PASS dilution invalid flagged") }
eq("tiny conc", show(2e-16, concUnits), "0.2 fM")
eq("sci", fmt(1.234e-7), "1.234 × 10⁻⁷")
eq("autoscale µM", show(3.3e-6, concUnits), "3.3 µM")
print("\(n - fails)/\(n) passed")
exit(fails == 0 ? 0 : 1)
