# Lab 03 — UI APEX operativa (lo que usa Compras/Finanzas a diario)

## Objetivo de la app APEX

Construir una app **Compras & Aprobaciones** con estas páginas:

1. **Dashboard** — KPIs desde `v_kpi_compras` y `v_consumo_presupuesto`
2. **Mis solicitudes** — Interactive Report filtrable por estado/prioridad
3. **Nueva solicitud** — Form + Interactive Grid de líneas
4. **Bandeja de aprobación** — `v_bandeja_aprobaciones` + botones Aprobar/Rechazar
5. **Auditoría** — consulta de `auditoria_eventos`
6. **Catálogos** — proveedores / centros de costo (solo ADMIN/COMPRAS)

## Authorization schemes (roles reales)

| Rol APEX | Quién | Puede |
|----------|-------|-------|
| `SOLICITANTE` | Empleado | Crear/enviar sus solicitudes |
| `APROBADOR` | Jefatura/Finanzas | Decidir en bandeja |
| `COMPRAS` | Procurement | Ver aprobadas y pasar a `ORDENADA` |
| `ADMIN` | TI/Functional | Todo + catálogos |

## Procesos APEX recomendados

- Botón **Enviar**: `pkg_compras.enviar_a_aprobacion`
- Botón **Aprobar**: `pkg_compras.decidir_aprobacion(..., 'APROBADA', ...)`
- Botón **Rechazar**: misma API con `'RECHAZADA'`

## Evidencia para LinkedIn

- Screenshot dashboard con % presupuesto
- Screenshot bandeja con solicitud pendiente
- Clip corto del flujo BORRADOR → EN_APROBACION → APROBADA
