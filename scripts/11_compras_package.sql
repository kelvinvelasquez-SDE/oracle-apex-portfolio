-- =============================================================================
-- PKG_COMPRAS: lógica de negocio (flujo de aprobación + presupuesto + auditoría)
-- =============================================================================
ALTER SESSION SET CONTAINER = FREEPDB1;
ALTER SESSION SET CURRENT_SCHEMA = compras_app;

CREATE OR REPLACE PACKAGE pkg_compras AS
    PROCEDURE recalcular_monto(p_id_solicitud IN NUMBER);

    PROCEDURE crear_solicitud(
        p_id_solicitante    IN NUMBER,
        p_id_centro_costo   IN NUMBER,
        p_motivo            IN VARCHAR2,
        p_prioridad         IN VARCHAR2 DEFAULT 'MEDIA',
        p_fecha_requerida   IN DATE DEFAULT NULL,
        p_id_proveedor_pref IN NUMBER DEFAULT NULL,
        p_id_solicitud      OUT NUMBER,
        p_numero_solicitud  OUT VARCHAR2
    );

    PROCEDURE agregar_linea(
        p_id_solicitud    IN NUMBER,
        p_descripcion     IN VARCHAR2,
        p_cantidad        IN NUMBER,
        p_precio_unitario IN NUMBER,
        p_unidad          IN VARCHAR2 DEFAULT 'UND'
    );

    PROCEDURE enviar_a_aprobacion(
        p_id_solicitud IN NUMBER,
        p_usuario_app  IN VARCHAR2
    );

    PROCEDURE decidir_aprobacion(
        p_id_aprobacion IN NUMBER,
        p_decision      IN VARCHAR2, -- APROBADA | RECHAZADA
        p_comentario    IN VARCHAR2 DEFAULT NULL,
        p_usuario_app   IN VARCHAR2
    );

    PROCEDURE cancelar_solicitud(
        p_id_solicitud IN NUMBER,
        p_usuario_app  IN VARCHAR2,
        p_motivo       IN VARCHAR2
    );
END pkg_compras;
/

