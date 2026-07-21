# Lab 01 — Diseño de esquema Oracle (Gestión de Proyectos)

## Objetivo

Demostrar modelado relacional, integridad referencial, vistas y PL/SQL básico listos para consumir desde Oracle APEX.

## Qué construye

| Objeto | Tipo | Propósito |
|--------|------|-----------|
| `DEPARTAMENTOS` | Tabla | Catálogo organizacional |
| `CARGOS` | Tabla | Rangos salariales |
| `EMPLEADOS` | Tabla | Personas activas |
| `PROYECTOS` | Tabla | Portafolio de proyectos |
| `ASIGNACIONES_PROYECTO` | Tabla | Relación N:M empleado↔proyecto |
| `v_empleados_completo` | Vista | Empleado + depto + cargo |
| `v_resumen_proyectos` | Vista | KPIs por proyecto |
| `sp_resumen_salarios` | Procedimiento | Totales por departamento |

## Cómo ejecutarlo

Desde la raíz del repo (con el contenedor Oracle corriendo):

```bash
docker exec -i oracle-apex-demo sqlplus -s sys/Welcome12345@FREEPDB1 as sysdba < scripts/01_create_schema.sql
docker exec -i oracle-apex-demo sqlplus -s gestion_proyectos/Welcome12345@FREEPDB1 < scripts/03_load_data_clean.sql
```

## Validación rápida

```sql
SELECT COUNT(*) FROM empleados;
SELECT * FROM v_resumen_proyectos;
EXEC sp_resumen_salarios(1);
```

## Evidencia para LinkedIn

1. Diagrama ER (screenshot o Mermaid).
2. Output de `v_resumen_proyectos`.
3. Enlace al script en GitHub.

## Skills demostradas

- Modelado relacional Oracle
- Constraints, índices e identidades
- Vistas de negocio
- PL/SQL procedural básico
- Scripts reproducibles en Docker
