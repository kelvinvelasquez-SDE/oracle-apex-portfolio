ALTER SESSION SET CURRENT_SCHEMA = gestion_proyectos;

-- Truncar tablas para reiniciar desde cero
TRUNCATE TABLE asignaciones_proyecto;
TRUNCATE TABLE empleados;
TRUNCATE TABLE proyectos;
TRUNCATE TABLE cargos;
TRUNCATE TABLE departamentos;

-- Reiniciar secuencias de identidad
BEGIN
    FOR seq IN (
        SELECT sequence_name FROM user_sequences
        WHERE sequence_name LIKE 'ISEQ%'
    ) LOOP
        EXECUTE IMMEDIATE 'ALTER SEQUENCE ' || seq.sequence_name || ' RESTART START WITH 1';
    END LOOP;
END;
/

-- Departamentos
INSERT INTO departamentos (nombre, ubicacion) VALUES ('Tecnología', 'Edificio A');
INSERT INTO departamentos (nombre, ubicacion) VALUES ('Recursos Humanos', 'Edificio B');
INSERT INTO departamentos (nombre, ubicacion) VALUES ('Finanzas', 'Edificio C');
INSERT INTO departamentos (nombre, ubicacion) VALUES ('Ventas', 'Edificio A');

-- Cargos
INSERT INTO cargos (titulo, salario_minimo, salario_maximo) VALUES ('Desarrollador Junior', 800, 1500);
INSERT INTO cargos (titulo, salario_minimo, salario_maximo) VALUES ('Desarrollador Senior', 2000, 4000);
INSERT INTO cargos (titulo, salario_minimo, salario_maximo) VALUES ('Analista de Negocio', 1500, 3000);
INSERT INTO cargos (titulo, salario_minimo, salario_maximo) VALUES ('DBA', 2500, 5000);
INSERT INTO cargos (titulo, salario_minimo, salario_maximo) VALUES ('Gerente de Proyecto', 3000, 6000);

-- Empleados (usando subqueries para obtener IDs correctos)
INSERT INTO empleados (nombres, apellidos, correo, fecha_contratacion, salario, id_departamento, id_cargo, activo)
VALUES ('Carlos', 'Mendoza', 'cmendoza@empresa.com', DATE '2021-03-15', 2500,
        (SELECT id_departamento FROM departamentos WHERE nombre = 'Tecnología'),
        (SELECT id_cargo FROM cargos WHERE titulo = 'Desarrollador Senior'), 'S');

INSERT INTO empleados (nombres, apellidos, correo, fecha_contratacion, salario, id_departamento, id_cargo, activo)
VALUES ('Ana', 'López', 'alopez@empresa.com', DATE '2020-07-10', 4500,
        (SELECT id_departamento FROM departamentos WHERE nombre = 'Tecnología'),
        (SELECT id_cargo FROM cargos WHERE titulo = 'DBA'), 'S');

INSERT INTO empleados (nombres, apellidos, correo, fecha_contratacion, salario, id_departamento, id_cargo, activo)
VALUES ('Luis', 'Hernández', 'lhernandez@empresa.com', DATE '2022-01-20', 1200,
        (SELECT id_departamento FROM departamentos WHERE nombre = 'Tecnología'),
        (SELECT id_cargo FROM cargos WHERE titulo = 'Desarrollador Junior'), 'S');

INSERT INTO empleados (nombres, apellidos, correo, fecha_contratacion, salario, id_departamento, id_cargo, activo)
VALUES ('María', 'García', 'mgarcia@empresa.com', DATE '2019-11-05', 3200,
        (SELECT id_departamento FROM departamentos WHERE nombre = 'Recursos Humanos'),
        (SELECT id_cargo FROM cargos WHERE titulo = 'Gerente de Proyecto'), 'S');

INSERT INTO empleados (nombres, apellidos, correo, fecha_contratacion, salario, id_departamento, id_cargo, activo)
VALUES ('Pedro', 'Jiménez', 'pjimenez@empresa.com', DATE '2023-04-12', 1800,
        (SELECT id_departamento FROM departamentos WHERE nombre = 'Finanzas'),
        (SELECT id_cargo FROM cargos WHERE titulo = 'Analista de Negocio'), 'S');

