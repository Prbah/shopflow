# ArgoCD Bootstrap – ShopFlow

## Prerequisites
- EKS cluster is available.
- kubectl is configured for the target EKS cluster.
- GitHub repository is accessible.

## Installation

### 1. Create namespace
kubectl create namespace argocd

### 2. Render and install ArgoCD
kubectl apply -k deploy/argocd/install

### 3. Verify ArgoCD
kubectl get pods -n argocd
kubectl get svc -n argocd

### 4. Apply AppProjects
kubectl apply -f deploy/argocd/projects/platform-project.yaml
kubectl apply -f deploy/argocd/projects/shopflow-project.yaml
kubectl apply -f deploy/argocd/projects/observability-project.yaml

### 5. Install External Secrets first
kubectl apply -f deploy/argocd/applications/external-secrets.yaml

Wait until ESO is healthy and its SecretStore and ExternalSecret CRDs are established.


### 6. Install Observability Stack

```bash
kubectl apply -f deploy/argocd/applications/observability.yaml
```

Wait until the kube-prometheus-stack Application is healthy and these CRDs are established:

- ServiceMonitor
- PrometheusRule

### 7. Install Grafana Dashboard

```bash
kubectl apply -f deploy/argocd/applications/dashboards.yaml
```

Wait until the shopflow-dashboards Application is synced and healthy.

### 8. Install Prometheus Alerts

```bash
kubectl apply -f deploy/argocd/applications/alerts.yaml
```

Wait until the shopflow-alerts Application is synced and healthy.

### 9. Deploy ShopFlow

```bash
kubectl apply -f deploy/argocd/applications/shopflow.yaml
```

### 10. Verify Applications

```bash
kubectl get applications -n argocd
kubectl get pods -n external-secrets
kubectl get pods -n monitoring
kubectl get pods -n shopflow
```
