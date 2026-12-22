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
kubectl apply -f deploy/argocd/platform-project.yaml
kubectl apply -f deploy/argocd/project.yaml

### 5. Install External Secrets first
kubectl apply -f deploy/argocd/external-secrets-application.yaml

Wait until ESO is healthy and its SecretStore and ExternalSecret CRDs are established.


### 6. Install Observability Stack
kubectl apply -f deploy/argocd/observability-project.yaml
kubectl apply -f deploy/argocd/observability-application.yaml

Wait until the kube-prometheus-stack Application is healthy and the ServiceMonitor CRD is established.


### 7. Install Grafana Dashboard

kubectl apply -f deploy/argocd/dashboards-application.yaml

Wait until the shopflow-dashboards Application is synced and healthy.

### 8. Deploy ShopFlow
kubectl apply -f deploy/argocd/application.yaml

### 9. Verify Applications
kubectl get applications -n argocd
kubectl get pods -n external-secrets
kubectl get pods -n shopflow
