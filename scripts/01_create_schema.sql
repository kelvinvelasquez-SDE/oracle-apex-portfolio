ALTER SESSION SET CONTAINER = FREEPDB1;

-- Crear usuario de aplicación si no existe
BEGIN
    EXECUTE IMMEDIATE 'CREATE USER gestion_proyectos IDENTIFIED BY Welcome12345 DEFAULT TABLESPACE USERS QUOTA UNLIMITED ON USERS TEMPORARY TABLESPACE TEMP';
    EXECUTE IMMEDIATE 'GRANT CREATE SESSION, CREATE TABLE, CREATE SEQUENCE, CREATE TRIGGER, CREATE VIEW, CREATE PROCEDURE, CREATE SYNONYM TO gestion_proyectos';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -01920 THEN -- user already exists
            RAISE;
        END IF;
END;
/

ALTER SESSION SET CURRENT_SCHEMA = gestion_proyectos;

-- Crear tablas solo si no existen
BEGIN
    EXECUTE IMMEDIATE 'CREATE TABLE departamentos (
        id_departamento NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
        nombre VARCHAR2(100) NOT NULL,
        ubicacion VARCHAR2(100),
        fecha_creacion DATE DEFAULT SYSDATE
    )';
EXCEPTION
    WHEN OTHERS THEN IF SQLCODE != -00955 THEN RAISE; END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'CREATE TABLE cargos (
        id_cargo NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
        titulo VARCHAR2(100) NOT NULL,
        salario_minimo NUMBER(12,2),
        salario_maximo NUMBER(12,2)
    )';
EXCEPTION
    WHEN OTHERS THEN IF SQLCODE != -00955 THEN RAISE; END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'CREATE TABLE empleados (
        id_empleado NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
        nombres VARCHAR2(100) NOT NULL,
        apellidos VARCHAR2(100) NOT NULL,
        correo VARCHAR2(100) UNIQUE NOT NULL,
        fecha_contratacion DATE NOT NULL,
        salario NUMBER(12,2) NOT NULL,
        id_departamento NUMBER REFERENCES departamentos(id_departamento),
        id_cargo NUMBER REFERENCES cargos(id_cargo),
        activo CHAR(1) DEFAULT ''S'' CHECK (activo IN (''S'',''N''))
    )';
EXCEPTION
    WHEN OTHERS THEN IF SQLCODE != -00955 THEN RAISE; END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'CREATE TABLE proyectos (
        id_proyecto NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
        nombre VARCHAR2(150) NOT NULL,
        descripcion VARCHAR2(4000),
        fecha_inicio DATE NOT NULL,
        fecha_fin DATE,
        estado VARCHAR2(20) DEFAULT ''PLANIFICADO'' CHECK (estado IN (''PLANIFICADO'',''EN PROGRESO'',''COMPLETADO'',''CANCELADO'')),
        presupuesto NUMBER(14,2)
    )';
EXCEPTION
    WHEN OTHERS THEN IF SQLCODE != -00955 THEN RAISE; END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'CREATE TABLE asignaciones_proyecto (
        id_asignacion NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
        id_empleado NUMBER NOT NULL REFERENCES empleados(id_empleado),
        id_proyecto NUMBER NOT NULL REFERENCES proyectos(id_proyecto),
        horas_asignadas NUMBER(5,2) NOT NULL,
        rol_en_proyecto VARCHAR2(50),
        fecha_asignacion DATE DEFAULT SYSDATE,
        CONSTRAINT uq_emp_proy UNIQUE (id_empleado, id_proyecto)
    )';
EXCEPTION
    WHEN OTHERS THEN IF SQLCODE != -00955 THEN RAISE; END IF;
END;
/

-- Índices
CREATE INDEX idx_empleados_depto ON empleados(id_departamento);
CREATE INDEX idx_empleados_cargo ON empleados(id_cargo);
CREATE INDEX idx_asignaciones_proyecto ON asignaciones_proyecto(id_proyecto);
CREATE INDEX idx_asignaciones_empleado ON asignaciones_proyecto(id_empleado);

-- Insertar datos solo si las tablas están vacías
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM departamentos;
    IF v_count = 0 THEN
        INSERT ALL
            INTO departamentos (nombre, ubicacion) VALUES ('Tecnología', 'Edificio A')
            INTO departamentos (nombre, ubicacion) VALUES ('Recursos Humanos', 'Edificio B')
            INTO departamentos (nombre, ubicacion) VALUES ('Finanzas', 'Edificio C')
            INTO departamentos (nombre, ubicacion) VALUES ('Ventas', 'Edificio A')
        SELECT 1 FROM dual;
    END IF;
END;
/

DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM cargos;
    IF v_count = 0 THEN
        INSERT ALL
            INTO cargos (titulo, salario_minimo, salario_maximo) VALUES ('Desarrollador Junior', 800, 1500)
            INTO cargos (titulo, salario_minimo, salario_maximo) VALUES ('Desarrollador Senior', 2000, 4000)
            INTO cargos (titulo, salario_minimo, salario_maximo) VALUES ('Analista de Negocio', 1500, 3000)
            INTO cargos (titulo, salario_minimo, salario_maximo) VALUES ('DBA', 2500, 5000)
            INTO cargos (titulo, salario_minimo, salario_maximo) VALUES ('Gerente de Proyecto', 3000, 6000)
        SELECT 1 FROM dual;
    END IF;
END;
/

DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM empleados;
    IF v_count = 0 THEN
        INSERT ALL
            INTO empleados (nombres, apellidos, correo, fecha_contratacion, salario, id_departamento, id_cargo, activo) VALUES ('Carlos', 'Mendoza', 'cmendoza@empresa.com', DATE '2021-03-15', 2500, 1, 2, 'S')
            INTO empleados (nombres, apellidos, correo, fecha_contratacion, salario, id_departamento, id_cargo, activo) VALUES ('Ana', 'López', 'alopez@empresa.com', DATE '2020-07-10', 4500, 1, 4, 'S')
            INTO empleados (nombres, apellidos, correo, fecha_contratacion, salario, id_departamento, id_cargo, activo) VALUES ('Luis', 'Hernández', 'lhernandez@empresa.com', DATE '2022-01-20', 1200, 1, 1, 'S')
            INTO empleados (nombres, apellidos, correo, fecha_contratacion, salario, id_departamento, id_cargo, activo) VALUES ('María', 'García', 'mgarcia@empresa.com', DATE '2019-11-05', 3200, 2, 5, 'S')
            INTO empleados (nombres, apellidos, correo, fecha_contratacion, salario, id_departamento, id_cargo, activo) VALUES ('Pedro', 'Jiménez', 'pjimenez@empresa.com', DATE '2023-04-12', 1800, 3, 3, 'S')
            INTO empleados (nombres, apellidos, correo, fecha_contratacion, salario, id_departamento, id_cargo, activo) VALUES ('Sofía', 'Ramírez', 'sramirez@empresa.com', DATE '2021-09-30', 2200, 4, 3, 'S')
        SELECT 1 FROM dual;
    END IF;
END;
/

DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM proyectos;
    IF v_count = 0 THEN
        INSERT ALL
            INTO proyectos (nombre, descripcion, fecha_inicio, fecha_fin, estado, presupuesto) VALUES ('Migración a Oracle Cloud', 'Migración de sistemas legacy a infraestructura Oracle Cloud', DATE '2024-01-15', DATE '2024-12-31', 'EN PROGRESO', 150000)
            INTO proyectos (nombre, descripcion, fecha_inicio, fecha_fin, estado, presupuesto) VALUES ('App de Gestión de Inventarios', 'Aplicación APEX para control de inventario', DATE '2024-03-01', DATE '2024-09-30', 'PLANIFICADO', 45000)
            INTO proyectos (nombre, descripcion, fecha_inicio, fecha_fin, estado, presupuesto) VALUES ('Data Warehouse Corporativo', 'Consolidación de datos en Oracle Analytics', DATE '2023-06-01', DATE '2024-06-30', 'COMPLETADO', 200000)
            INTO proyectos (nombre, descripcion, fecha_inicio, fecha_fin, estado, presupuesto) VALUES ('Portal de Clientes', 'Portal web para autogestión de clientes', DATE '2024-05-15', NULL, 'PLANIFICADO', 75000)
        SELECT 1 FROM dual;
    END IF;
END;
/

DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM asignaciones_proyecto;
    IF v_count = 0 THEN
        INSERT ALL
            INTO asignaciones_proyecto (id_empleado, id_proyecto, horas_asignadas, rol_en_proyecto) VALUES (1, 1, 40, 'Desarrollador Backend')
            INTO asignaciones_proyecto (id_empleado, id_proyecto, horas_asignadas, rol_en_proyecto) VALUES (2, 1, 20, 'DBA Lead')
            INTO asignaciones_proyecto (id_empleado, id_proyecto, horas_asignadas, rol_en_proyecto) VALUES (3, 1, 40, 'Desarrollador Frontend')
            INTO asignaciones_proyecto (id_empleado, id_proyecto, horas_asignadas, rol_en_proyecto) VALUES (4, 2, 30, 'Gerente de Proyecto')
            INTO asignaciones_proyecto (id_empleado, id_proyecto, horas_asignadas, rol_en_proyecto) VALUES (5, 2, 25, 'Analista de Negocio')
            INTO asignaciones_proyecto (id_empleado, id_proyecto, horas_asignadas, rol_en_proyecto) VALUES (2, 3, 15, 'DBA')
        SELECT 1 FROM dual;
    END IF;
END;
/

COMMIT;

-- Vistas
CREATE OR REPLACE VIEW v_resumen_proyectos AS
SELECT
    p.id_proyecto,
    p.nombre AS proyecto,
    p.estado,
    COUNT(DISTINCT ap.id_empleado) AS total_empleados,
    SUM(ap.horas_asignadas) AS total_horas
FROM proyectos p
LEFT JOIN asignaciones_proyecto ap ON p.id_proyecto = ap.id_proyecto
GROUP BY p.id_proyecto, p.nombre, p.estado;

CREATE OR REPLACE VIEW v_empleados_completo AS
SELECT
    e.id_empleado,
    e.nombres || ' ' || e.apellidos AS nombre_completo,
    e.correo,
    e.salario,
    d.nombre AS departamento,
    c.titulo AS cargo,
    e.activo
FROM empleados e
JOIN departamentos d ON e.id_departamento = d.id_departamento
JOIN cargos c ON e.id_cargo = c.id_cargo;

-- Procedimiento simple de reporte
CREATE OR REPLACE PROCEDURE sp_resumen_salarios(p_id_departamento IN NUMBER) AS
    v_total NUMBER;
    v_promedio NUMBER;
    v_cantidad NUMBER;
BEGIN
    SELECT COUNT(*), SUM(salario), AVG(salario)
    INTO v_cantidad, v_total, v_promedio
    FROM empleados
    WHERE id_departamento = p_id_departamento AND activo = 'S';

    DBMS_OUTPUT.PUT_LINE('Empleados: ' || v_cantidad);
    DBMS_OUTPUT.PUT_LINE('Total salarios: ' || v_total);
    DBMS_OUTPUT.PUT_LINE('Promedio salario: ' || ROUND(v_promedio, 2));
END;
/

COMMIT;
