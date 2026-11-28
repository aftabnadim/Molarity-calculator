import SwiftUI
import AppKit

@main
struct MolarityCalculatorApp: App {
    var body: some Scene {
        WindowGroup("Molarity Calculator") {
            ContentView().frame(minWidth: 760, idealWidth: 900, minHeight: 640, idealHeight: 720)
        }
        .windowResizability(.contentMinSize)
    }
}

struct ContentView: View {
    private let cols = [GridItem(.adaptive(minimum: 360), spacing: 16, alignment: .top)]
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 6) {
                Text("Molarity Calculator").font(.largeTitle.weight(.semibold))
                Text("The four calculators are independent and can be used in any order. Inputs accept 250, 1e-3, 2x10^-3 or 0,5.")
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding([.horizontal, .top], 20)
            LazyVGrid(columns: cols, spacing: 16) {
                MassCard(); VolumeCard(); MolarityCard(); DilutionCard()
            }
            .padding(20)
        }
    }
}

// MARK: - building blocks

struct InputRow: View {
    let label: String
    @Binding var text: String
    var units: [UnitDef]? = nil
    var unit: Binding<String>? = nil
    var suffix: String = ""
    var body: some View {
        HStack(spacing: 8) {
            Text(label).frame(width: 150, alignment: .leading)
            TextField("", text: $text)
                .textFieldStyle(.roundedBorder)
                .multilineTextAlignment(.trailing)
                .foregroundColor(parseNum(text) == nil ? .red : .primary)
            if let units = units, let unit = unit {
                Picker("", selection: unit) {
                    ForEach(units, id: \.symbol) { u in Text(u.symbol).tag(u.symbol) }
                }
                .labelsHidden()
                .frame(width: 78)
            } else {
                Text(suffix).foregroundStyle(.secondary).frame(width: 78, alignment: .leading)
            }
        }
    }
}

struct Card<Content: View>: View {
    let number: Int
    let title: String
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Text("\(number)")
                    .font(.headline).foregroundColor(.white)
                    .frame(width: 26, height: 26)
                    .background(Circle().fill(Color(red: 0.11, green: 0.42, blue: 0.45)))
                Text(title).font(.headline)
            }
            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color(nsColor: .controlBackgroundColor)))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.secondary.opacity(0.2)))
    }
}

struct ResultBlock: View {
    let label: String
    let value: String?
    let detail: String
    let copyText: String
    @State private var copied = false
    var body: some View {
        Divider()
        if let value = value {
            HStack(alignment: .firstTextBaseline) {
                Text(label).foregroundStyle(.secondary)
                Spacer()
                Text(value).font(.title2.weight(.semibold)).monospacedDigit().textSelection(.enabled)
            }
            Text(detail).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            HStack {
                Spacer()
                Button(copied ? "Copied" : "Copy") {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(copyText, forType: .string)
                    copied = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { copied = false }
                }
                .controlSize(.small)
            }
        } else {
            Text(detail).foregroundColor(.red).fixedSize(horizontal: false, vertical: true)
        }
    }
}

private func positive(_ s: String) -> Double? {
    guard let v = parseNum(s), v > 0 else { return nil }
    return v
}

private let invalidText = "Enter a positive number in every field."

// MARK: - 1. Mass from volume & concentration

struct MassCard: View {
    @AppStorage("m.conc") var conc = "50"
    @AppStorage("m.concU") var concU = "mM"
    @AppStorage("m.fw") var fw = "250"
    @AppStorage("m.vol") var vol = "10"
    @AppStorage("m.volU") var volU = "mL"

    var body: some View {
        Card(number: 1, title: "Mass from volume & concentration") {
            InputRow(label: "Concentration", text: $conc, units: concUnits, unit: $concU)
            InputRow(label: "Formula weight", text: $fw, suffix: "g/mol")
            InputRow(label: "Volume", text: $vol, units: volUnits, unit: $volU)
            result
        }
    }

    @ViewBuilder var result: some View {
        if let c = positive(conc), let w = positive(fw), let v = positive(vol) {
            let g = massFrom(conc: c * unitFactor(concUnits, concU), fw: w, vol: v * unitFactor(volUnits, volU))
            let m = show(g, massUnits)
            let detail = "Weigh \(m) and dissolve to a final volume of \(vol) \(volU).\nMass = C × V × FW = \(conc) \(concU) × \(vol) \(volU) × \(fw) g/mol"
            ResultBlock(label: "Mass", value: m, detail: detail,
                        copyText: "\(conc) \(concU), \(vol) \(volU), FW \(fw) g/mol: weigh \(m)")
        } else {
            ResultBlock(label: "Mass", value: nil, detail: invalidText, copyText: "")
        }
    }
}

// MARK: - 2. Volume from mass & concentration

