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

### 6. Deploy ShopFlow
kubectl apply -f deploy/argocd/application.yaml

### 7. Verify Applications
kubectl get applications -n argocd
kubectl get pods -n external-secrets
kubectl get pods -n shopflow
