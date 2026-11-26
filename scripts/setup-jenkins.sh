#!/usr/bin/env bash
set -euo pipefail

# Requiere Docker, Minikube iniciado con driver Docker y acceso a Internet.
NAME=jenkins
HELM_VERSION=v4.3.1
KUBECTL_VERSION=v1.35.1

docker info >/dev/null
docker network inspect minikube >/dev/null

if ! docker container inspect "$NAME" >/dev/null 2>&1; then
  docker run -d --name "$NAME" \
    -p 8080:8080 -p 50000:50000 \
    --group-add 0 \
    -v /var/run/docker.sock:/var/run/docker.sock \
    -v jenkins_home:/var/jenkins_home \
    jenkins/jenkins
else
  docker start "$NAME" >/dev/null
fi

# Instalar herramientas faltantes como root; Jenkins sigue ejecutándose como jenkins.
docker exec -i -u 0 "$NAME" sh -s -- "$HELM_VERSION" "$KUBECTL_VERSION" <<'INNER'
set -eu
helm_version=$1
kubectl_version=$2
apt-get update
apt-get install -y ca-certificates curl
if ! command -v docker >/dev/null 2>&1; then
  apt-get install -y docker.io
fi
case "$(uname -m)" in
  x86_64) arch=amd64 ;;
  aarch64) arch=arm64 ;;
  *) echo 'Arquitectura no soportada' >&2; exit 1 ;;
esac
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"
if ! command -v helm >/dev/null 2>&1; then
  curl -fsSLO "https://get.helm.sh/helm-${helm_version}-linux-${arch}.tar.gz"
  curl -fsSLO "https://get.helm.sh/helm-${helm_version}-linux-${arch}.tar.gz.sha256sum"
  sha256sum -c "helm-${helm_version}-linux-${arch}.tar.gz.sha256sum"
  tar -xzf "helm-${helm_version}-linux-${arch}.tar.gz"
  install -m 0755 "linux-${arch}/helm" /usr/local/bin/helm
fi
if ! command -v kubectl >/dev/null 2>&1; then
  curl -fsSLO "https://dl.k8s.io/release/${kubectl_version}/bin/linux/${arch}/kubectl"
  curl -fsSLO "https://dl.k8s.io/release/${kubectl_version}/bin/linux/${arch}/kubectl.sha256"
  printf '%s  kubectl\n' "$(cat kubectl.sha256)" | sha256sum -c -
  install -m 0755 kubectl /usr/local/bin/kubectl
fi
INNER

if [ "$(docker inspect -f '{{if index .NetworkSettings.Networks "minikube"}}yes{{end}}' "$NAME")" != yes ]; then
  docker network connect minikube "$NAME"
fi

docker exec "$NAME" docker info >/dev/null
docker exec "$NAME" helm version --short
docker exec "$NAME" kubectl version --client
printf '\nJenkins: http://localhost:8080\n'
printf 'En una instalación nueva, completar el asistente, plugins, job y credenciales.\n'
printf 'Configurar kubeconfig y RBAC para el despliegue antes de ejecutar el pipeline.\n'
