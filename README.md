# Oracle APEX Portfolio Labs

Laboratorios públicos para demostrar dominio de **Oracle Database**, **PL/SQL** y **Oracle APEX**.  
Pensado como portfolio técnico y material para posts en LinkedIn.

## Stack

| Componente | Versión / nota |
|------------|----------------|
| Oracle Database Free | 23ai / 26ai |
| Oracle APEX | 26.1 |
| ORDS | 26.x |
| Runtime | Docker Compose |

## Labs

| Lab | Tema | Estado |
|-----|------|--------|
| [01 — Schema Design](labs/01-schema-design/) | Modelo relacional, vistas, PL/SQL | Listo |
| 02 — APEX App Builder | App Gestión de Proyectos | En progreso |
| 03 — Dashboard & Charts | KPIs y reportes interactivos | Pendiente |
| 04 — Security & Roles | Autenticación / autorización APEX | Pendiente |

## Quick start (local)

```bash
docker compose up -d
# Espera a que Oracle esté healthy (~2–5 min la primera vez)

docker exec -i oracle-apex-demo sqlplus -s sys/Welcome12345@FREEPDB1 as sysdba < scripts/01_create_schema.sql
docker exec -i oracle-apex-demo sqlplus -s gestion_proyectos/Welcome12345@FREEPDB1 < scripts/03_load_data_clean.sql

./check-apex.sh
```

Abre: [http://localhost:8080/ords/apex](http://localhost:8080/ords/apex)

> Credenciales locales de demo están en el README de cada lab / setup.  
> **Nunca** subas `VAULT.ENV`, `.env` ni secretos reales.

## Estructura

```text
.
├── docker-compose.yml          # Oracle + ORDS local
├── scripts/                    # SQL reproducibles
├── labs/                       # Laboratorios documentados
├── deploy/                     # Compose + Caddy para VPS
├── docs/LINKEDIN_POSTS.md      # Borradores de posts
└── apps/                       # Exportaciones APEX (.sql)
```

## Demo pública (VPS)

Ver [deploy/README.md](deploy/README.md).  
URL objetivo: `https://apex.titancloud-enterprise.com`

## Skills que demuestra este repo

- Instalación reproducible Oracle + APEX + ORDS con Docker
- Modelado de datos e integridad referencial
- PL/SQL y vistas de negocio
- Flujo App Builder (CRUD / reportes)
- Deploy detrás de reverse proxy con HTTPS

## Autor

Kelvin Velásquez — [GitHub](https://github.com/kelvinvelasquez-SDE)

## Licencia

MIT (código de labs y scripts). Oracle Database / APEX son productos de Oracle; respeta sus términos de licencia Free / Developer.
