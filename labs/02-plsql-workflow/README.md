# Lab 02 — PL/SQL de flujo de aprobación (`PKG_COMPRAS`)

## Caso de uso diario

1. Solicitante crea borrador + líneas.
2. Sistema valida presupuesto y asigna aprobador por **límite**.
3. Aprobador aprueba o rechaza.
4. Si aprueba, se **reserva presupuesto**.
5. Todo queda en `AUDITORIA_EVENTOS`.

## API del package

| Procedimiento | Qué hace |
|---------------|----------|
| `crear_solicitud` | Alta de cabecera en `BORRADOR` |
| `agregar_linea` | Detalle + recálculo de monto |
| `enviar_a_aprobacion` | Valida líneas/presupuesto y crea `APROBACIONES` |
| `decidir_aprobacion` | APROBADA/RECHAZADA + impacto presupuestal |
| `cancelar_solicitud` | Cancela y libera presupuesto si aplica |

## Errores de negocio controlados

- `-20021` sin líneas
- `-20022` presupuesto insuficiente
- `-20023` sin aprobador con límite
- `-20031` aprobación ya resuelta

Esto es lo que un senior espera ver: **reglas en el motor**, no solo en la UI.

## Cómo correrlo

```bash
docker exec -i oracle-apex-demo sqlplus -s sys/Welcome12345@FREEPDB1 as sysdba < scripts/11_compras_package.sql
docker exec -i oracle-apex-demo sqlplus -s sys/Welcome12345@FREEPDB1 as sysdba < scripts/12_compras_seed_demo.sql
```
