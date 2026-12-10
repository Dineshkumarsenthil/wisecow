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
<img width="1919" height="1079" alt="Screenshot 2026-12-10 122514" src="https://github.com/user-attachments/assets/0a60fad0-1404-4eb5-b63d-dbaa10a61874" />
<img width="1918" height="1078" alt="Screenshot 2026-12-10 124207" src="https://github.com/user-attachments/assets/aaa7e484-1663-4240-a19c-af03263fd4d2" />
<img width="1918" height="1078" alt="Screenshot 2026-12-10 130542" src="https://github.com/user-attachments/assets/8d9179c5-ea36-4c93-afd3-1bca194a2258" />
<img width="1918" height="1071" alt="Screenshot 2026-12-10 130856" src="https://github.com/user-attachments/assets/ce028038-3b20-4cd6-8abc-53b0c75b5880" />



