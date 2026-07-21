# Architecture

## Purpose

Internal purchase requisition process:

1. An employee drafts a request with line items.
2. The system validates budget availability on the cost center.
3. An approver is selected by approval limit.
4. Approval or rejection updates request state and audit history.
5. Approved amounts are reserved against the cost-center budget.

## Components

| Layer | Technology | Responsibility |
|-------|------------|----------------|
| Data | Oracle Database | Tables, constraints, indexes |
| Logic | PL/SQL (`PKG_COMPRAS`) | State transitions, budget, routing |
| Reporting | SQL views | Inbox, KPIs, budget consumption |
| UI | Oracle APEX | Forms, interactive reports/grids, authz |
| Access | ORDS | HTTP gateway for APEX |

## Design decisions

- **Rules in the database.** Amount checks, budget reservation, and status transitions are enforced in `PKG_COMPRAS`, not only in the UI.
- **Explicit status machine.** Illegal transitions raise application errors (`ORA-20xxx`).
- **Audit trail.** State-changing operations write to `AUDITORIA_EVENTOS`.
- **Virtual column for line subtotals.** `solicitud_detalle.subtotal` is generated from quantity × unit price.
- **Approver selection.** Lowest sufficient `limite_aprobacion` among active `APROBADOR` / `ADMIN` users.

## Schema owner

All objects are installed under `COMPRAS_APP`.
