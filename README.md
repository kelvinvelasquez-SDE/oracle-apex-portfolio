# Oracle APEX Portfolio — Módulo Enterprise de Compras

Portfolio técnico de **alto impacto** para roles **Oracle APEX Developer / PL/SQL / DBA junior-mid**.

No es un CRUD académico. Es un módulo cercano a lo que viven Finanzas, Compras y TI a diario:

> **Solicitudes de Compra → Flujo de Aprobación → Control presupuestal → Auditoría**

## Repo

https://github.com/kelvinvelasquez-SDE/oracle-apex-portfolio

## Qué demuestra (nivel empresa)

| Capacidad | Evidencia en el repo |
|-----------|----------------------|
| Modelado relacional serio | `scripts/10_compras_schema.sql` |
| Reglas de negocio en PL/SQL | `PKG_COMPRAS` en `scripts/11_compras_package.sql` |
| Flujo de estados | BORRADOR → EN_APROBACION → APROBADA/RECHAZADA/CANCELADA |
| Presupuesto por centro de costo | bloqueo si no hay disponible |
| Aprobador por límite de monto | selección automática |
| Auditoría de decisiones | `auditoria_eventos` |
| Vistas operativas | bandeja, KPI, consumo presupuestal |
| UI APEX (siguiente lab) | Dashboard + IR/IG + Authorization Schemes |

## Labs

| Lab | Tema | Estado |
|-----|------|--------|
| [01 Schema Design](labs/01-schema-design/) | Modelo compras/aprobaciones | Listo |
| [02 PL/SQL Workflow](labs/02-plsql-workflow/) | Package + escenarios | Listo |
| [03 APEX Operations UI](labs/03-apex-operations-ui/) | App operativa | En construcción |
| 04 Security & Roles | Authorization schemes | Pendiente |
| 05 ORDS REST | API de estado de solicitud | Pendiente |

## Quick start (local)

```bash
docker compose up -d

docker exec -i oracle-apex-demo sqlplus -s sys/Welcome12345@FREEPDB1 as sysdba < scripts/10_compras_schema.sql
docker exec -i oracle-apex-demo sqlplus -s sys/Welcome12345@FREEPDB1 as sysdba < scripts/11_compras_package.sql
docker exec -i oracle-apex-demo sqlplus -s sys/Welcome12345@FREEPDB1 as sysdba < scripts/12_compras_seed_demo.sql
```

APEX local: http://localhost:8080/ords/apex

## Demo pública

URL objetivo: https://apex.titancloud-enterprise.com  
Detalle de deploy: [deploy/README.md](deploy/README.md)

## Posts LinkedIn

Borradores listos en [docs/LINKEDIN_POSTS.md](docs/LINKEDIN_POSTS.md)

## Stack

- Oracle Database Free 23ai/26ai
- Oracle APEX 26.x
- ORDS
- Docker Compose
- Caddy (HTTPS en VPS)

## Autor

Kelvin Velásquez — [GitHub](https://github.com/kelvinvelasquez-SDE)

## Licencia

MIT para scripts/labs del portfolio. Oracle Database/APEX: términos de Oracle.
