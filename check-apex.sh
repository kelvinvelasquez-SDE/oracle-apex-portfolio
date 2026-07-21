#!/bin/bash
set -e

echo "Verificando estado del contenedor Oracle..."
if docker ps | grep -q oracle-apex-demo; then
    echo "Contenedor en ejecución."
else
    echo "El contenedor oracle-apex-demo no está corriendo."
    exit 1
fi

echo ""
echo "Esperando que APEX/ORDS responda en http://localhost:8080/ords ..."
for i in {1..60}; do
    if curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/ords | grep -q "200\|301\|302"; then
        echo "APEX está disponible en http://localhost:8080/ords"
        exit 0
    fi
    echo "  intento $i/60..."
    sleep 5
done

echo "APEX no respondió a tiempo. Revisa los logs con: docker logs -f oracle-apex-demo"
exit 1
