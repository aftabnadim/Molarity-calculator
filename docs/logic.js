// Molarity Calculator — calculation logic (port of Sources/Logic.swift; keep the two in sync)
(function (root) {
  // factor converts to the base units used internally: mol/L, g, L (lists run large → small)
  const concUnits = [["M", 1], ["mM", 1e-3], ["µM", 1e-6], ["nM", 1e-9], ["pM", 1e-12], ["fM", 1e-15]];
  const massUnits = [["kg", 1e3], ["g", 1], ["mg", 1e-3], ["µg", 1e-6], ["ng", 1e-9], ["pg", 1e-12]];
  const volUnits = [["L", 1], ["mL", 1e-3], ["µL", 1e-6], ["nL", 1e-9]];
  const unitFactor = (list, sym) => { const u = list.find(x => x[0] === sym); return u ? u[1] : 1; };

  function isNum(x) { return x !== "" && /^[+-]?(\d+\.?\d*|\.\d+)([eE][+-]?\d+)?$/.test(x) && isFinite(Number(x)); }
  function parseNum(s) {
    if (s === null || s === undefined) return null;
    let t = String(s).replace(/[\s\u2009]/g, "");
    const commas = (t.match(/,/g) || []).length;
    if (commas === 1 && !t.includes(".")) t = t.replace(",", ".");
    else t = t.replace(/,/g, "");
    t = t.replace(/[×X*]/g, "x");
    if (t === "") return null;
    const i = t.indexOf("x10^");
    if (i >= 0) {
      const m = t.slice(0, i), e = t.slice(i + 4);
      return isNum(m) && isNum(e) ? Number(m) * Math.pow(10, Number(e)) : null;
    }
    if (t.startsWith("10^")) { const e = t.slice(3); return isNum(e) ? Math.pow(10, Number(e)) : null; }
    return isNum(t) ? Number(t) : null;
  }

  const SUP = { "0": "⁰", "1": "¹", "2": "²", "3": "³", "4": "⁴", "5": "⁵", "6": "⁶", "7": "⁷", "8": "⁸", "9": "⁹", "-": "⁻" };
  function fmt(v, sig = 4) {
    if (!isFinite(v)) return "—";
    if (v === 0) return "0";
    const a = Math.abs(v);
    if (a >= 1e-3 && a < 1e6) return Number(v).toLocaleString("en-US", { maximumSignificantDigits: sig }).replace(/,/g, "\u2009");
    const e = Math.floor(Math.log10(a));
    return (v / Math.pow(10, e)).toFixed(Math.max(sig - 1, 0)) + " × 10" + String(e).split("").map(c => SUP[c]).join("");
  }
  function autoScale(base, list) {
    if (!isFinite(base) || base === 0) { const u = list.find(x => x[1] === 1) || list[0]; return [base, u[0]]; }
    for (const [sym, f] of list) if (Math.abs(base) / f >= 1) return [base / f, sym];
    const last = list[list.length - 1];
    return [base / last[1], last[0]];
  }
  const show = (base, list) => { const [v, u] = autoScale(base, list); return fmt(v) + " " + u; };

  const massFrom = (conc, fw, vol) => conc * vol * fw;          // 1. g
  const volumeFrom = (mass, fw, conc) => mass / fw / conc;      // 2. L
  const molarityFrom = (mass, fw, vol) => mass / fw / vol;      // 3. mol/L
  function dilute(stock, desired, finalVol) {                   // 4. C1V1 = C2V2
    const v1 = desired * finalVol / stock;
    return { stockVol: v1, diluentVol: finalVol - v1, factor: stock / desired, valid: desired <= stock };
  }
  const api = { concUnits, massUnits, volUnits, unitFactor, parseNum, fmt, autoScale, show, massFrom, volumeFrom, molarityFrom, dilute };
  if (typeof module !== "undefined" && module.exports) module.exports = api; else root.MOL = api;
})(this);
