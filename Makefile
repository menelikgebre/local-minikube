KUBECTL  = kubectl
HELM     = helm
NS       = default

# ── Bootstrap ─────────────────────────────────────────────────────────────────

# Run once after a fresh cluster: installs ArgoCD and applies platform namespaces
bootstrap:
	$(KUBECTL) apply -f bootstrap/argocd/namespace.yaml
	$(KUBECTL) apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
	$(KUBECTL) wait --for=condition=available --timeout=120s deployment/argocd-server -n argocd
	$(KUBECTL) apply -f platform/namespaces/

# Get the initial ArgoCD admin password
argocd-password:
	$(KUBECTL) get secret argocd-initial-admin-secret -n argocd \
	  -o jsonpath="{.data.password}" | base64 -d && echo

# Open the ArgoCD UI (runs in foreground — Ctrl+C to stop)
argocd-ui:
	$(KUBECTL) port-forward svc/argocd-server -n argocd 8080:443

# ── Playground (raw kubectl — for learning exercises) ─────────────────────────

# Apply a single file: make apply f=playground/pods/nginx-pod.yaml
apply:
	$(KUBECTL) apply -f $(f)

# Delete resources from a file: make delete f=playground/pods/nginx-pod.yaml
delete:
	$(KUBECTL) delete -f $(f)

# ── Helm ──────────────────────────────────────────────────────────────────────

# Render chart templates locally without applying: make helm-template chart=nginx env=dev
helm-template:
	$(HELM) template $(chart) charts/$(chart) -f environments/$(env)/$(chart)-values.yaml

# Install or upgrade a chart: make helm-deploy chart=nginx env=dev
helm-deploy:
	$(HELM) upgrade --install $(chart) charts/$(chart) \
	  -f environments/$(env)/$(chart)-values.yaml \
	  --namespace $(env) --create-namespace

# Uninstall a chart: make helm-remove chart=nginx env=dev
helm-remove:
	$(HELM) uninstall $(chart) --namespace $(env)

# List all Helm releases
helm-list:
	$(HELM) list -A

# ── Cluster inspection ────────────────────────────────────────────────────────

status:
	@echo "=== Nodes ==="
	$(KUBECTL) get nodes
	@echo "\n=== Pods (all namespaces) ==="
	$(KUBECTL) get pods -A
	@echo "\n=== Deployments ==="
	$(KUBECTL) get deployments -A
	@echo "\n=== Services ==="
	$(KUBECTL) get services -A

# Describe a resource: make describe r=pod/nginx-pod
describe:
	$(KUBECTL) describe $(r)

# Tail logs: make logs p=nginx-pod
logs:
	$(KUBECTL) logs -f $(p)

# Shell into a pod: make shell p=nginx-pod
shell:
	$(KUBECTL) exec -it $(p) -- /bin/sh

# Port-forward: make forward p=pod/nginx-pod local=8080 remote=80
forward:
	$(KUBECTL) port-forward $(p) $(local):$(remote)
