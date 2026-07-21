# APEX UI

Suggested application pages on top of `COMPRAS_APP`.

## Pages

1. **Home / Dashboard** — charts or cards from `v_kpi_compras` and `v_consumo_presupuesto`
2. **My requests** — interactive report on `solicitudes_compra` filtered by requester
3. **New request** — form (header) + interactive grid (lines); save via `pkg_compras`
4. **Approval inbox** — `v_bandeja_aprobaciones` with Approve / Reject actions
5. **Audit** — report on `auditoria_eventos`
6. **Catalogs** — `proveedores`, `centros_costo` (restricted)

## Process bindings

| UI action | Call |
|-----------|------|
| Submit | `pkg_compras.enviar_a_aprobacion` |
| Approve | `pkg_compras.decidir_aprobacion(..., 'APROBADA', ...)` |
| Reject | `pkg_compras.decidir_aprobacion(..., 'RECHAZADA', ...)` |
| Cancel | `pkg_compras.cancelar_solicitud` |

## Authorization

| Scheme | Access |
|--------|--------|
| `SOLICITANTE` | Create / submit own requests |
| `APROBADOR` | Inbox decisions |
| `COMPRAS` | Approved queue / mark `ORDENADA` |
| `ADMIN` | Full access + catalogs |

Export the finished application to `apps/` as a SQL export for version control.
