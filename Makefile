KWOK_RELEASE_URL="https://github.com/kubernetes-sigs/kwok/releases/download/v0.7.0"

KIND_CLUSTER := kueue-kwok
CONTEXT := kind-$(KIND_CLUSTER)
NAMESPACE := foo

KUBECTL := kubectl --context $(CONTEXT)
KUSTOMIZE := kustomize
KIND := kind
MANIFESTS_DIR := ./manifests

.PHONY: all
all: setup test

.PHONY: test
test:
	./tests/test $(CONTEXT) $(NAMESPACE)

.PHONY: setup
setup: setup-system setup-kueue setup-user

.PHONY: setup-system
setup-system:
	@echo "Creating kind cluster $(KIND_CLUSTER)..."
	@if $(KIND) get clusters | grep -qx "$(KIND_CLUSTER)"; then \
		echo "kind cluster $(KIND_CLUSTER) already exists; skipping creation."; \
	else \
		$(KIND) create cluster --name $(KIND_CLUSTER) --config "$(MANIFESTS_DIR)/kind-cluster/cluster.yaml"; \
	fi
	@echo "Installing kwok and creating fake nodes..."
	$(KUBECTL) apply --server-side -f "$(KWOK_RELEASE_URL)/kwok.yaml"
	$(KUBECTL) apply --server-side -f "$(KWOK_RELEASE_URL)/stage-fast.yaml"
	$(KUBECTL) apply --server-side -k "$(MANIFESTS_DIR)/kind-node"

.PHONY: setup-kueue
setup-kueue:
	@echo "Installing kueue..."
	$(KUSTOMIZE) build --enable-helm "$(MANIFESTS_DIR)/kueue-system" | $(KUBECTL) apply --server-side -f -
	$(KUBECTL) wait --for=condition=Available=True deployment -n kueue-system --all --timeout=300s
	sleep 5  # Wait for the webhook to be ready

.PHONY: setup-user
setup-user:
	@echo "Creating kueue resources for user..."
	$(KUSTOMIZE) build --enable-helm "$(MANIFESTS_DIR)/kueue-user" | $(KUBECTL) apply --server-side -f -

.PHONY: clean
clean:
	$(KIND) delete cluster --name $(KIND_CLUSTER)
