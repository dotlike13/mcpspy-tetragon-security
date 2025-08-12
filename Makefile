.PHONY: build install deploy test clean help

help: ## Show this help message
	@echo "MCPSpy + Tetragon Security System"
	@echo ""
	@echo "Available targets:"
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  %-15s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

build: ## Build Docker images
	@chmod +x scripts/build.sh
	@./scripts/build.sh

install: ## Install Tetragon
	@chmod +x scripts/install-tetragon.sh
	@./scripts/install-tetragon.sh

deploy: ## Deploy MCPSpy and test server
	@chmod +x scripts/deploy.sh
	@./scripts/deploy.sh

test: ## Run security tests
	@chmod +x scripts/test.sh
	@./scripts/test.sh

clean: ## Clean up deployments
	kubectl delete namespace mcp-test --ignore-not-found=true
	kubectl delete namespace security-tools --ignore-not-found=true
	docker rmi mcpspy:latest test-mcp-server:latest 2>/dev/null || true

all: build install deploy test ## Build, install, deploy and test

status: ## Check system status
	@echo "=== Tetragon Status ==="
	kubectl get pods -n security-tools
	@echo ""
	@echo "=== MCPSpy Status ==="
	kubectl get pods -n mcp-test
	@echo ""
	@echo "=== Tetragon Policies ==="
	kubectl get tracingpolicies -n security-tools

logs: ## Show logs
	@echo "=== MCPSpy Logs ==="
	kubectl logs -n mcp-test deployment/mcp-server-with-spy -c mcpspy --tail=50
	@echo ""
	@echo "=== Tetragon Logs ==="
	kubectl logs -n security-tools daemonset/tetragon --tail=50