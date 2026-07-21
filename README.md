# Oracle APEX — Purchase Requisition Module

Purchase request workflow for Oracle Database and Oracle APEX.

Covers request creation, approval routing by amount limit, cost-center budget control, and audit logging. Business rules live in PL/SQL (`PKG_COMPRAS`); APEX is the presentation layer.

## Requirements

- Docker Engine 24+
- Docker Compose v2
- ~8 GB free RAM for Oracle Database Free

## Stack

- Oracle Database Free (23ai / 26ai)
- Oracle REST Data Services (ORDS)
- Oracle APEX 26.x

## Repository layout

```text
.
├── docker-compose.yml      # Local Oracle + ORDS
├── scripts/
│   ├── 01_schema.sql       # Schema COMPRAS_APP
│   ├── 02_package.sql      # PKG_COMPRAS + views
│   └── 03_seed.sql         # Sample data / scenarios
├── docs/
│   ├── architecture.md
│   ├── package-api.md
│   └── apex-ui.md
├── site/                   # Public operations dashboard
├── deploy/                 # VPS / reverse-proxy notes
└── apps/                   # APEX application exports
```

## Live demo

| Resource | URL |
|----------|-----|
| Operations dashboard | https://apex.titancloud-enterprise.com/ |
| KPI API | https://apex.titancloud-enterprise.com/ords/compras/ops/kpi |
| Approval inbox API | https://apex.titancloud-enterprise.com/ords/compras/ops/bandeja |
| APEX sign-in | https://apex.titancloud-enterprise.com/ords/r/apex/workspace-sign-in/oracle-apex-sign-in |

APEX workspace: `COMPRAS` · user: `ADMIN` · demo password: `Welcome_12345#`

## Quick start (local)

```bash
docker compose up -d

# Wait until the database is healthy, then:
docker exec -i oracle-apex-demo sqlplus -s sys/Welcome12345@FREEPDB1 as sysdba < scripts/01_schema.sql
docker exec -i oracle-apex-demo sqlplus -s sys/Welcome12345@FREEPDB1 as sysdba < scripts/02_package.sql
docker exec -i oracle-apex-demo sqlplus -s sys/Welcome12345@FREEPDB1 as sysdba < scripts/03_seed.sql
docker exec -i oracle-apex-demo sqlplus -s compras_app/Welcome12345@FREEPDB1 < scripts/04_ords_rest.sql
```

| Service | URL / endpoint |
|---------|----------------|
| Dashboard | http://localhost:8080 is for ORDS; local static site is under `site/` |
| APEX | http://localhost:8080/ords/apex |
| ORDS | http://localhost:8080/ords |
| Database | `localhost:1521/FREEPDB1` |

Default local passwords are for development only. Change them before any shared or production use.

## Domain model

```text
DEPARTAMENTOS ──< EMPLEADOS_APP
CENTROS_COSTO ──< SOLICITUDES_COMPRA >── PROVEEDORES
                        │
                        ├── SOLICITUD_DETALLE
                        ├── APROBACIONES
                        └── AUDITORIA_EVENTOS
```

Request states: `BORRADOR` → `EN_APROBACION` → `APROBADA` | `RECHAZADA` | `CANCELADA` | `ORDENADA`

## Documentation

- [Architecture](docs/architecture.md)
- [Package API](docs/package-api.md)
- [APEX UI notes](docs/apex-ui.md)
- [Deployment](deploy/README.md)

## License

MIT. Oracle Database and Oracle APEX remain subject to Oracle’s license terms.
