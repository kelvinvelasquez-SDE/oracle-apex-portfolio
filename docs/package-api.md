# PKG_COMPRAS API

Schema: `COMPRAS_APP`

## Procedures

### `crear_solicitud`

Creates a request in `BORRADOR` and returns `id_solicitud` / `numero_solicitud` (`SC-YYYY-#####`).

### `agregar_linea`

Adds a detail line. Allowed only while the request is in `BORRADOR`. Recalculates `monto_estimado`.

### `enviar_a_aprobacion`

Validates:

- request is `BORRADOR`
- at least one detail line exists
- cost center has enough remaining budget
- an approver exists with sufficient limit

Then sets status to `EN_APROBACION` and inserts `aprobaciones.decision = PENDIENTE`.

### `decidir_aprobacion`

Accepts `APROBADA` or `RECHAZADA`.

- On approve: request → `APROBADA`, increases `centros_costo.presupuesto_usado`
- On reject: request → `RECHAZADA`

### `cancelar_solicitud`

Cancels open requests. If previously approved, releases reserved budget.

### `recalcular_monto`

Recomputes header amount from detail lines.

## Application errors

| Code | Condition |
|------|-----------|
| `-20001` | Inactive requester |
| `-20002` | Inactive cost center |
| `-20010` | Line edit outside `BORRADOR` |
| `-20020` | Submit outside `BORRADOR` |
| `-20021` | No detail lines |
| `-20022` | Insufficient budget |
| `-20023` | No approver for amount |
| `-20030` | Invalid decision value |
| `-20031` | Approval already resolved |
| `-20032` | Request not in approval |
| `-20040` | Cancel not allowed for current state |

## Views

| View | Use |
|------|-----|
| `v_bandeja_aprobaciones` | Pending approvals inbox |
| `v_kpi_compras` | Counts and approved amount |
| `v_consumo_presupuesto` | Budget used / available / % |
