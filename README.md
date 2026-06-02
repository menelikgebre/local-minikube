# local-minikube

Learning Kubernetes fundamentals with a local Minikube cluster.

## Workflow

Write a YAML manifest, apply it, inspect it, delete it — repeat.

```bash
# Apply a single manifest
make apply f=manifests/02-deployments/nginx-deployment.yaml

# Check what's running
make status

# Tail logs
make logs p=nginx-pod

# Delete it
make delete f=manifests/02-deployments/nginx-deployment.yaml
```

## Structure

```
manifests/
  01-pods/                   # Bare pods — learn container basics
  02-deployments/            # Deployments — replicas, rolling updates
  03-services/               # Services — ClusterIP, NodePort, LoadBalancer
  04-configmaps-secrets/     # Config injection — env vars and volumes
  05-namespaces/             # Namespaces — isolation and organization
  06-ingress/                # Ingress — HTTP routing into the cluster
  07-volumes/                # Volumes — persistent storage
  08-rbac/                   # RBAC — roles and permissions
```

## Secrets

`*-secret.yaml` files are gitignored. Copy the `.example.yaml` template,
rename it to `-secret.yaml`, and fill in real base64-encoded values locally.

```bash
# Base64-encode a value
echo -n 'mypassword' | base64
```

## Prerequisites

- [minikube](https://minikube.sigs.k8s.io/docs/start/)
- [kubectl](https://kubernetes.io/docs/tasks/tools/)
- `make`
