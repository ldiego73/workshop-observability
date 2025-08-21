# Vector Observability Component

## Overview

Vector is a high-performance observability data pipeline that helps you collect, transform, and route logs and metrics to your desired destinations. This setup includes two main components:

- **Vector Agent**: Collects logs from Kubernetes pods and forwards them to the aggregator
- **Vector Aggregator**: Receives logs from agents, processes them, and forwards them to output destinations

## Prerequisites

- Kubernetes cluster with Helm installed
- `kubectl` configured to communicate with your cluster
- Namespace `apps` created in your cluster

## Installation

### Add Vector Helm Repository

```bash
helm repo add vector https://helm.vector.dev
helm repo update
```

### Install Vector Agent

The Vector Agent collects logs from Kubernetes pods and forwards them to the Vector Aggregator.

```bash
helm upgrade --install vector-agent vector/vector \
    --namespace apps \
    --values agent/values.yaml
```

### Install Vector Aggregator

The Vector Aggregator receives logs from agents, processes them, and forwards them to output destinations.

```bash
kubectl apply -f configmap.yaml
helm upgrade --install vector-aggregator vector/vector \
    --namespace apps \
    --values aggregator/values.yaml
```

## Uninstallation

### Uninstall Vector Agent

```bash
helm uninstall vector-agent --namespace apps
```

### Uninstall Vector Aggregator

```bash
helm uninstall vector-aggregator --namespace apps
```

## Configuration

### Vector Agent Configuration

The Vector Agent is configured to:

- Collect logs from Kubernetes pods in the `apps` namespace
- Exclude certain paths and namespaces
- Parse JSON logs
- Extract metadata from Kubernetes
- Forward logs to the Vector Aggregator

Review the `agent/values.yaml` file for detailed configuration options.

### Vector Aggregator Configuration

The Vector Aggregator is configured to:

- Listen for incoming logs from Vector Agents
- Use persistent storage with the `gp3` storage class
- Run on `arm64` architecture nodes
- Truncate long messages
- Output logs to stdout (can be configured for other destinations)

Review the `aggregator/values.yaml` file for detailed configuration options.

## Notes

- The Vector Aggregator uses persistent storage with the `gp3` storage class. Ensure this storage class is available in your cluster.
- The Vector Aggregator is configured to run on `arm64` architecture nodes. Adjust the node affinity settings in `aggregator/values.yaml` if needed.
- For production environments, consider configuring additional sinks in the Vector Aggregator to send logs to your preferred storage or analysis platform.