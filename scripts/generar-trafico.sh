#!/usr/bin/env bash
set -euo pipefail
cantidad="${1:-30}"

kubectl port-forward -n gestor-gastos svc/gestor-gastos-frontend 18080:8080 >/dev/null &
pf=$!
trap 'kill $pf' EXIT
sleep 3

categorias=(Comida Transporte Ocio Servicios Otros)
for i in $(seq 1 "$cantidad"); do
    categoria=${categorias[$((RANDOM % 5))]}
    monto=$((RANDOM % 1900 + 100))
    curl -sf -X POST http://localhost:18080/api/gastos -H "Content-Type: application/json" \
        -d "{\"descripcion\":\"Gasto de prueba $i\",\"monto\":$monto,\"categoria\":\"$categoria\"}" >/dev/null
    curl -sf http://localhost:18080/api/gastos >/dev/null
    sleep 0.5
done
echo "Listo: $cantidad gastos creados"
