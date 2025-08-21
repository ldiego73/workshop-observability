# Grafana

Grafana is an open-source analytics and monitoring platform that allows you to query, visualize, alert on, and understand your metrics.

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

### Install Grafana

```bash
helm upgrade --install grafana grafana/grafana \
    --namespace <namespace> \
    --values values.yaml
```

### Get Admin Password

```bash
kubectl get secret --namespace <namespace> grafana -o jsonpath="{.data.admin-password}" | base64 --decode ; echo
```

### Uninstall Grafana

```bash
helm uninstall grafana --namespace <namespace>
```

## Configuration

Customize your Grafana deployment by modifying the `values.yaml` file before installation.