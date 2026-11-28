(function () {
  const M = window.MOL, P = M.parseNum, store = window.localStorage;
  const lists = { conc: M.concUnits, mass: M.massUnits, vol: M.volUnits };

  // fill unit menus, restore saved values, recalculate on any change
  document.querySelectorAll("select[data-units]").forEach(sel => {
    lists[sel.dataset.units].forEach(([sym]) => { const o = document.createElement("option"); o.value = o.textContent = sym; sel.appendChild(o); });
    sel.value = sel.dataset.def;
  });
  document.querySelectorAll("[data-k]").forEach(el => {
    const s = store.getItem("mol." + el.dataset.k);
    if (s !== null) el.value = s;
    if (el.tagName === "INPUT") { el.setAttribute("inputmode", "decimal"); el.setAttribute("autocomplete", "off"); }
    el.addEventListener(el.tagName === "INPUT" ? "input" : "change", () => { store.setItem("mol." + el.dataset.k, el.value); update(); });
  });

  const g = k => document.querySelector(`[data-k="${k}"]`).value;
  const pos = k => { const v = P(g(k)); return v !== null && v > 0 ? v : null; };
  const esc = s => String(s).replace(/[&<>]/g, c => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;" }[c]));
  const f = (list, k) => M.unitFactor(list, g(k));

  function render(id, label, value, detail, copyText) {
    const out = document.querySelector(`#${id} .out`);
    if (value === null) { out.innerHTML = `<p class="err">${esc(detail)}</p>`; return; }
    out.innerHTML = `<div class="res"><span>${esc(label)}</span><b>${esc(value)}</b></div>` +
      `<p class="detail">${detail.split("\n").map(esc).join("<br>")}</p><button class="copy">Copy</button>`;
    out.querySelector(".copy").onclick = async ev => {
      try { await navigator.clipboard.writeText(copyText); ev.target.textContent = "Copied"; }
      catch (e) { ev.target.textContent = "Copy not permitted"; }
      setTimeout(() => { ev.target.textContent = "Copy"; }, 1200);
    };
  }
  const BAD = "Enter a positive number in every field.";

  function update() {
    document.querySelectorAll("input[data-k]").forEach(el => el.classList.toggle("bad", P(el.value) === null));

    // 1. mass
    let c = pos("m.conc"), w = pos("m.fw"), v = pos("m.vol");
    if (c && w && v) {
      const m = M.show(M.massFrom(c * f(M.concUnits, "m.concU"), w, v * f(M.volUnits, "m.volU")), M.massUnits);
      render("c1", "Mass", m,
        `Weigh ${m} and dissolve to a final volume of ${g("m.vol")} ${g("m.volU")}.\nMass = C × V × FW = ${g("m.conc")} ${g("m.concU")} × ${g("m.vol")} ${g("m.volU")} × ${g("m.fw")} g/mol`,
        `${g("m.conc")} ${g("m.concU")}, ${g("m.vol")} ${g("m.volU")}, FW ${g("m.fw")} g/mol: weigh ${m}`);
    } else render("c1", "", null, BAD);

    // 2. volume
    const ms = pos("v.mass"); w = pos("v.fw"); c = pos("v.conc");
    if (ms && w && c) {
      const vol = M.show(M.volumeFrom(ms * f(M.massUnits, "v.massU"), w, c * f(M.concUnits, "v.concU")), M.volUnits);
      render("c2", "Volume", vol,
        `Dissolve ${g("v.mass")} ${g("v.massU")} to a final volume of ${vol}.\nVolume = mass ÷ FW ÷ C = ${g("v.mass")} ${g("v.massU")} ÷ ${g("v.fw")} g/mol ÷ ${g("v.conc")} ${g("v.concU")}`,
        `${g("v.mass")} ${g("v.massU")}, FW ${g("v.fw")} g/mol, ${g("v.conc")} ${g("v.concU")}: final volume ${vol}`);
    } else render("c2", "", null, BAD);

    // 3. molarity
    const m3 = pos("c.mass"); w = pos("c.fw"); v = pos("c.vol");
    if (m3 && w && v) {
      const conc = M.show(M.molarityFrom(m3 * f(M.massUnits, "c.massU"), w, v * f(M.volUnits, "c.volU")), M.concUnits);
      render("c3", "Molarity", conc,
        `Molarity = mass ÷ FW ÷ V = ${g("c.mass")} ${g("c.massU")} ÷ ${g("c.fw")} g/mol ÷ ${g("c.vol")} ${g("c.volU")}`,
        `${g("c.mass")} ${g("c.massU")} in ${g("c.vol")} ${g("c.volU")}, FW ${g("c.fw")} g/mol: ${conc}`);
    } else render("c3", "", null, BAD);

    // 4. dilution
    const s = pos("d.stock"), want = pos("d.want"); v = pos("d.vol");
    if (s && want && v) {
      const d = M.dilute(s * f(M.concUnits, "d.stockU"), want * f(M.concUnits, "d.wantU"), v * f(M.volUnits, "d.volU"));
      if (!d.valid) render("c4", "", null, "The desired concentration is higher than the stock concentration; it cannot be made by dilution.");
      else {
        const sv = M.show(d.stockVol, M.volUnits), dv = M.show(d.diluentVol, M.volUnits);
        render("c4", "Stock to add", sv,
          `Add ${sv} of stock to ${dv} of diluent (1:${M.fmt(d.factor)} dilution).\nC₁V₁ = C₂V₂ → V₁ = ${g("d.want")} ${g("d.wantU")} × ${g("d.vol")} ${g("d.volU")} ÷ ${g("d.stock")} ${g("d.stockU")}`,
          `${g("d.want")} ${g("d.wantU")} in ${g("d.vol")} ${g("d.volU")} from ${g("d.stock")} ${g("d.stockU")}: ${sv} stock + ${dv} diluent`);
      }
    } else render("c4", "", null, BAD);
  }
  update();

  let deferred = null;
  window.addEventListener("beforeinstallprompt", e => { e.preventDefault(); deferred = e; document.getElementById("installBtn").hidden = false; });
  document.getElementById("installBtn").addEventListener("click", async () => {
    if (!deferred) return;
    deferred.prompt(); await deferred.userChoice; deferred = null;
    document.getElementById("installBtn").hidden = true;
  });
  if ("serviceWorker" in navigator) navigator.serviceWorker.register("sw.js");
})();
