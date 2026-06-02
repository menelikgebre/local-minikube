# local-minikube

Learning Kubernetes fundamentals with a local Minikube cluster. Structured for
GitOps with ArgoCD and Helm — the same pattern used in production environments.

## Structure

```
bootstrap/      One-time cluster setup: ArgoCD install + root app-of-apps
platform/       Cluster-wide resources: namespaces, RBAC, networking
apps/           ArgoCD Application manifests (what ArgoCD manages)
charts/         Custom Helm charts (the app definitions)
environments/   Per-environment Helm value overrides
playground/     Raw YAML for learning exercises (applied directly with kubectl)
```

## Workflows

### 1. Bootstrap a fresh cluster (run once)

```bash
make bootstrap          # installs ArgoCD + platform namespaces
make argocd-password    # get initial admin password (username: admin)
make argocd-ui          # open UI at https://localhost:8080
```

After updating `bootstrap/argocd/app-of-apps.yaml` with your GitHub repo URL,
apply it and ArgoCD will manage everything under `apps/` automatically.

### 2. Learning exercises (playground/)

Write raw YAML, apply it, inspect it, delete it. No ArgoCD involved.

```bash
make apply   f=playground/pods/nginx-pod.yaml
make status
make describe r=pod/nginx-pod
make logs    p=nginx-pod
make forward p=pod/nginx-pod local=8080 remote=80
make delete  f=playground/pods/nginx-pod.yaml
```

### 3. Deploy via Helm (without ArgoCD)

```bash
make helm-template chart=nginx env=dev   # preview rendered YAML
make helm-deploy   chart=nginx env=dev   # install/upgrade release
make helm-list                           # see all releases
make helm-remove   chart=nginx env=dev   # uninstall
```

### 4. Deploy via ArgoCD (GitOps)

Edit a file under `apps/` or `charts/`, commit, push — ArgoCD syncs automatically.

## Secrets

`*-secret.yaml` files are gitignored. Copy the `.example.yaml` template,
rename it (removing `.example`), and fill in real base64-encoded values.

```bash
echo -n 'mypassword' | base64
```

## Prerequisites

- [minikube](https://minikube.sigs.k8s.io/docs/start/)
- [kubectl](https://kubernetes.io/docs/tasks/tools/)
- [helm](https://helm.sh/docs/intro/install/)
- [argocd CLI](https://argo-cd.readthedocs.io/en/stable/cli_installation/) (optional)
