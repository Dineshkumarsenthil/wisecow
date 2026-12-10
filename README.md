# Wisecow on Kubernetes

App source: https://github.com/nyrahul/wisecow

## Contents
- `Dockerfile`: container image
- `k8s/`: Deployment, Service, TLS Ingress
- `.github/workflows/ci-cd.yml`: build, push and deploy
- `scripts/`: health checker and system monitor

## Run locally (kind)
```bash
kind create cluster --name wisecow
docker build -t wisecow:local .
kind load docker-image wisecow:local --name wisecow
kubectl apply -f k8s/deployment.yaml -f k8s/service.yaml
kubectl port-forward svc/wisecow-service 8081:80
```

## TLS
```bash
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml
kubectl label node wisecow-control-plane ingress-ready=true
kubectl wait -n ingress-nginx --for=condition=ready pod -l app.kubernetes.io/component=controller --timeout=300s
openssl req -x509 -nodes -days 365 -newkey rsa:2048 -keyout tls.key -out tls.crt -subj "/CN=wisecow.local" -addext "subjectAltName=DNS:wisecow.local"
kubectl create secret tls wisecow-tls --key tls.key --cert tls.crt
kubectl apply -f k8s/ingress.yaml
kubectl port-forward -n ingress-nginx svc/ingress-nginx-controller 8443:443
# in a second terminal
curl -kv --resolve wisecow.local:8443:127.0.0.1 https://wisecow.local:8443
```
The certificate is self-signed, for testing only.

## CI/CD
A push to `main` builds the image, pushes it to Docker Hub and deploys it to a temporary kind cluster in GitHub Actions. TLS is set up locally, not in the pipeline.

## Scripts
```bash
./scripts/health_check.sh http://localhost:8081
CPU_MAX=80 MEM_MAX=80 ./scripts/system_monitor.sh
```

## Screenshots
