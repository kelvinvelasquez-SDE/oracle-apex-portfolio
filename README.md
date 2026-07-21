# Proyecto Demo Oracle APEX - Gestión de Proyectos

Este es un entorno completo de demostración con **Oracle Database Free**, **Oracle APEX 26.1** y **Oracle REST Data Services (ORDS)** ejecutándose en Docker. Incluye un esquema de base de datos listo para construir una aplicación APEX de gestión de empleados y proyectos.

## Tecnologías

- Oracle Database Free 23ai/26ai
- Oracle APEX 26.1
- Oracle REST Data Services (ORDS) 26.2.1
- Docker + Docker Compose

## Requisitos

- Docker Engine 24+
- Docker Compose 2.20+
- Mínimo 4GB de RAM libres (8GB recomendados)
- ~12GB de espacio en disco para las imágenes de Oracle y APEX

## Estructura

```
.
├── docker-compose.yml       # Stack de Oracle DB + ORDS
├── scripts/
│   ├── 01_create_schema.sql # Crea usuario, tablas, vistas y procedimiento
│   └── 03_load_data_clean.sql # Carga datos de ejemplo (idempotente)
├── check-apex.sh            # Verifica que APEX responde
└── README.md
```

## Estado actual del entorno

El entorno ya está levantado y configurado en tu máquina:

- Oracle Database Free: puerto **1521**
- ORDS / APEX: puerto **8080**
- Enterprise Manager Express: puerto **5500**

## Acceder a APEX

Abre tu navegador en:

```
http://localhost:8080/ords/apex
```

### Workspace de desarrollo (ya creado)

- **Workspace:** `GESTION_PROYECTOS`
- **Usuario:** `ADMIN`
- **Contraseña:** `Welcome_12345#`

### Administración de la instancia

- **Workspace:** `INTERNAL`
- **Usuario:** `ADMIN`
- **Contraseña:** `Welcome_12345#`

## Conexión directa a la base de datos

Puedes conectarte con SQL*Plus, SQLcl, SQL Developer u otro cliente:

- **Host:** `localhost`
- **Puerto:** `1521`
- **Service Name:** `FREEPDB1`
- **Usuario SYS:** `sys` / `Welcome12345` (modo SYSDBA)
- **Usuario app:** `gestion_proyectos` / `Welcome12345`

Ejemplo con SQLcl:

```bash
sql gestion_proyectos/Welcome12345@localhost:1521/FREEPDB1
```

## Recrear el esquema y los datos

Si necesitas restaurar los datos de ejemplo, ejecuta estos scripts dentro del contenedor:

```bash
# Crear/actualizar el esquema y objetos
docker exec -i oracle-apex-demo sqlplus -s sys/Welcome12345@FREEPDB1 as sysdba < scripts/01_create_schema.sql

# Recargar los datos limpios
docker exec -i oracle-apex-demo sqlplus -s gestion_proyectos/Welcome12345@FREEPDB1 < scripts/03_load_data_clean.sql
```

## Crear tu primera aplicación APEX

1. Inicia sesión en `http://localhost:8080/ords/apex` con el workspace `GESTION_PROYECTOS` y usuario `ADMIN`.
2. Ve a **App Builder > Create**.
3. Elige **New Application**.
4. Nombra la aplicación: **Gestión de Proyectos**.
5. Agrega páginas desde las tablas existentes:
   - Empleados (`EMPLEADOS`)
   - Proyectos (`PROYECTOS`)
   - Asignaciones (`ASIGNACIONES_PROYECTO`)
   - Departamentos (`DEPARTAMENTOS`)
   - Cargos (`CARGOS`)
6. Clic en **Create Application**.
7. Ejecuta la aplicación para ver el resultado.

## Diagrama del modelo de datos

```text
DEPARTAMENTOS 1---* EMPLEADOS *---1 CARGOS
                   |
                   *---* ASIGNACIONES_PROYECTO *---* PROYECTOS
```

- Un empleado pertenece a un departamento y tiene un cargo.
- Un empleado puede estar asignado a varios proyectos.
- Un proyecto puede tener varios empleados asignados.

## Detener y reiniciar

Detener sin perder datos:

```bash
docker compose stop
```

Reiniciar:

```bash
docker compose start
```

> **Importante:** No uses `docker compose down -v` a menos que quieras borrar todos los datos, porque elimina los volúmenes persistentes.

## Solución de problemas

### APEX no responde en el puerto 8080

Espera unos minutos adicionales. La primera vez ORDS y APEX se inicializan. Revisa los logs:

```bash
docker logs -f ords-apex-demo
```

### Verificar que APEX responde

```bash
./check-apex.sh
```

### El contenedor Oracle no arranca

Verifica que tienes suficiente RAM y espacio en disco:

```bash
free -h
df -h
```

### Contraseña de ADMIN expirada

Conecta como SYS y restablece la contraseña del usuario APEX admin:

```bash
docker exec -it oracle-apex-demo sqlplus -s sys/Welcome12345@FREEPDB1 as sysdba
```

```sql
BEGIN
    APEX_INSTANCE_ADMIN.CREATE_OR_UPDATE_ADMIN_USER(
        p_username => 'ADMIN',
        p_password => 'NuevaContraseñaSegura#1',
        p_email => 'admin@example.com'
    );
END;
/
```

## Próximos pasos para tu portfolio

- Agregar un dashboard con gráficos de resumen (proyectos por estado, empleados por departamento).
- Crear una página de reporte interactivo con filtros dinámicos.
- Implementar autorizaciones por rol (administrador, gerente, empleado).
- Exportar la aplicación como archivo `.sql` y guardarla en este repositorio.
- Conectar APEX con RESTful Services para exponer datos a otras aplicaciones.

## Recursos de aprendizaje

- [Documentación oficial de Oracle APEX](https://docs.oracle.com/en/database/oracle/apex/)
- [Oracle APEX Learning Center](https://apex.oracle.com/en/learn/)
- [Oracle Database Free](https://www.oracle.com/database/free/)
