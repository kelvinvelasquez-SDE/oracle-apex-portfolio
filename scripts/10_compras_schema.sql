-- =============================================================================
-- MÓDULO ENTERPRISE: Solicitudes de Compra con Flujo de Aprobación
-- Perfil: Oracle APEX Developer / PL/SQL Engineer
-- Caso de uso real: Purchase Requisition + Approval Workflow + Audit Trail
-- =============================================================================
ALTER SESSION SET CONTAINER = FREEPDB1;

BEGIN
    EXECUTE IMMEDIATE q'[
        CREATE USER compras_app IDENTIFIED BY Welcome12345
        DEFAULT TABLESPACE USERS
        TEMPORARY TABLESPACE TEMP
        QUOTA UNLIMITED ON USERS
    ]';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -1920 THEN RAISE; END IF;
END;
/

GRANT CREATE SESSION, CREATE TABLE, CREATE SEQUENCE, CREATE TRIGGER,
      CREATE VIEW, CREATE PROCEDURE, CREATE SYNONYM TO compras_app;

ALTER SESSION SET CURRENT_SCHEMA = compras_app;

-- -----------------------------------------------------------------------------
-- CATÁLOGOS
-- -----------------------------------------------------------------------------
BEGIN EXECUTE IMMEDIATE 'DROP TABLE auditoria_eventos CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE aprobaciones CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE solicitud_detalle CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE solicitudes_compra CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE proveedores CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE centros_costo CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE empleados_app CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE departamentos CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF; END;
/

CREATE TABLE departamentos (
    id_departamento   NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    codigo            VARCHAR2(20)  NOT NULL UNIQUE,
    nombre            VARCHAR2(120) NOT NULL,
    activo            CHAR(1) DEFAULT 'S' CHECK (activo IN ('S','N'))
);

CREATE TABLE centros_costo (
    id_centro_costo   NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    codigo            VARCHAR2(20)  NOT NULL UNIQUE,
    nombre            VARCHAR2(120) NOT NULL,
    presupuesto_anual NUMBER(14,2)  NOT NULL,
    presupuesto_usado NUMBER(14,2)  DEFAULT 0 NOT NULL,
    activo            CHAR(1) DEFAULT 'S' CHECK (activo IN ('S','N')),
    CONSTRAINT ck_presupuesto_ok CHECK (presupuesto_usado >= 0)
);

CREATE TABLE empleados_app (
    id_empleado       NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    codigo            VARCHAR2(20)  NOT NULL UNIQUE,
    nombres           VARCHAR2(80)  NOT NULL,
    apellidos         VARCHAR2(80)  NOT NULL,
    correo            VARCHAR2(150) NOT NULL UNIQUE,
    id_departamento   NUMBER NOT NULL REFERENCES departamentos(id_departamento),
    rol_app           VARCHAR2(20) NOT NULL
                      CHECK (rol_app IN ('SOLICITANTE','APROBADOR','COMPRAS','ADMIN')),
    limite_aprobacion NUMBER(14,2) DEFAULT 0,
    activo            CHAR(1) DEFAULT 'S' CHECK (activo IN ('S','N'))
);

CREATE TABLE proveedores (
    id_proveedor      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    codigo            VARCHAR2(20)  NOT NULL UNIQUE,
    razon_social      VARCHAR2(200) NOT NULL,
    nit               VARCHAR2(30),
    correo            VARCHAR2(150),
    telefono          VARCHAR2(40),
    pais              VARCHAR2(60) DEFAULT 'El Salvador',
    activo            CHAR(1) DEFAULT 'S' CHECK (activo IN ('S','N'))
);

CREATE TABLE solicitudes_compra (
    id_solicitud      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    numero_solicitud  VARCHAR2(30)  NOT NULL UNIQUE,
    id_solicitante    NUMBER NOT NULL REFERENCES empleados_app(id_empleado),
    id_centro_costo   NUMBER NOT NULL REFERENCES centros_costo(id_centro_costo),
    id_proveedor_pref NUMBER REFERENCES proveedores(id_proveedor),
    fecha_solicitud   DATE DEFAULT TRUNC(SYSDATE) NOT NULL,
    fecha_requerida   DATE,
    motivo            VARCHAR2(500) NOT NULL,
    prioridad         VARCHAR2(10) DEFAULT 'MEDIA'
                      CHECK (prioridad IN ('BAJA','MEDIA','ALTA','CRITICA')),
    estado            VARCHAR2(20) DEFAULT 'BORRADOR'
                      CHECK (estado IN (
                          'BORRADOR','ENVIADA','EN_APROBACION','APROBADA',
                          'RECHAZADA','CANCELADA','ORDENADA'
                      )),
    monto_estimado    NUMBER(14,2) DEFAULT 0 NOT NULL,
    moneda            VARCHAR2(3) DEFAULT 'USD' NOT NULL,
    observaciones     VARCHAR2(1000),
    creado_en         TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    actualizado_en    TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL
);

CREATE TABLE solicitud_detalle (
    id_detalle        NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_solicitud      NUMBER NOT NULL REFERENCES solicitudes_compra(id_solicitud) ON DELETE CASCADE,
    linea             NUMBER(4) NOT NULL,
    descripcion       VARCHAR2(300) NOT NULL,
    cantidad          NUMBER(12,2) NOT NULL CHECK (cantidad > 0),
    unidad            VARCHAR2(20) DEFAULT 'UND' NOT NULL,
    precio_unitario   NUMBER(14,2) NOT NULL CHECK (precio_unitario >= 0),
    subtotal          NUMBER(14,2) GENERATED ALWAYS AS (ROUND(cantidad * precio_unitario, 2)) VIRTUAL,
    CONSTRAINT uq_solicitud_linea UNIQUE (id_solicitud, linea)
);

CREATE TABLE aprobaciones (
    id_aprobacion     NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_solicitud      NUMBER NOT NULL REFERENCES solicitudes_compra(id_solicitud) ON DELETE CASCADE,
    id_aprobador      NUMBER NOT NULL REFERENCES empleados_app(id_empleado),
    nivel             NUMBER(2) DEFAULT 1 NOT NULL,
    decision          VARCHAR2(20) NOT NULL
                      CHECK (decision IN ('PENDIENTE','APROBADA','RECHAZADA')),
    comentario        VARCHAR2(500),
    fecha_decision    TIMESTAMP,
    creado_en         TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL
);

CREATE TABLE auditoria_eventos (
    id_evento         NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    entidad           VARCHAR2(40) NOT NULL,
    id_entidad        NUMBER NOT NULL,
    accion            VARCHAR2(40) NOT NULL,
    usuario_app       VARCHAR2(100),
    detalle           VARCHAR2(2000),
    fecha_evento      TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL
);

CREATE INDEX idx_sol_estado ON solicitudes_compra(estado);
CREATE INDEX idx_sol_solicitante ON solicitudes_compra(id_solicitante);
CREATE INDEX idx_sol_cc ON solicitudes_compra(id_centro_costo);
CREATE INDEX idx_sol_fecha ON solicitudes_compra(fecha_solicitud);
CREATE INDEX idx_apr_solicitud ON aprobaciones(id_solicitud, decision);
CREATE INDEX idx_aud_entidad ON auditoria_eventos(entidad, id_entidad);

COMMIT;
