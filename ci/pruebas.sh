#!/bin/sh
# Pruebas de integración de la API y la base de datos.
# Las ejecuta GitHub Actions (.github/workflows/ci.yml) y también se pueden correr en local.
#
# Variables:
#   API_URL    Dirección de la API (por defecto http://localhost:5000)
#   CI_NOMBRE  Nombre del usuario de prueba que se crea (por defecto CI)

set -eu

URL="${API_URL:-http://localhost:5000}"
NOMBRE="${CI_NOMBRE:-CI}"

echo "Esperando a que la API y la base de datos respondan en $URL ..."
intentos=0
until curl -fsS "$URL/usuarios" > /dev/null 2>&1; do
  intentos=$((intentos + 1))
  if [ "$intentos" -ge 30 ]; then
    echo "ERROR: la API no respondió después de 30 intentos"
    exit 1
  fi
  sleep 2
done

echo "--- 1. GET /health: la API está activa"
curl -fsS "$URL/health"
echo

echo "--- 2. GET /usuarios: la API lee de PostgreSQL"
curl -fsS "$URL/usuarios" | tee /tmp/usuarios.json
echo
grep -q "Pablo" /tmp/usuarios.json

echo "--- 3. POST /usuarios: la API escribe en PostgreSQL"
curl -fsS -X POST "$URL/usuarios" \
  -H "Content-Type: application/json" \
  -d "{\"nombre\":\"$NOMBRE\",\"apellido\":\"Pipeline\",\"edad\":30,\"sexo\":\"M\"}"
echo

echo "--- 4. GET /usuarios: el registro nuevo quedó guardado"
curl -fsS "$URL/usuarios" | grep -q "\"nombre\":\"$NOMBRE\""

echo "Pruebas superadas"
