#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

minikube status >/dev/null 2>&1 || minikube start

docker build -t gestor-gastos-backend:v1 ./gestor-gastos-backend
docker build -t gestor-gastos-frontend:v1 ./gestor-gastos-frontend
minikube image load gestor-gastos-backend:v1
minikube image load gestor-gastos-frontend:v1

helm repo add kyverno https://kyverno.github.io/kyverno/ --force-update
helm repo add falcosecurity https://falcosecurity.github.io/charts --force-update
helm repo update

helm upgrade --install kyverno kyverno/kyverno -n kyverno --create-namespace --wait
kubectl apply -f seguridad/kyverno/politicas/

helm upgrade --install gastos ./helm-chart -n gestor-gastos --create-namespace -f helm-chart/values-dev.yaml --wait

kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f gestor-gastos-backend/k8s/monitoring/
kubectl create configmap grafana-dashboard -n monitoring --from-file=gestor-gastos.json=grafana/dashboard.json --dry-run=client -o yaml | kubectl apply -f -
kubectl rollout restart deployment/grafana -n monitoring
kubectl rollout status deployment/grafana -n monitoring --timeout=180s
kubectl rollout status deployment/prometheus -n monitoring --timeout=180s

helm upgrade --install falco falcosecurity/falco -n falco --create-namespace --set driver.kind=modern_ebpf --set tty=true --wait

kubectl get pods -A
echo "Listo. Para abrir la app: kubectl port-forward -n gestor-gastos svc/gestor-gastos-frontend 8080:8080"