CREATE OR REPLACE PACKAGE BODY pkg_compras AS

    PROCEDURE registrar_auditoria(
        p_entidad     IN VARCHAR2,
        p_id_entidad  IN NUMBER,
        p_accion      IN VARCHAR2,
        p_usuario_app IN VARCHAR2,
        p_detalle     IN VARCHAR2
    ) IS
    BEGIN
        INSERT INTO auditoria_eventos (entidad, id_entidad, accion, usuario_app, detalle)
        VALUES (p_entidad, p_id_entidad, p_accion, p_usuario_app, p_detalle);
    END registrar_auditoria;

    FUNCTION siguiente_numero RETURN VARCHAR2 IS
        v_seq NUMBER;
    BEGIN
        SELECT NVL(MAX(TO_NUMBER(REGEXP_SUBSTR(numero_solicitud, '[0-9]+$'))), 0) + 1
        INTO v_seq
        FROM solicitudes_compra
        WHERE numero_solicitud LIKE 'SC-' || TO_CHAR(SYSDATE, 'YYYY') || '-%';

        RETURN 'SC-' || TO_CHAR(SYSDATE, 'YYYY') || '-' || LPAD(v_seq, 5, '0');
    END siguiente_numero;

    PROCEDURE recalcular_monto(p_id_solicitud IN NUMBER) IS
        v_total NUMBER;
    BEGIN
        SELECT NVL(SUM(subtotal), 0)
        INTO v_total
        FROM solicitud_detalle
        WHERE id_solicitud = p_id_solicitud;

        UPDATE solicitudes_compra
        SET monto_estimado = v_total,
            actualizado_en = SYSTIMESTAMP
        WHERE id_solicitud = p_id_solicitud;
    END recalcular_monto;

    PROCEDURE crear_solicitud(
        p_id_solicitante    IN NUMBER,
        p_id_centro_costo   IN NUMBER,
        p_motivo            IN VARCHAR2,
        p_prioridad         IN VARCHAR2 DEFAULT 'MEDIA',
        p_fecha_requerida   IN DATE DEFAULT NULL,
        p_id_proveedor_pref IN NUMBER DEFAULT NULL,
        p_id_solicitud      OUT NUMBER,
        p_numero_solicitud  OUT VARCHAR2
    ) IS
        v_activo CHAR(1);
    BEGIN
        SELECT activo INTO v_activo FROM empleados_app WHERE id_empleado = p_id_solicitante;
        IF v_activo != 'S' THEN
            RAISE_APPLICATION_ERROR(-20001, 'El solicitante no está activo.');
        END IF;

        SELECT activo INTO v_activo FROM centros_costo WHERE id_centro_costo = p_id_centro_costo;
        IF v_activo != 'S' THEN
            RAISE_APPLICATION_ERROR(-20002, 'El centro de costo no está activo.');
        END IF;

        p_numero_solicitud := siguiente_numero;

        INSERT INTO solicitudes_compra (
            numero_solicitud, id_solicitante, id_centro_costo, id_proveedor_pref,
            motivo, prioridad, fecha_requerida, estado
        ) VALUES (
            p_numero_solicitud, p_id_solicitante, p_id_centro_costo, p_id_proveedor_pref,
            p_motivo, NVL(p_prioridad, 'MEDIA'), p_fecha_requerida, 'BORRADOR'
        )
        RETURNING id_solicitud INTO p_id_solicitud;

        registrar_auditoria(
            'SOLICITUD', p_id_solicitud, 'CREAR',
            SYS_CONTEXT('USERENV', 'SESSION_USER'),
            'Solicitud creada: ' || p_numero_solicitud
        );
    END crear_solicitud;

    PROCEDURE agregar_linea(
        p_id_solicitud    IN NUMBER,
        p_descripcion     IN VARCHAR2,
        p_cantidad        IN NUMBER,
        p_precio_unitario IN NUMBER,
        p_unidad          IN VARCHAR2 DEFAULT 'UND'
    ) IS
        v_estado VARCHAR2(20);
        v_linea  NUMBER;
    BEGIN
        SELECT estado INTO v_estado
        FROM solicitudes_compra
        WHERE id_solicitud = p_id_solicitud
        FOR UPDATE;

        IF v_estado NOT IN ('BORRADOR') THEN
            RAISE_APPLICATION_ERROR(-20010, 'Solo se pueden editar líneas en estado BORRADOR.');
        END IF;

        SELECT NVL(MAX(linea), 0) + 1 INTO v_linea
        FROM solicitud_detalle
        WHERE id_solicitud = p_id_solicitud;

        INSERT INTO solicitud_detalle (
            id_solicitud, linea, descripcion, cantidad, unidad, precio_unitario
        ) VALUES (
            p_id_solicitud, v_linea, p_descripcion, p_cantidad, NVL(p_unidad, 'UND'), p_precio_unitario
        );

        recalcular_monto(p_id_solicitud);
    END agregar_linea;

    PROCEDURE enviar_a_aprobacion(
        p_id_solicitud IN NUMBER,
        p_usuario_app  IN VARCHAR2
    ) IS
        v_estado       VARCHAR2(20);
        v_monto        NUMBER;
        v_presupuesto  NUMBER;
        v_usado        NUMBER;
        v_lineas       NUMBER;
        v_aprobador_id NUMBER;
        v_limite       NUMBER;
        v_cc           NUMBER;
    BEGIN
        SELECT estado, monto_estimado, id_centro_costo
        INTO v_estado, v_monto, v_cc
        FROM solicitudes_compra
        WHERE id_solicitud = p_id_solicitud
        FOR UPDATE;

        IF v_estado != 'BORRADOR' THEN
            RAISE_APPLICATION_ERROR(-20020, 'Solo se pueden enviar solicitudes en BORRADOR.');
        END IF;

        SELECT COUNT(*) INTO v_lineas FROM solicitud_detalle WHERE id_solicitud = p_id_solicitud;
        IF v_lineas = 0 THEN
            RAISE_APPLICATION_ERROR(-20021, 'La solicitud no tiene líneas de detalle.');
        END IF;

        recalcular_monto(p_id_solicitud);

        SELECT monto_estimado INTO v_monto
        FROM solicitudes_compra
        WHERE id_solicitud = p_id_solicitud;

        SELECT presupuesto_anual, presupuesto_usado
        INTO v_presupuesto, v_usado
        FROM centros_costo
        WHERE id_centro_costo = v_cc
        FOR UPDATE;

        IF (v_usado + v_monto) > v_presupuesto THEN
            RAISE_APPLICATION_ERROR(
                -20022,
                'Presupuesto insuficiente. Disponible: ' ||
                TO_CHAR(v_presupuesto - v_usado, '999,999,990.00')
            );
        END IF;

        -- Aprobador: empleado con rol APROBADOR y límite >= monto
        BEGIN
            SELECT id_empleado, limite_aprobacion
            INTO v_aprobador_id, v_limite
            FROM (
                SELECT id_empleado, limite_aprobacion
                FROM empleados_app
                WHERE rol_app IN ('APROBADOR', 'ADMIN')
                  AND activo = 'S'
                  AND limite_aprobacion >= v_monto
                ORDER BY limite_aprobacion
            )
            WHERE ROWNUM = 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE_APPLICATION_ERROR(-20023, 'No hay aprobador con límite suficiente para este monto.');
        END;

        UPDATE solicitudes_compra
        SET estado = 'EN_APROBACION',
            actualizado_en = SYSTIMESTAMP
        WHERE id_solicitud = p_id_solicitud;

        INSERT INTO aprobaciones (id_solicitud, id_aprobador, nivel, decision)
        VALUES (p_id_solicitud, v_aprobador_id, 1, 'PENDIENTE');

        registrar_auditoria(
            'SOLICITUD', p_id_solicitud, 'ENVIAR_APROBACION', p_usuario_app,
            'Enviada a aprobación. Monto=' || v_monto || ' Aprobador=' || v_aprobador_id
        );
    END enviar_a_aprobacion;

    PROCEDURE decidir_aprobacion(
        p_id_aprobacion IN NUMBER,
        p_decision      IN VARCHAR2,
        p_comentario    IN VARCHAR2 DEFAULT NULL,
        p_usuario_app   IN VARCHAR2
    ) IS
        v_id_solicitud NUMBER;
        v_estado       VARCHAR2(20);
        v_decision     VARCHAR2(20);
        v_monto        NUMBER;
        v_cc           NUMBER;
    BEGIN
        IF p_decision NOT IN ('APROBADA', 'RECHAZADA') THEN
            RAISE_APPLICATION_ERROR(-20030, 'Decisión inválida. Use APROBADA o RECHAZADA.');
        END IF;

        SELECT a.id_solicitud, a.decision, s.estado, s.monto_estimado, s.id_centro_costo
        INTO v_id_solicitud, v_decision, v_estado, v_monto, v_cc
        FROM aprobaciones a
        JOIN solicitudes_compra s ON s.id_solicitud = a.id_solicitud
        WHERE a.id_aprobacion = p_id_aprobacion
        FOR UPDATE OF a.decision, s.estado;

        IF v_decision != 'PENDIENTE' THEN
            RAISE_APPLICATION_ERROR(-20031, 'Esta aprobación ya fue resuelta.');
        END IF;

        IF v_estado != 'EN_APROBACION' THEN
            RAISE_APPLICATION_ERROR(-20032, 'La solicitud no está en aprobación.');
        END IF;

        UPDATE aprobaciones
        SET decision = p_decision,
            comentario = p_comentario,
            fecha_decision = SYSTIMESTAMP
        WHERE id_aprobacion = p_id_aprobacion;

        IF p_decision = 'APROBADA' THEN
            UPDATE solicitudes_compra
            SET estado = 'APROBADA', actualizado_en = SYSTIMESTAMP
            WHERE id_solicitud = v_id_solicitud;

            UPDATE centros_costo
            SET presupuesto_usado = presupuesto_usado + v_monto
            WHERE id_centro_costo = v_cc;
        ELSE
            UPDATE solicitudes_compra
            SET estado = 'RECHAZADA', actualizado_en = SYSTIMESTAMP
            WHERE id_solicitud = v_id_solicitud;
        END IF;

        registrar_auditoria(
            'SOLICITUD', v_id_solicitud, 'DECIDIR_' || p_decision, p_usuario_app,
            NVL(p_comentario, 'Sin comentario')
        );
    END decidir_aprobacion;

    PROCEDURE cancelar_solicitud(
        p_id_solicitud IN NUMBER,
        p_usuario_app  IN VARCHAR2,
        p_motivo       IN VARCHAR2
    ) IS
        v_estado VARCHAR2(20);
        v_monto  NUMBER;
        v_cc     NUMBER;
    BEGIN
        SELECT estado, monto_estimado, id_centro_costo
        INTO v_estado, v_monto, v_cc
        FROM solicitudes_compra
        WHERE id_solicitud = p_id_solicitud
        FOR UPDATE;

        IF v_estado IN ('CANCELADA', 'ORDENADA') THEN
            RAISE_APPLICATION_ERROR(-20040, 'No se puede cancelar una solicitud en estado ' || v_estado);
        END IF;

        -- Si ya estaba aprobada, liberar presupuesto reservado
        IF v_estado = 'APROBADA' THEN
            UPDATE centros_costo
            SET presupuesto_usado = GREATEST(presupuesto_usado - v_monto, 0)
            WHERE id_centro_costo = v_cc;
        END IF;

        UPDATE solicitudes_compra
        SET estado = 'CANCELADA',
            observaciones = SUBSTR(NVL(observaciones, '') || ' | CANCEL: ' || p_motivo, 1, 1000),
            actualizado_en = SYSTIMESTAMP
        WHERE id_solicitud = p_id_solicitud;

        UPDATE aprobaciones
        SET decision = 'RECHAZADA',
            comentario = 'Cancelada: ' || p_motivo,
            fecha_decision = SYSTIMESTAMP
        WHERE id_solicitud = p_id_solicitud
          AND decision = 'PENDIENTE';

        registrar_auditoria('SOLICITUD', p_id_solicitud, 'CANCELAR', p_usuario_app, p_motivo);
    END cancelar_solicitud;

