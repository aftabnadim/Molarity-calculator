import Foundation

// MARK: - Units (factor converts to the SI base used internally: mol/L, g, L)

struct UnitDef: Hashable { let symbol: String; let factor: Double }

let concUnits: [UnitDef] = [.init(symbol: "M", factor: 1), .init(symbol: "mM", factor: 1e-3), .init(symbol: "µM", factor: 1e-6),
                            .init(symbol: "nM", factor: 1e-9), .init(symbol: "pM", factor: 1e-12), .init(symbol: "fM", factor: 1e-15)]
let massUnits: [UnitDef] = [.init(symbol: "kg", factor: 1e3), .init(symbol: "g", factor: 1), .init(symbol: "mg", factor: 1e-3),
                            .init(symbol: "µg", factor: 1e-6), .init(symbol: "ng", factor: 1e-9), .init(symbol: "pg", factor: 1e-12)]
let volUnits: [UnitDef] = [.init(symbol: "L", factor: 1), .init(symbol: "mL", factor: 1e-3),
                           .init(symbol: "µL", factor: 1e-6), .init(symbol: "nL", factor: 1e-9)]

func unitFactor(_ list: [UnitDef], _ symbol: String) -> Double { list.first { $0.symbol == symbol }?.factor ?? 1 }

// MARK: - Parsing and formatting

/// Parses "250", "1e-3", "2x10^-3", "2×10^-3", "0,5" (decimal comma), "1,000" with more than one comma group.
func parseNum(_ s: String) -> Double? {
    var t = s.replacingOccurrences(of: " ", with: "").replacingOccurrences(of: "\u{2009}", with: "")
    let commas = t.filter { $0 == "," }.count
    if commas == 1 && !t.contains(".") { t = t.replacingOccurrences(of: ",", with: ".") }
    else { t = t.replacingOccurrences(of: ",", with: "") }
    t = t.replacingOccurrences(of: "×", with: "x").replacingOccurrences(of: "X", with: "x").replacingOccurrences(of: "*", with: "x")
    if t.isEmpty { return nil }
    if let r = t.range(of: "x10^") {
        guard let m = Double(t[..<r.lowerBound]), let e = Double(t[r.upperBound...]) else { return nil }
        return m * pow(10, e)
    }
    if t.hasPrefix("10^") { guard let e = Double(t.dropFirst(3)) else { return nil }; return pow(10, e) }
    guard let v = Double(t), v.isFinite else { return nil }
    return v
}

private let supers: [Character: Character] = ["0": "⁰", "1": "¹", "2": "²", "3": "³", "4": "⁴", "5": "⁵",
                                              "6": "⁶", "7": "⁷", "8": "⁸", "9": "⁹", "-": "⁻"]

/// Up to `sig` significant digits, "." decimal, thin-space thousands; scientific outside 1e-3…1e6.
func fmt(_ v: Double, sig: Int = 4) -> String {
    guard v.isFinite else { return "—" }
    if v == 0 { return "0" }
    let a = abs(v)
    if a >= 1e-3 && a < 1e6 {
        let f = NumberFormatter()
        f.locale = Locale(identifier: "en_US_POSIX"); f.numberStyle = .decimal
        f.usesSignificantDigits = true; f.maximumSignificantDigits = sig; f.minimumSignificantDigits = 1
        f.usesGroupingSeparator = true; f.groupingSeparator = "\u{2009}"; f.decimalSeparator = "."
        return f.string(from: NSNumber(value: v)) ?? "\(v)"
    }
    let e = Int(floor(log10(a)))
    let m = v / pow(10, Double(e))
    return String(format: "%.\(max(sig - 1, 0))f", m) + " × 10" + String(String(e).compactMap { supers[$0] })
}

/// Picks the unit that puts a base-unit value in [1, 1000), else the closest end of the list.
func autoScale(_ base: Double, _ list: [UnitDef]) -> (value: Double, unit: String) {
    guard base.isFinite, base != 0 else { return (base, list.first { $0.factor == 1 }?.symbol ?? list[0].symbol) }
    for u in list where abs(base) / u.factor >= 1 { return (base / u.factor, u.symbol) }   // list runs large → small
    let last = list[list.count - 1]
    return (base / last.factor, last.symbol)
}

func show(_ base: Double, _ list: [UnitDef]) -> String { let s = autoScale(base, list); return fmt(s.value) + " " + s.unit }

// MARK: - Calculations (all inputs in base units: mol/L, g/mol, g, L)

/// 1. Mass (g) = C × V × FW
func massFrom(conc: Double, fw: Double, vol: Double) -> Double { conc * vol * fw }
/// 2. Volume (L) = mass / FW / C
func volumeFrom(mass: Double, fw: Double, conc: Double) -> Double { mass / fw / conc }
/// 3. Molarity (mol/L) = mass / FW / V
func molarityFrom(mass: Double, fw: Double, vol: Double) -> Double { mass / fw / vol }

struct Dilution { let stockVol: Double; let diluentVol: Double; let factor: Double; let valid: Bool }
/// 4. C1·V1 = C2·V2 → V1 = C2·V2 / C1; diluent = V2 − V1
func dilute(stock: Double, desired: Double, finalVol: Double) -> Dilution {
    let v1 = desired * finalVol / stock
    return Dilution(stockVol: v1, diluentVol: finalVol - v1, factor: stock / desired, valid: desired <= stock)
}
