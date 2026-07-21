# Lab 01 — Modelo enterprise de Compras (Purchase Requisition)

## Por qué este lab importa

En empresas que usan Oracle, las solicitudes de compra no son un CRUD. Hay **estados**, **límites de aprobación**, **presupuesto de centro de costo** y **auditoría**. Este lab reproduce ese núcleo.

## Dominio

```text
DEPARTAMENTOS ──< EMPLEADOS_APP
CENTROS_COSTO ──< SOLICITUDES_COMPRA >── PROVEEDORES
                        │
                        ├──< SOLICITUD_DETALLE
                        ├──< APROBACIONES
                        └──> AUDITORIA_EVENTOS
```

## Skills demostradas

- Modelado relacional con constraints reales de negocio
- Identidades, FKs, checks de estado/prioridad
- Índices orientados a bandejas y reportes
- Tablas de auditoría separadas del dominio transaccional

## Cómo correrlo

```bash
docker exec -i oracle-apex-demo sqlplus -s sys/Welcome12345@FREEPDB1 as sysdba < scripts/10_compras_schema.sql
```

## Validación

```sql
SELECT table_name FROM all_tables WHERE owner = 'COMPRAS_APP' ORDER BY 1;
```