END pkg_compras;
/

-- Vistas operativas (lo que usa APEX / gerencia a diario)
CREATE OR REPLACE VIEW v_bandeja_aprobaciones AS
SELECT
    a.id_aprobacion,
    s.id_solicitud,
    s.numero_solicitud,
    s.fecha_solicitud,
    s.prioridad,
    s.monto_estimado,
    s.estado AS estado_solicitud,
    e.nombres || ' ' || e.apellidos AS solicitante,
    d.nombre AS departamento,
    cc.codigo AS centro_costo,
    ap.nombres || ' ' || ap.apellidos AS aprobador,
    a.decision,
    a.nivel,
    TRUNC(SYSDATE) - TRUNC(s.fecha_solicitud) AS dias_abierta
FROM aprobaciones a
JOIN solicitudes_compra s ON s.id_solicitud = a.id_solicitud
JOIN empleados_app e ON e.id_empleado = s.id_solicitante
JOIN departamentos d ON d.id_departamento = e.id_departamento
JOIN centros_costo cc ON cc.id_centro_costo = s.id_centro_costo
JOIN empleados_app ap ON ap.id_empleado = a.id_aprobador
WHERE a.decision = 'PENDIENTE'
  AND s.estado = 'EN_APROBACION';

CREATE OR REPLACE VIEW v_kpi_compras AS
SELECT
    COUNT(*) AS total_solicitudes,
    SUM(CASE WHEN estado = 'BORRADOR' THEN 1 ELSE 0 END) AS borradores,
    SUM(CASE WHEN estado = 'EN_APROBACION' THEN 1 ELSE 0 END) AS en_aprobacion,
    SUM(CASE WHEN estado = 'APROBADA' THEN 1 ELSE 0 END) AS aprobadas,
    SUM(CASE WHEN estado = 'RECHAZADA' THEN 1 ELSE 0 END) AS rechazadas,
    SUM(CASE WHEN estado = 'CANCELADA' THEN 1 ELSE 0 END) AS canceladas,
    NVL(SUM(CASE WHEN estado = 'APROBADA' THEN monto_estimado END), 0) AS monto_aprobado,
    NVL(AVG(CASE WHEN estado = 'EN_APROBACION'
                 THEN TRUNC(SYSDATE) - TRUNC(fecha_solicitud) END), 0) AS dias_promedio_pendiente
FROM solicitudes_compra;

CREATE OR REPLACE VIEW v_consumo_presupuesto AS
SELECT
    cc.codigo,
    cc.nombre,
    cc.presupuesto_anual,
    cc.presupuesto_usado,
    cc.presupuesto_anual - cc.presupuesto_usado AS disponible,
    ROUND((cc.presupuesto_usado / NULLIF(cc.presupuesto_anual, 0)) * 100, 2) AS pct_usado
FROM centros_costo cc
WHERE cc.activo = 'S';

COMMIT;