struct VolumeCard: View {
    @AppStorage("v.mass") var mass = "125"
    @AppStorage("v.massU") var massU = "mg"
    @AppStorage("v.fw") var fw = "250"
    @AppStorage("v.conc") var conc = "50"
    @AppStorage("v.concU") var concU = "mM"

    var body: some View {
        Card(number: 2, title: "Volume from mass & concentration") {
            InputRow(label: "Mass", text: $mass, units: massUnits, unit: $massU)
            InputRow(label: "Formula weight", text: $fw, suffix: "g/mol")
            InputRow(label: "Concentration", text: $conc, units: concUnits, unit: $concU)
            result
        }
    }

    @ViewBuilder var result: some View {
        if let m = positive(mass), let w = positive(fw), let c = positive(conc) {
            let l = volumeFrom(mass: m * unitFactor(massUnits, massU), fw: w, conc: c * unitFactor(concUnits, concU))
            let v = show(l, volUnits)
            let detail = "Dissolve \(mass) \(massU) to a final volume of \(v).\nVolume = mass ÷ FW ÷ C = \(mass) \(massU) ÷ \(fw) g/mol ÷ \(conc) \(concU)"
            ResultBlock(label: "Volume", value: v, detail: detail,
                        copyText: "\(mass) \(massU), FW \(fw) g/mol, \(conc) \(concU): final volume \(v)")
        } else {
            ResultBlock(label: "Volume", value: nil, detail: invalidText, copyText: "")
        }
    }
}

// MARK: - 3. Molarity from mass & volume

struct MolarityCard: View {
    @AppStorage("c.mass") var mass = "125"
    @AppStorage("c.massU") var massU = "mg"
    @AppStorage("c.fw") var fw = "250"
    @AppStorage("c.vol") var vol = "10"
    @AppStorage("c.volU") var volU = "mL"

    var body: some View {
        Card(number: 3, title: "Molarity from mass & volume") {
            InputRow(label: "Mass", text: $mass, units: massUnits, unit: $massU)
            InputRow(label: "Formula weight", text: $fw, suffix: "g/mol")
            InputRow(label: "Volume", text: $vol, units: volUnits, unit: $volU)
            result
        }
    }

    @ViewBuilder var result: some View {
        if let m = positive(mass), let w = positive(fw), let v = positive(vol) {
            let molar = molarityFrom(mass: m * unitFactor(massUnits, massU), fw: w, vol: v * unitFactor(volUnits, volU))
            let c = show(molar, concUnits)
            let detail = "Molarity = mass ÷ FW ÷ V = \(mass) \(massU) ÷ \(fw) g/mol ÷ \(vol) \(volU)"
            ResultBlock(label: "Molarity", value: c, detail: detail,
                        copyText: "\(mass) \(massU) in \(vol) \(volU), FW \(fw) g/mol: \(c)")
        } else {
            ResultBlock(label: "Molarity", value: nil, detail: invalidText, copyText: "")
        }
    }
}

// MARK: - 4. Dilute a stock solution

struct DilutionCard: View {
    @AppStorage("d.stock") var stock = "1"
    @AppStorage("d.stockU") var stockU = "M"
    @AppStorage("d.want") var want = "50"
    @AppStorage("d.wantU") var wantU = "mM"
    @AppStorage("d.vol") var vol = "10"
    @AppStorage("d.volU") var volU = "mL"

    var body: some View {
        Card(number: 4, title: "Dilute a stock solution") {
            InputRow(label: "Stock concentration", text: $stock, units: concUnits, unit: $stockU)
            InputRow(label: "Desired concentration", text: $want, units: concUnits, unit: $wantU)
            InputRow(label: "Desired volume", text: $vol, units: volUnits, unit: $volU)
            result
        }
    }

    @ViewBuilder var result: some View {
        if let s = positive(stock), let w = positive(want), let v = positive(vol) {
            let d = dilute(stock: s * unitFactor(concUnits, stockU), desired: w * unitFactor(concUnits, wantU),
                           finalVol: v * unitFactor(volUnits, volU))
            if d.valid {
                let sv = show(d.stockVol, volUnits)
                let dv = show(d.diluentVol, volUnits)
                let detail = "Add \(sv) of stock to \(dv) of diluent (1:\(fmt(d.factor)) dilution).\nC₁V₁ = C₂V₂ → V₁ = \(want) \(wantU) × \(vol) \(volU) ÷ \(stock) \(stockU)"
                ResultBlock(label: "Stock to add", value: sv, detail: detail,
                            copyText: "\(want) \(wantU) in \(vol) \(volU) from \(stock) \(stockU): \(sv) stock + \(dv) diluent")
            } else {
                ResultBlock(label: "Stock to add", value: nil,
                            detail: "The desired concentration is higher than the stock concentration; it cannot be made by dilution.", copyText: "")
            }
        } else {
            ResultBlock(label: "Stock to add", value: nil, detail: invalidText, copyText: "")
        }
    }
}
