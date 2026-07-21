const API = {
  kpi: "/ords/compras/ops/kpi",
  bandeja: "/ords/compras/ops/bandeja",
  presupuesto: "/ords/compras/ops/presupuesto",
  solicitudes: "/ords/compras/ops/solicitudes",
};

const money = (n) =>
  new Intl.NumberFormat("en-US", {
    style: "currency",
    currency: "USD",
    maximumFractionDigits: 0,
  }).format(Number(n || 0));

const badge = (value) => {
  const key = String(value || "")
    .toLowerCase()
    .replace(/\s+/g, "_");
  return `<span class="badge ${key}">${value || "—"}</span>`;
};

async function getItems(url) {
  const res = await fetch(url, { headers: { Accept: "application/json" } });
  if (!res.ok) throw new Error(`${url} → ${res.status}`);
  const data = await res.json();
  return data.items || [];
}

function renderKpis(row) {
  document.getElementById("k-total").textContent = row.total_solicitudes ?? "0";
  document.getElementById("k-pending").textContent = row.en_aprobacion ?? "0";
  document.getElementById("k-approved").textContent = row.aprobadas ?? "0";
  document.getElementById("k-rejected").textContent = row.rechazadas ?? "0";
  document.getElementById("k-amount").textContent = money(row.monto_aprobado);
}

function renderBandeja(items) {
  const body = document.getElementById("bandeja-body");
  if (!items.length) {
    body.innerHTML = `<tr><td colspan="5">Sin solicitudes pendientes</td></tr>`;
    return;
  }
  body.innerHTML = items
    .map(
      (r) => `<tr>
        <td>${r.numero_solicitud}</td>
        <td>${r.solicitante}<br><small style="color:#9aabbc">${r.departamento || ""}</small></td>
        <td>${money(r.monto_estimado)}</td>
        <td>${badge(r.prioridad)}</td>
        <td>${r.dias_abierta}</td>
      </tr>`
    )
    .join("");
}

function renderBudget(items) {
  const el = document.getElementById("budget-list");
  if (!items.length) {
    el.textContent = "Sin datos";
    return;
  }
  el.innerHTML = items
    .map((r) => {
      const pct = Math.min(100, Number(r.pct_usado || 0));
      return `<div class="budget-item">
        <div class="row"><strong>${r.codigo}</strong><span>${pct}%</span></div>
        <div class="bar"><i style="width:${pct}%"></i></div>
        <div class="row"><span>${r.nombre}</span><span>${money(r.presupuesto_usado)} / ${money(r.presupuesto_anual)}</span></div>
      </div>`;
    })
    .join("");
}

function renderSolicitudes(items) {
  const body = document.getElementById("sol-body");
  if (!items.length) {
    body.innerHTML = `<tr><td colspan="6">Sin solicitudes</td></tr>`;
    return;
  }
  body.innerHTML = items
    .map(
      (r) => `<tr>
        <td>${r.numero_solicitud}</td>
        <td>${badge(r.estado)}</td>
        <td>${badge(r.prioridad)}</td>
        <td>${money(r.monto_estimado)}</td>
        <td>${r.solicitante}</td>
        <td>${r.motivo || ""}</td>
      </tr>`
    )
    .join("");
}

async function load() {
  try {
    const [kpi, bandeja, presupuesto, solicitudes] = await Promise.all([
      getItems(API.kpi),
      getItems(API.bandeja),
      getItems(API.presupuesto),
      getItems(API.solicitudes),
    ]);
    renderKpis(kpi[0] || {});
    renderBandeja(bandeja);
    renderBudget(presupuesto);
    renderSolicitudes(solicitudes);
    document.getElementById("updated").textContent =
      "Actualizado " + new Date().toLocaleString();
  } catch (err) {
    console.error(err);
    document.getElementById("bandeja-body").innerHTML =
      `<tr><td colspan="5">No se pudo cargar la API ORDS. Verifica /ords/compras/ops/kpi</td></tr>`;
    document.getElementById("budget-list").textContent = "Error de API";
    document.getElementById("sol-body").innerHTML =
      `<tr><td colspan="6">Error de API</td></tr>`;
  }
}

load();
setInterval(load, 30000);
