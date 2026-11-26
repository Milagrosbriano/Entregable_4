#!/usr/bin/env bash
set -uo pipefail

helm uninstall gastos -n gestor-gastos
helm uninstall falco -n falco
helm uninstall kyverno -n kyverno
kubectl delete namespace gestor-gastos monitoring falco kyverno --ignore-not-found
echo "Listo. Para borrar tambien el cluster: minikube delete"
