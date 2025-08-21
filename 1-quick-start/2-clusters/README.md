# EKS Clusters Setup - DevOps Day Workshop

This directory contains Terraform configurations for provisioning and managing EKS clusters with auto mode for the DevOps Day observability workshop.

## Overview

This setup creates two EKS clusters:
- **infra**: Infrastructure cluster for observability tools
- **services**: Services cluster for application workloads

Both clusters are configured with EKS Auto Mode, which automatically manages:
- Node provisioning and scaling
- Add-ons installation and updates
- Cluster networking and storage

## Architecture

┌─────────────────┐    ┌─────────────────┐
│   Infra Cluster │    │ Services Cluster│
│                 │    │                 │
│ - Grafana       │    │ - Sample Apps   │
│ - Prometheus    │    │ - Microservices │
│ - Loki          │    │ - Load Balancer │
│ - Tempo         │    │ - Ingress       │
└─────────────────┘    └─────────────────┘


## Prerequisites

- AWS CLI configured with appropriate permissions
- Terraform >= 1.0
- kubectl
- Helm 3.x
- Access to AWS account with EKS permissions

## Quick Start

### 1. Deploy the Clusters

```bash
# Initialize Terraform
terraform init

# Plan the deployment
terraform plan

# Apply the configuration
terraform apply
```

### 2. Configure kubectl Access

After the clusters are created, configure kubectl to access both clusters:

```bash
# Configure access to infra cluster
aws eks update-kubeconfig --region us-west-2 --name infra

# Configure access to services cluster
aws eks update-kubeconfig --region us-west-2 --name services

# Verify cluster access
kubectl config get-clusters
```

### 3. Install Essential Add-ons

#### Cert-Manager (Certificate Management)

```bash
helm upgrade --install \
  cert-manager oci://quay.io/jetstack/charts/cert-manager \
  --version v1.18.2 \
  --namespace cert-manager \
  --create-namespace \
  --set crds.enabled=true
```

#### External Secrets Operator

```bash
# Add External Secrets Helm repository
helm repo add external-secrets https://charts.external-secrets.io

# Install External Secrets Operator
helm upgrade --install external-secrets \
   external-secrets/external-secrets \
    -n external-secrets \
    --create-namespace
```

#### AWS Load Balancer Controller

```bash
# Download the load balancer controller manifest
curl -o lb.yaml https://github.com/kubernetes-sigs/aws-load-balancer-controller/releases/download/v2.13.4/v2_13_4_full.yaml

# Apply the configuration
kubectl apply -f lb.yaml
```

## Cluster Features

### EKS Auto Mode Benefits

- **Automatic Node Management**: Karpenter automatically provisions and scales nodes
- **Cost Optimization**: Intelligent instance selection and spot instance support
- **Self-Healing**: Automatic replacement of unhealthy nodes
- **Add-on Management**: Automatic installation and updates of essential add-ons

### Installed Add-ons

- **CoreDNS**: Cluster DNS resolution
- **kube-proxy**: Network proxy for services
- **VPC CNI**: AWS VPC networking
- **EBS CSI Driver**: Persistent volume support
- **Cert-Manager**: TLS certificate management
- **External Secrets Operator**: External secret synchronization
- **AWS Load Balancer Controller**: Application and Network Load Balancer integration

## Cluster Access and Management

### Switch Between Clusters

```bash
# Switch to infra cluster
kubectl config use-context arn:aws:eks:us-west-2:ACCOUNT:cluster/infra

# Switch to services cluster
kubectl config use-context arn:aws:eks:us-west-2:ACCOUNT:cluster/services

# View current context
kubectl config current-context
```

### Verify Cluster Status

```bash
# Check cluster nodes
kubectl get nodes

# Check system pods
kubectl get pods -n kube-system

# Check installed add-ons
kubectl get pods -A
```

## Security Configuration

### IAM Roles and Policies

- **Cluster Role**: Manages EKS cluster operations
- **Node Role**: Manages worker node operations
- **Service Account Roles**: For add-ons requiring AWS API access

### Access Control

- EKS API authentication mode enabled
- RBAC configured for fine-grained permissions
- Access entries for cluster administrators

## Monitoring and Observability

### Cluster Logging

Enabled log types:
- API server logs
- Audit logs
- Authenticator logs
- Controller manager logs
- Scheduler logs

### Metrics and Monitoring

- CloudWatch integration for cluster metrics
- Karpenter metrics for node management
- Add-on health monitoring

## Troubleshooting

### Common Issues

1. **Node Join Issues**
   ```bash
   # Check node role permissions
   kubectl describe nodes
   ```

2. **Add-on Installation Failures**
   ```bash
   # Check add-on status
   aws eks describe-addon --cluster-name <cluster-name> --addon-name <addon-name>
   
   # Check pod logs
   kubectl logs -n <namespace> <pod-name>
   ```

3. **Load Balancer Issues**
   ```bash
   # Check AWS Load Balancer Controller logs
   kubectl logs -n kube-system deployment/aws-load-balancer-controller
   
   # Verify service account permissions
   kubectl describe serviceaccount aws-load-balancer-controller -n kube-system
   ```

### Useful Commands

```bash
# Get cluster information
kubectl cluster-info

# Check resource usage
kubectl top nodes
kubectl top pods -A

# View events
kubectl get events --sort-by=.metadata.creationTimestamp

# Check add-on versions
helm list -A
```

## Next Steps

- [ ] Deploy observability stack (Grafana, Prometheus, Loki, Tempo)
- [ ] Configure ingress controllers
- [ ] Set up monitoring dashboards
- [ ] Deploy sample applications
- [ ] Configure alerting rules
- [ ] Set up log aggregation

## Additional Resources

- [EKS Auto Mode Documentation](https://docs.aws.amazon.com/eks/latest/userguide/auto-mode.html)
- [Karpenter Documentation](https://karpenter.sh/)
- [AWS Load Balancer Controller](https://kubernetes-sigs.github.io/aws-load-balancer-controller/)
- [External Secrets Operator](https://external-secrets.io/)
- [Cert-Manager Documentation](https://cert-manager.io/)

## Support

For issues related to this setup, please check:
1. AWS EKS service health
2. Terraform state consistency
3. IAM permissions
4. VPC and networking configuration

---

**Note**: This setup is designed for the DevOps Day workshop. For production use, consider additional security hardening, backup strategies, and disaster recovery planning.