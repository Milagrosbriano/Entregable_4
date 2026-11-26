## Scripts

Los scripts están en la carpeta scripts/ y se ejecutan desde la raíz del repositorio, con bash (en Windows, con Git Bash o WSL). Requieren Docker Desktop abierto, minikube, kubectl y Helm.

1. `bash scripts/iniciar.sh`: inicia Minikube, construye las imágenes, instala Kyverno con sus políticas, despliega la aplicación con Helm, levanta Prometheus y Grafana con el dashboard e instala Falco.
2. `bash scripts/setup-jenkins.sh`: crea o inicia el contenedor de Jenkins con Docker, Helm y kubectl, y lo conecta a la red de Minikube. Jenkins queda en http://localhost:8080. En una instalación nueva hay que completar el asistente inicial, crear el job del pipeline y cargar las credenciales snyk-token, dockerhub-jenkins y gastos-helm-kubeconfig.
3. `bash scripts/generar-trafico.sh`: crea 30 gastos de prueba para que el dashboard de Grafana muestre datos. Acepta otra cantidad como parámetro, por ejemplo `bash scripts/generar-trafico.sh 50`.
4. `bash scripts/limpiar.sh`: desinstala la aplicación, Kyverno, Falco y el monitoreo, y borra sus namespaces. Para borrar también el clúster: `minikube delete`.

Para abrir la aplicación: `kubectl port-forward -n gestor-gastos svc/gestor-gastos-frontend 8081:8080` y entrar a http://localhost:8081. Se usa el puerto 8081 porque Jenkins ocupa el 8080.

El informe técnico final está en Reporte técnico final.