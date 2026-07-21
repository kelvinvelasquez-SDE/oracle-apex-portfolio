# Posts LinkedIn — tono profesional (alto impacto)

## Post 1 — El problema real, no el tutorial

**Hook**
En empresas con Oracle, las compras no fallan por falta de pantallas. Fallan por falta de reglas.

**Cuerpo**
Estoy publicando un laboratorio open-source de un módulo real:

**Solicitudes de Compra + Flujo de Aprobación + Control presupuestal + Auditoría**

Lo que incluye (backend primero):
- Máquina de estados (`BORRADOR → EN_APROBACION → APROBADA/RECHAZADA`)
- Validación de presupuesto por centro de costo
- Asignación de aprobador por límite de monto
- Package PL/SQL (`PKG_COMPRAS`) con errores de negocio controlados
- Trail de auditoría de cada decisión

No es un CRUD. Es el tipo de lógica que ves en ERP / procurement todos los días.

**CTA**
Repo: https://github.com/kelvinvelasquez-SDE/oracle-apex-portfolio

Si trabajas con Oracle APEX/DBA: ¿en tu empresa la regla vive en la base o solo en la UI?

`#OracleAPEX` `#PLSQL` `#OracleDatabase` `#Procurement` `#EnterpriseSoftware`

---

## Post 2 — Demostración del flujo

**Hook**
Flujo real: solicitud de laptops → validación de presupuesto → bandeja del aprobador → decisión auditada.

**Cuerpo**
Escenarios del lab:
1. Solicitud alta prioridad en aprobación (bandeja viva)
2. Capacitación APEX aprobada (presupuesto reservado)
3. Compra rechazada con comentario de negocio

Todo ejecutado con `PKG_COMPRAS`, no con updates manuales.

Próximo: UI APEX (Dashboard + Interactive Grid + Authorization Schemes).

Repo: https://github.com/kelvinvelasquez-SDE/oracle-apex-portfolio

---

## Post 3 — Cuando la demo pública esté arriba

**Hook**
Demo pública de Oracle APEX: módulo de Compras con aprobaciones.

**Cuerpo**
URL: https://apex.titancloud-enterprise.com  
Stack: Oracle Database Free + APEX + ORDS + Docker + Caddy/HTTPS

Lo que puedes observar:
- KPIs de solicitudes
- Consumo de presupuesto por centro de costo
- Bandeja de aprobaciones pendientes

Si contratas perfiles Oracle: esto es evidencia de ejecución, no solo certificaciones.
