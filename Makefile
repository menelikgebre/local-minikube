KUBECTL = kubectl

# Apply a single file or directory
apply:
	$(KUBECTL) apply -f $(f)

# Delete resources defined in a file or directory
delete:
	$(KUBECTL) delete -f $(f)

# Apply everything in the manifests folder
apply-all:
	$(KUBECTL) apply -R -f manifests/

# Delete everything in the manifests folder
delete-all:
	$(KUBECTL) delete -R -f manifests/

# Cluster overview
status:
	@echo "--- Nodes ---"
	$(KUBECTL) get nodes
	@echo "\n--- Pods (all namespaces) ---"
	$(KUBECTL) get pods -A
	@echo "\n--- Deployments ---"
	$(KUBECTL) get deployments
	@echo "\n--- Services ---"
	$(KUBECTL) get services

# Describe a resource: make describe r=pod/nginx-pod
describe:
	$(KUBECTL) describe $(r)

# Tail logs for a pod: make logs p=nginx-pod
logs:
	$(KUBECTL) logs -f $(p)

# Open a shell in a pod: make shell p=nginx-pod
shell:
	$(KUBECTL) exec -it $(p) -- /bin/sh

# Port-forward: make forward p=nginx-pod local=8080 remote=80
forward:
	$(KUBECTL) port-forward $(p) $(local):$(remote)
