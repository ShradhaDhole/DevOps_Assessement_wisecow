# Wisecow on Kubernetes

Based on https://github.com/nyrahul/wisecow (app source unchanged, Apache-2.0).

| Path | Purpose |
|---|---|
| `wisecow.sh` | Application: serves a fortune told by a cow on port 4499 |
| `Dockerfile` | Container image, runs as a non-root user |
| `k8s/` | Deployment, Service, nginx TLS config |
| `.github/workflows/ci-cd.yaml` | Build and push to GHCR, then deploy |
| `scripts/system_health.sh` | Problem 2: system health monitor |
| `scripts/app_health.sh` | Problem 2: application health checker |

## TLS
An nginx sidecar terminates TLS on 8443 using the `wisecow-tls` secret. The Service exposes it on 443.

```bash
openssl req -x509 -newkey rsa:2048 -nodes -days 365 -keyout tls.key -out tls.crt \
  -subj "/CN=localhost" -addext "subjectAltName=DNS:wisecow.local,DNS:localhost,IP:127.0.0.1"
kubectl create secret tls wisecow-tls --cert=tls.crt --key=tls.key
