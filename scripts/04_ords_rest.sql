-- Run connected as COMPRAS_APP (or SYS with CURRENT_SCHEMA = COMPRAS_APP)
SET DEFINE OFF

BEGIN
    ORDS.ENABLE_SCHEMA(
        p_enabled             => TRUE,
        p_schema              => 'COMPRAS_APP',
        p_url_mapping_type    => 'BASE_PATH',
        p_url_mapping_pattern => 'compras',
        p_auto_rest_auth      => FALSE
    );
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE NOT IN (-20001, -20999) THEN
            RAISE;
        END IF;
END;
/

BEGIN
    ORDS.DEFINE_MODULE(
        p_module_name    => 'ops',
        p_base_path      => '/ops/',
        p_items_per_page => 25,
        p_status         => 'PUBLISHED',
        p_comments       => 'Operational read APIs for purchase module'
    );
EXCEPTION
    WHEN OTHERS THEN
        -- module may already exist; continue to redefine templates/handlers
        NULL;
END;
/

BEGIN
    ORDS.DEFINE_TEMPLATE(p_module_name => 'ops', p_pattern => 'kpi');
EXCEPTION WHEN OTHERS THEN NULL;
END;
/

BEGIN
    ORDS.DEFINE_HANDLER(
        p_module_name    => 'ops',
        p_pattern        => 'kpi',
        p_method         => 'GET',
        p_source_type    => ORDS.source_type_query,
        p_items_per_page => 1,
        p_mimes_allowed  => 'application/json',
        p_source         => q'[
SELECT
    total_solicitudes,
    borradores,
    en_aprobacion,
    aprobadas,
    rechazadas,
    canceladas,
    monto_aprobado,
    ROUND(dias_promedio_pendiente, 2) AS dias_promedio_pendiente
FROM v_kpi_compras
]'
    );
END;
/

BEGIN
    ORDS.DEFINE_TEMPLATE(p_module_name => 'ops', p_pattern => 'bandeja');
EXCEPTION WHEN OTHERS THEN NULL;
END;
/

BEGIN
    ORDS.DEFINE_HANDLER(
        p_module_name    => 'ops',
        p_pattern        => 'bandeja',
        p_method         => 'GET',
        p_source_type    => ORDS.source_type_query,
        p_items_per_page => 50,
        p_mimes_allowed  => 'application/json',
        p_source         => q'[
SELECT
    numero_solicitud,
    solicitante,
    departamento,
    centro_costo,
    monto_estimado,
    prioridad,
    dias_abierta,
    aprobador
FROM v_bandeja_aprobaciones
ORDER BY dias_abierta DESC, monto_estimado DESC
]'
    );
END;
/

BEGIN
    ORDS.DEFINE_TEMPLATE(p_module_name => 'ops', p_pattern => 'presupuesto');
EXCEPTION WHEN OTHERS THEN NULL;
END;
/

BEGIN
    ORDS.DEFINE_HANDLER(
        p_module_name    => 'ops',
        p_pattern        => 'presupuesto',
        p_method         => 'GET',
        p_source_type    => ORDS.source_type_query,
        p_items_per_page => 25,
        p_mimes_allowed  => 'application/json',
        p_source         => q'[
SELECT
    codigo,
    nombre,
    presupuesto_anual,
    presupuesto_usado,
    disponible,
    pct_usado
FROM v_consumo_presupuesto
ORDER BY pct_usado DESC
]'
    );
END;
/

BEGIN
    ORDS.DEFINE_TEMPLATE(p_module_name => 'ops', p_pattern => 'solicitudes');
EXCEPTION WHEN OTHERS THEN NULL;
END;
/

BEGIN
    ORDS.DEFINE_HANDLER(
        p_module_name    => 'ops',
        p_pattern        => 'solicitudes',
        p_method         => 'GET',
        p_source_type    => ORDS.source_type_query,
        p_items_per_page => 50,
        p_mimes_allowed  => 'application/json',
        p_source         => q'[
SELECT
    s.numero_solicitud,
    s.fecha_solicitud,
    s.estado,
    s.prioridad,
    s.monto_estimado,
    s.motivo,
    e.nombres || ' ' || e.apellidos AS solicitante,
    cc.codigo AS centro_costo
FROM solicitudes_compra s
JOIN empleados_app e ON e.id_empleado = s.id_solicitante
JOIN centros_costo cc ON cc.id_centro_costo = s.id_centro_costo
ORDER BY s.fecha_solicitud DESC, s.id_solicitud DESC
]'
    );
END;
/

COMMIT;
