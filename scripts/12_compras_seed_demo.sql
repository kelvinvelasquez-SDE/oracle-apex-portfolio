-- =============================================================================
-- Datos semilla + escenario demo realista (flujo completo)
-- =============================================================================
ALTER SESSION SET CONTAINER = FREEPDB1;
ALTER SESSION SET CURRENT_SCHEMA = compras_app;
SET SERVEROUTPUT ON SIZE UNLIMITED;

DELETE FROM auditoria_eventos;
DELETE FROM aprobaciones;
DELETE FROM solicitud_detalle;
DELETE FROM solicitudes_compra;
DELETE FROM proveedores;
DELETE FROM empleados_app;
DELETE FROM centros_costo;
DELETE FROM departamentos;
COMMIT;

INSERT INTO departamentos (codigo, nombre) VALUES ('TI', 'Tecnología');
INSERT INTO departamentos (codigo, nombre) VALUES ('FIN', 'Finanzas');
INSERT INTO departamentos (codigo, nombre) VALUES ('OPS', 'Operaciones');

INSERT INTO centros_costo (codigo, nombre, presupuesto_anual, presupuesto_usado)
VALUES ('CC-TI-2026', 'Centro Costo TI 2026', 50000, 12000);
INSERT INTO centros_costo (codigo, nombre, presupuesto_anual, presupuesto_usado)
VALUES ('CC-OPS-2026', 'Centro Costo Operaciones 2026', 80000, 25000);
INSERT INTO centros_costo (codigo, nombre, presupuesto_anual, presupuesto_usado)
VALUES ('CC-FIN-2026', 'Centro Costo Finanzas 2026', 30000, 5000);

INSERT INTO empleados_app (codigo, nombres, apellidos, correo, id_departamento, rol_app, limite_aprobacion)
SELECT 'E001', 'Carlos', 'Mendoza', 'cmendoza@empresa.com', id_departamento, 'SOLICITANTE', 0
FROM departamentos WHERE codigo = 'TI';

INSERT INTO empleados_app (codigo, nombres, apellidos, correo, id_departamento, rol_app, limite_aprobacion)
SELECT 'E002', 'Ana', 'López', 'alopez@empresa.com', id_departamento, 'APROBADOR', 10000
FROM departamentos WHERE codigo = 'FIN';

INSERT INTO empleados_app (codigo, nombres, apellidos, correo, id_departamento, rol_app, limite_aprobacion)
SELECT 'E003', 'María', 'García', 'mgarcia@empresa.com', id_departamento, 'ADMIN', 100000
FROM departamentos WHERE codigo = 'FIN';

INSERT INTO empleados_app (codigo, nombres, apellidos, correo, id_departamento, rol_app, limite_aprobacion)
SELECT 'E004', 'Pedro', 'Jiménez', 'pjimenez@empresa.com', id_departamento, 'COMPRAS', 0
FROM departamentos WHERE codigo = 'OPS';

INSERT INTO proveedores (codigo, razon_social, nit, correo, telefono)
VALUES ('P-ORCL', 'Oracle Latam Partners', '0614-000001-001-0', 'ventas@orcl-partner.com', '+503 2200-0000');
INSERT INTO proveedores (codigo, razon_social, nit, correo, telefono)
VALUES ('P-DELL', 'Dell Technologies SV', '0614-000002-001-0', 'cotizaciones@dell.sv', '+503 2200-1111');
INSERT INTO proveedores (codigo, razon_social, nit, correo, telefono)
VALUES ('P-LOCAL', 'Suministros Empresariales SA', '0614-000003-001-0', 'pedidos@suministros.sv', '+503 2200-2222');

COMMIT;

-- Escenario 1: EN_APROBACION (bandeja viva)
DECLARE
    v_id           NUMBER;
    v_numero       VARCHAR2(30);
    v_solicitante  NUMBER;
    v_cc           NUMBER;
    v_proveedor    NUMBER;
BEGIN
    SELECT id_empleado INTO v_solicitante FROM empleados_app WHERE codigo = 'E001';
    SELECT id_centro_costo INTO v_cc FROM centros_costo WHERE codigo = 'CC-TI-2026';
    SELECT id_proveedor INTO v_proveedor FROM proveedores WHERE codigo = 'P-DELL';

    pkg_compras.crear_solicitud(
        p_id_solicitante    => v_solicitante,
        p_id_centro_costo   => v_cc,
        p_motivo            => 'Renovación de laptops para equipo de desarrollo APEX',
        p_prioridad         => 'ALTA',
        p_fecha_requerida   => TRUNC(SYSDATE) + 15,
        p_id_proveedor_pref => v_proveedor,
        p_id_solicitud      => v_id,
        p_numero_solicitud  => v_numero
    );

    pkg_compras.agregar_linea(v_id, 'Laptop Dell Latitude 5540', 3, 1250);
    pkg_compras.agregar_linea(v_id, 'Docking Station WD19S', 3, 180);
    pkg_compras.agregar_linea(v_id, 'Monitor 27" USB-C', 3, 320);
    pkg_compras.enviar_a_aprobacion(v_id, 'cmendoza@empresa.com');
    DBMS_OUTPUT.PUT_LINE('Escenario 1 OK: ' || v_numero || ' (EN_APROBACION)');
