# Kubernetes Deployment Guide

Manifests live in [`k8s/`](../k8s/):
- `namespace.yaml` — dedicated `task-api` namespace
- `configmap.yaml` — non-secret runtime environment variables
- `secret.yaml` — safe placeholder template only (no real credentials)
- `deployment.yaml` — 2 replicas, non-root UID `10001`, read-only rootfs, `/tmp` `emptyDir`, probes (`/health/readiness`, `/health/liveness`), CPU/memory requests & limits, rolling update
- `service.yaml` — `ClusterIP` service on port `80` → container port `8080`
- `ingress.yaml` — NGINX Ingress rule for `task-api.local`

## Option A: Minikube
```bash
# 1. Start cluster
minikube start --cpus=2 --memory=4096
minikube addons enable ingress

# 2. Build & load local image into Minikube
docker build -t ghcr.io/med-daoud/devops-project:latest .
minikube image load ghcr.io/med-daoud/devops-project:latest
```

## Option B: Kind
```bash
# 1. Create cluster
kind create cluster --name devops-project

# 2. Build & load local image into Kind
docker build -t ghcr.io/med-daoud/devops-project:latest .
kind load docker-image ghcr.io/med-daoud/devops-project:latest --name devops-project
```

## Deploy, Inspect, Scale & Remove

```bash
# Deploy manifests (replace secret.yaml with real out-of-band secret in production)
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/service.yaml
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/ingress.yaml

# Wait for rollout
kubectl -n task-api rollout status deployment/task-api --timeout=120s

# Check pods, services, and ingress
kubectl -n task-api get pods -o wide
kubectl -n task-api get svc,ingress

# Inspect logs
kubectl -n task-api logs -l app.kubernetes.io/name=task-api --tail=100 -f

# Access the API via port-forward
kubectl -n task-api port-forward svc/task-api 8080:80
# In another terminal:
curl http://localhost:8080/health
curl http://localhost:8080/tasks

# Scale replicas
kubectl -n task-api scale deployment/task-api --replicas=3
kubectl -n task-api get pods

# Remove the deployment (and namespace)
kubectl delete -f k8s/
```

## Optional CI/CD Automated Deployment
In GitHub Repository Settings:
- Add **Variable** `K8S_DEPLOY_ENABLED` = `true`
- Add **Secret** `KUBECONFIG_B64` = base64-encoded kubeconfig for your target cluster
- Pushes to `main` will then roll out the exact SHA-tagged image automatically.
