# ArgoCD Bootstrap – ShopFlow
## Prerequisites
- EKS cluster is available.
- kubectl is configured for the target EKS cluster.
- GitHub repository is accessible.

### 1. Create namespace

kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -

### 2. Install ArgoCD

kubectl apply -k deploy/argocd/install

### 3. Wait for ArgoCD readiness

kubectl wait --for=condition=Established \
  crd/applications.argoproj.io \
  crd/appprojects.argoproj.io \
  --timeout=120s

kubectl rollout status deployment/argocd-server -n argocd --timeout=300s
kubectl rollout status deployment/argocd-repo-server -n argocd --timeout=300s
kubectl rollout status statefulset/argocd-application-controller -n argocd --timeout=300s

### 4. Apply AppProjects
kubectl apply -f deploy/argocd/projects/platform-project.yaml
kubectl apply -f deploy/argocd/projects/shopflow-project.yaml
kubectl apply -f deploy/argocd/projects/observability-project.yaml
kubectl apply -f deploy/argocd/projects/cluster-addons-project.yaml

### 5. Install Metrics Server

kubectl apply -f deploy/argocd/applications/metrics-server.yaml

kubectl rollout status deployment/metrics-server -n kube-system --timeout=300s
kubectl wait --for=condition=Available apiservice/v1beta1.metrics.k8s.io --timeout=300s

Verify resource metrics:

kubectl top nodes

### 6. Install External Secrets first
kubectl apply -f deploy/argocd/applications/external-secrets.yaml

Wait until ESO is healthy and its SecretStore and ExternalSecret CRDs are established.

kubectl wait --for=condition=Established \
  crd/secretstores.external-secrets.io \
  crd/externalsecrets.external-secrets.io \
  --timeout=300s


### 7. Install Observability Stack

```bash
kubectl apply -f deploy/argocd/applications/observability.yaml
```

Wait until the kube-prometheus-stack Application is healthy and these CRDs are established:

- ServiceMonitor
- PrometheusRule

kubectl wait --for=condition=Established \
  crd/servicemonitors.monitoring.coreos.com \
  crd/prometheusrules.monitoring.coreos.com \
  --timeout=300s


### 8. Install Grafana Dashboard

```bash
kubectl apply -f deploy/argocd/applications/dashboards.yaml
```

Wait until the shopflow-dashboards Application is synced and healthy.

### 9. Install Prometheus Alerts

```bash
kubectl apply -f deploy/argocd/applications/alerts.yaml
```

Wait until the shopflow-alerts Application is synced and healthy.

### 10. Deploy ShopFlow

```bash
kubectl apply -f deploy/argocd/applications/shopflow.yaml
```

### 11. Verify Applications

```bash
kubectl get applications -n argocd
kubectl get pods -n external-secrets
kubectl get pods -n monitoring
kubectl get pods -n shopflow
```