END;
/

-- Escenario 2: APROBADA
DECLARE
    v_id           NUMBER;
    v_numero       VARCHAR2(30);
    v_apr          NUMBER;
    v_solicitante  NUMBER;
    v_cc           NUMBER;
    v_proveedor    NUMBER;
BEGIN
    SELECT id_empleado INTO v_solicitante FROM empleados_app WHERE codigo = 'E001';
    SELECT id_centro_costo INTO v_cc FROM centros_costo WHERE codigo = 'CC-TI-2026';
    SELECT id_proveedor INTO v_proveedor FROM proveedores WHERE codigo = 'P-ORCL';

    pkg_compras.crear_solicitud(
        p_id_solicitante    => v_solicitante,
        p_id_centro_costo   => v_cc,
        p_motivo            => 'Licencias Oracle APEX Training + material',
        p_prioridad         => 'MEDIA',
        p_fecha_requerida   => TRUNC(SYSDATE) + 30,
        p_id_proveedor_pref => v_proveedor,
        p_id_solicitud      => v_id,
        p_numero_solicitud  => v_numero
    );

    pkg_compras.agregar_linea(v_id, 'Curso oficial Oracle APEX (3 personas)', 3, 450);
    pkg_compras.enviar_a_aprobacion(v_id, 'cmendoza@empresa.com');

    SELECT id_aprobacion INTO v_apr
    FROM aprobaciones
    WHERE id_solicitud = v_id AND decision = 'PENDIENTE';

    pkg_compras.decidir_aprobacion(v_apr, 'APROBADA', 'Aprobado. Priorizar capacitación Q3.', 'alopez@empresa.com');
    DBMS_OUTPUT.PUT_LINE('Escenario 2 OK: ' || v_numero || ' (APROBADA)');
END;
/

-- Escenario 3: RECHAZADA
DECLARE
    v_id           NUMBER;
    v_numero       VARCHAR2(30);
    v_apr          NUMBER;
    v_solicitante  NUMBER;
    v_cc           NUMBER;
    v_proveedor    NUMBER;
BEGIN
    SELECT id_empleado INTO v_solicitante FROM empleados_app WHERE codigo = 'E001';
    SELECT id_centro_costo INTO v_cc FROM centros_costo WHERE codigo = 'CC-OPS-2026';
    SELECT id_proveedor INTO v_proveedor FROM proveedores WHERE codigo = 'P-LOCAL';

    pkg_compras.crear_solicitud(
        p_id_solicitante    => v_solicitante,
        p_id_centro_costo   => v_cc,
        p_motivo            => 'Mobiliario de oficina no planificado',
        p_prioridad         => 'BAJA',
        p_id_proveedor_pref => v_proveedor,
        p_id_solicitud      => v_id,
        p_numero_solicitud  => v_numero
    );

    pkg_compras.agregar_linea(v_id, 'Silla ergonómica ejecutiva', 10, 220);
    pkg_compras.enviar_a_aprobacion(v_id, 'cmendoza@empresa.com');

    SELECT id_aprobacion INTO v_apr
    FROM aprobaciones
    WHERE id_solicitud = v_id AND decision = 'PENDIENTE';

    pkg_compras.decidir_aprobacion(
        v_apr, 'RECHAZADA',
        'Fuera de plan anual. Reenviar en presupuesto 2027.',
        'alopez@empresa.com'
    );
    DBMS_OUTPUT.PUT_LINE('Escenario 3 OK: ' || v_numero || ' (RECHAZADA)');
END;
/

COMMIT;

PROMPT === KPI COMPRAS ===
SELECT * FROM v_kpi_compras;

PROMPT === BANDEJA APROBACIONES ===
SELECT numero_solicitud, solicitante, monto_estimado, prioridad, dias_abierta
FROM v_bandeja_aprobaciones;

PROMPT === CONSUMO PRESUPUESTO ===
SELECT codigo, presupuesto_anual, presupuesto_usado, disponible, pct_usado
FROM v_consumo_presupuesto
ORDER BY pct_usado DESC;
