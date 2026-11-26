Set-Location (Join-Path $PSScriptRoot "..")

function Paso($comando) {
    Invoke-Expression $comando
    if ($LASTEXITCODE -ne 0) { throw "Fallo: $comando" }
}

minikube status *> $null
if ($LASTEXITCODE -ne 0) { Paso "minikube start" }

Paso "docker build -t gestor-gastos-backend:v1 ./gestor-gastos-backend"
Paso "docker build -t gestor-gastos-frontend:v1 ./gestor-gastos-frontend"
Paso "minikube image load gestor-gastos-backend:v1"
Paso "minikube image load gestor-gastos-frontend:v1"

Paso "helm repo add kyverno https://kyverno.github.io/kyverno/ --force-update"
Paso "helm repo add falcosecurity https://falcosecurity.github.io/charts --force-update"
Paso "helm repo update"

Paso "helm upgrade --install kyverno kyverno/kyverno -n kyverno --create-namespace --wait"
Paso "kubectl apply -f seguridad/kyverno/politicas/"

Paso "helm upgrade --install gastos ./helm-chart -n gestor-gastos --create-namespace -f helm-chart/values-dev.yaml --wait"

Paso "kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -"
Paso "kubectl apply -f gestor-gastos-backend/k8s/monitoring/"
Paso "kubectl create configmap grafana-dashboard -n monitoring --from-file=gestor-gastos.json=grafana/dashboard.json --dry-run=client -o yaml | kubectl apply -f -"
Paso "kubectl rollout restart deployment/grafana -n monitoring"
Paso "kubectl rollout status deployment/grafana -n monitoring --timeout=180s"
Paso "kubectl rollout status deployment/prometheus -n monitoring --timeout=180s"

Paso "helm upgrade --install falco falcosecurity/falco -n falco --create-namespace --set driver.kind=modern_ebpf --set tty=true --wait"

kubectl get pods -A
"Listo. Para abrir la app: kubectl port-forward -n gestor-gastos svc/gestor-gastos-frontend 8080:8080"
