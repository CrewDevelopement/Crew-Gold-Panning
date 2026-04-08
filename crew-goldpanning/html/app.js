const wrap = document.getElementById("wrap");
const closeBtn = document.getElementById("close");
const refineBtn = document.getElementById("refineBtn");
const toast = document.getElementById("toast");

const gravelEl = document.getElementById("gravel");
const flakesEl = document.getElementById("flakes");
const nuggetEl = document.getElementById("nugget");
const barEl = document.getElementById("bar");

const flakesPerNuggetEl = document.getElementById("flakesPerNugget");
const nuggetsPerBarEl = document.getElementById("nuggetsPerBar");
const etaEl = document.getElementById("eta");

const makeNuggets = document.getElementById("makeNuggets");
const makeNuggetsVal = document.getElementById("makeNuggetsVal");
const makeBars = document.getElementById("makeBars");
const makeBarsVal = document.getElementById("makeBarsVal");

let rates = { flakesPerNugget: 10, nuggetsPerBar: 5, refineSecondsEach: 4 };
let counts = { gravel: 0, flakes: 0, nugget: 0, bar: 0 };

function showToast(msg) {
  toast.classList.remove("hidden");
  toast.textContent = msg;
  setTimeout(() => toast.classList.add("hidden"), 2200);
}

function setCounts(newCounts) {
  counts = newCounts;
  gravelEl.textContent = counts.gravel ?? 0;
  flakesEl.textContent = counts.flakes ?? 0;
  nuggetEl.textContent = counts.nugget ?? 0;
  barEl.textContent = counts.bar ?? 0;

  const maxNuggets = Math.floor((counts.flakes || 0) / rates.flakesPerNugget);
  const maxBars = Math.floor((counts.nugget || 0) / rates.nuggetsPerBar);

  makeNuggets.max = String(Math.max(0, maxNuggets));
  makeBars.max = String(Math.max(0, maxBars));

  if (Number(makeNuggets.value) > maxNuggets) makeNuggets.value = String(maxNuggets);
  if (Number(makeBars.value) > maxBars) makeBars.value = String(maxBars);

  makeNuggetsVal.textContent = makeNuggets.value;
  makeBarsVal.textContent = makeBars.value;

  updateETA();
}

function updateETA() {
  const total = Number(makeNuggets.value) + Number(makeBars.value);
  etaEl.textContent = String(Math.max(0, total * (rates.refineSecondsEach || 4)));
}

makeNuggets.addEventListener("input", () => {
  makeNuggetsVal.textContent = makeNuggets.value;
  updateETA();
});

makeBars.addEventListener("input", () => {
  makeBarsVal.textContent = makeBars.value;
  updateETA();
});

closeBtn.addEventListener("click", () => {
  fetch(`https://${GetParentResourceName()}/close`, {
    method: "POST",
    body: JSON.stringify({})
  });
});

window.addEventListener("keydown", (event) => {
  if (event.key === "Escape") {
    closeBtn.click();
  }
});

refineBtn.addEventListener("click", async () => {
  const payload = {
    makeNuggets: Number(makeNuggets.value),
    makeBarsFromNuggets: Number(makeBars.value),
  };

  if (payload.makeNuggets <= 0 && payload.makeBarsFromNuggets <= 0) {
    showToast("Select an amount to refine.");
    return;
  }

  const res = await fetch(`https://${GetParentResourceName()}/refine`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(payload),
  });
  const data = await res.json().catch(() => ({}));
  if (!data.ok) showToast(data.msg || "Refine failed.");
});

window.addEventListener("message", (e) => {
  const msg = e.data;
  if (!msg || !msg.action) return;

  if (msg.action === "open") {
    wrap.classList.remove("hidden");
    rates = msg.rates || rates;

    flakesPerNuggetEl.textContent = String(rates.flakesPerNugget || 10);
    nuggetsPerBarEl.textContent = String(rates.nuggetsPerBar || 5);

    makeNuggets.value = "0";
    makeBars.value = "0";
    setCounts(msg.counts || counts);
  }

  if (msg.action === "close") {
    wrap.classList.add("hidden");
  }

  if (msg.action === "updateCounts") {
    setCounts(msg.counts || counts);
  }
});
