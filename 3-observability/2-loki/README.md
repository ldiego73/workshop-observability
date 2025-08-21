# Loki

Loki is a horizontally-scalable, highly-available, multi-tenant log aggregation system inspired by Prometheus. It is designed to be very cost effective and easy to operate.

## Prerequisites

- Kubernetes cluster
- Helm 3.x installed
- `<namespace>` namespace created

## Installation

### Add Grafana Helm Repository

```bash
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update
```

### Install Loki

```bash
helm upgrade --install loki grafana/loki \
    --namespace <namespace> \
    --values values.yaml
```

### Verify Installation

```bash
kubectl get pods -n <namespace> -l app.kubernetes.io/name=loki
```

### Check Loki Status

```bash
kubectl logs -n <namespace> -l app.kubernetes.io/name=loki
```

### Port Forward to Access Loki

```bash
kubectl port-forward -n <namespace> svc/loki 3100:3100
```

Then access Loki at: http://localhost:3100

### Uninstall Loki

```bash
helm uninstall loki --namespace <namespace>
```

## Configuration

Customize your Loki deployment by modifying the `values.yaml` file before installation.

### Key Configuration Options

- **Deployment Mode**: SingleBinary, SimpleScalable, or Microservices
- **Storage**: Filesystem, S3, GCS, Azure, etc.
- **Persistence**: Enable persistent volumes for data storage
- **Resources**: CPU and memory limits/requests
- **Ingestion Limits**: Configure rate limiting and retention

## Troubleshooting

### Common Issues

1. **Read-only filesystem errors**: Ensure persistence is enabled
2. **Template errors**: Verify values.yaml structure
3. **Storage issues**: Check storage configuration and permissions

### Useful Commands

```bash
# Check Loki configuration
kubectl get configmap -n <namespace> loki -o yaml

# View Loki logs
kubectl logs -n <namespace> deployment/loki -f

# Check persistent volumes
kubectl get pv,pvc -n <namespace>
```
