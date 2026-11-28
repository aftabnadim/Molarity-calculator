# Molarity Calculator

<img src="assets/icon.png" width="128" alt="Molarity Calculator icon">

A calculator for preparing and diluting molar solutions, modelled on the four calculators of the GraphPad QuickCalcs molarity form. It is available as a native macOS app and as an installable web app for Windows, iPhone, iPad, Android and Linux. Both versions use the same formulas and pass the same unit tests.

| Platform | How to get it |
|---|---|
| **macOS** 13 Ventura or later (Apple Silicon and Intel) | Download [`dist/Molarity_Calculator.zip`](dist/Molarity_Calculator.zip), unpack, move `Molarity Calculator.app` to Applications |
| **Windows** 10/11 | Open the [web app](https://aftabnadim.github.io/Molarity-calculator/) in Edge or Chrome and click **Install app** (or the install icon in the address bar) |
| **iPhone / iPad** | Open the [web app](https://aftabnadim.github.io/Molarity-calculator/) in **Safari**, tap **Share** (square with arrow) → **Add to Home Screen** → **Add** |
| **Android** | Open the [web app](https://aftabnadim.github.io/Molarity-calculator/) in Chrome and tap **Install app** (or ⋮ → *Add to Home screen*) |

The installed web app opens full-screen with its own icon, remembers your inputs and units, and works offline after the first visit.

### First launch on macOS

The macOS app is ad-hoc signed but not notarised by Apple, so Gatekeeper asks once. Right-click (or Control-click) the app, choose **Open**, then **Open** again. If macOS still blocks it, go to System Settings → Privacy & Security and click **Open Anyway**.

## The four calculators

The calculators are independent and can be used in any order. Each result is shown in the most readable unit (for example 500 µL rather than 0.0005 L), together with the equation filled in with your numbers and a **Copy** button for the lab notebook.

| | Calculator | Inputs | Result | Formula |
|---|---|---|---|---|
| 1 | Mass from volume & concentration | concentration, formula weight, volume | mass to weigh | mass = C × V × FW |
| 2 | Volume from mass & concentration | mass, formula weight, concentration | final volume | V = mass ÷ FW ÷ C |
| 3 | Molarity from mass & volume | mass, formula weight, volume | molarity | C = mass ÷ FW ÷ V |
| 4 | Dilute a stock solution | stock concentration, desired concentration, desired volume | stock volume and diluent volume | C₁V₁ = C₂V₂ |

Units: concentration fM, pM, nM, µM, mM, M; mass pg, ng, µg, mg, g, kg; volume nL, µL, mL, L; formula weight in g/mol. Numbers can be typed as `250`, `1e-3`, `2x10^-3`, `2×10^-3` or `0,5`. A single comma is read as a decimal comma. Calculator 4 warns if the desired concentration is higher than the stock.

Worked example (calculators 1–3): 50 mM of a compound with FW 250 g/mol in 10 mL requires 125 mg. Dilution example: 50 mM in 10 mL from a 1 M stock needs 500 µL of stock plus 9.5 mL of diluent (1:20).

## Repository layout

| Path | Contents |
|---|---|
| `Sources/Logic.swift` | macOS: units, number parsing and formatting, the four calculations |
| `Sources/App.swift` | macOS: SwiftUI interface |
| `docs/` | web app served by GitHub Pages: `index.html`, `app.js` (interface), `logic.js` (calculations, a line-by-line port of `Logic.swift`), `style.css`, `manifest.webmanifest` and `sw.js` (offline install), `icons/` |
| `Tests/main.swift`, `Tests/logic.test.js` | the same 22 unit tests for the Swift and JavaScript logic |
| `dist/Molarity_Calculator.zip` | prebuilt macOS app |
| `build.sh`, `test.sh`, `Info.plist` | macOS build and test scripts, bundle metadata |
| `assets/icon.png` | 1024 px app icon |

## Building and testing

macOS app (requires the Xcode command-line tools, `xcode-select --install`):

    ./test.sh     # Swift unit tests
    ./build.sh    # builds build/Molarity Calculator.app (universal, ad-hoc signed)

Web app logic (requires Node.js):

    node Tests/logic.test.js

To try the web app locally, run `python3 -m http.server -d docs` and open http://localhost:8000. After changing a file in `docs/`, bump `VERSION` in `docs/sw.js` so installed copies update. When changing a formula, edit both `Sources/Logic.swift` and `docs/logic.js` and run both test suites.

The calculator layout follows the public GraphPad QuickCalcs molarity form; this is an independent implementation and is not affiliated with GraphPad Software.