INSERT INTO empleados (nombres, apellidos, correo, fecha_contratacion, salario, id_departamento, id_cargo, activo)
VALUES ('Sofía', 'Ramírez', 'sramirez@empresa.com', DATE '2021-09-30', 2200,
        (SELECT id_departamento FROM departamentos WHERE nombre = 'Ventas'),
        (SELECT id_cargo FROM cargos WHERE titulo = 'Analista de Negocio'), 'S');

-- Proyectos
INSERT INTO proyectos (nombre, descripcion, fecha_inicio, fecha_fin, estado, presupuesto)
VALUES ('Migración a Oracle Cloud', 'Migración de sistemas legacy a infraestructura Oracle Cloud', DATE '2024-01-15', DATE '2024-12-31', 'EN PROGRESO', 150000);

INSERT INTO proyectos (nombre, descripcion, fecha_inicio, fecha_fin, estado, presupuesto)
VALUES ('App de Gestión de Inventarios', 'Aplicación APEX para control de inventario', DATE '2024-03-01', DATE '2024-09-30', 'PLANIFICADO', 45000);

INSERT INTO proyectos (nombre, descripcion, fecha_inicio, fecha_fin, estado, presupuesto)
VALUES ('Data Warehouse Corporativo', 'Consolidación de datos en Oracle Analytics', DATE '2023-06-01', DATE '2024-06-30', 'COMPLETADO', 200000);

INSERT INTO proyectos (nombre, descripcion, fecha_inicio, fecha_fin, estado, presupuesto)
VALUES ('Portal de Clientes', 'Portal web para autogestión de clientes', DATE '2024-05-15', NULL, 'PLANIFICADO', 75000);

-- Asignaciones (usando subqueries para obtener IDs correctos)
INSERT INTO asignaciones_proyecto (id_empleado, id_proyecto, horas_asignadas, rol_en_proyecto)
VALUES ((SELECT id_empleado FROM empleados WHERE correo = 'cmendoza@empresa.com'),
        (SELECT id_proyecto FROM proyectos WHERE nombre = 'Migración a Oracle Cloud'),
        40, 'Desarrollador Backend');

INSERT INTO asignaciones_proyecto (id_empleado, id_proyecto, horas_asignadas, rol_en_proyecto)
VALUES ((SELECT id_empleado FROM empleados WHERE correo = 'alopez@empresa.com'),
        (SELECT id_proyecto FROM proyectos WHERE nombre = 'Migración a Oracle Cloud'),
        20, 'DBA Lead');

INSERT INTO asignaciones_proyecto (id_empleado, id_proyecto, horas_asignadas, rol_en_proyecto)
VALUES ((SELECT id_empleado FROM empleados WHERE correo = 'lhernandez@empresa.com'),
        (SELECT id_proyecto FROM proyectos WHERE nombre = 'Migración a Oracle Cloud'),
        40, 'Desarrollador Frontend');

INSERT INTO asignaciones_proyecto (id_empleado, id_proyecto, horas_asignadas, rol_en_proyecto)
VALUES ((SELECT id_empleado FROM empleados WHERE correo = 'mgarcia@empresa.com'),
        (SELECT id_proyecto FROM proyectos WHERE nombre = 'App de Gestión de Inventarios'),
        30, 'Gerente de Proyecto');

INSERT INTO asignaciones_proyecto (id_empleado, id_proyecto, horas_asignadas, rol_en_proyecto)
VALUES ((SELECT id_empleado FROM empleados WHERE correo = 'pjimenez@empresa.com'),
        (SELECT id_proyecto FROM proyectos WHERE nombre = 'App de Gestión de Inventarios'),
        25, 'Analista de Negocio');

INSERT INTO asignaciones_proyecto (id_empleado, id_proyecto, horas_asignadas, rol_en_proyecto)
VALUES ((SELECT id_empleado FROM empleados WHERE correo = 'alopez@empresa.com'),
        (SELECT id_proyecto FROM proyectos WHERE nombre = 'Data Warehouse Corporativo'),
        15, 'DBA');

COMMIT;
