# Makefile for quarkus-devops-challenge

# Variables
IMAGE_NAME := localhost:5000/quarkus-devops-challenge-jvm
IMAGE_TAG  ?= latest

.PHONY: all setup build docker-build deploy-des deploy-prd cleanup proxy-start proxy-stop proxy-logs proxy-status proxy-test docs

all: cleanup proxy-stop setup build docker-build deploy-des deploy-prd proxy-start proxy-logs proxy-status proxy-test

# Target: cleanup - Cleans up the environment
cleanup:
	@echo "--> Cleaning up the environment..."
	@scripts/cleanup.sh || true

# Target: proxy-stop - Stops the NGINX proxy
proxy-stop:
	@echo "--> Stopping NGINX proxy..."
	@docker stop nginx-proxy >/dev/null 2>&1 || true
	@docker rm nginx-proxy >/dev/null 2>&1 || true
	@echo "✅ NGINX proxy stopped"

# Target: setup - Sets up the local Kubernetes clusters and Docker registry
setup: cleanup
	@echo "--> Setting up Kubernetes clusters and local registry..."
	@scripts/setup-cluster.sh

# Target: build - Builds the Quarkus application
build:
	@echo "--> Building the Quarkus application..."
	@(cd app && ./mvnw package)

# Target: docker-build - Builds the Docker image for the application
docker-build:
	@echo "--> Building the Docker image with tag $(IMAGE_TAG)..."
	@docker build -t "$(IMAGE_NAME):$(IMAGE_TAG)" app/


# Target: deploy-des - Deploys the application to the 'des' environment
deploy-des:
	@echo "--> Deploying application to 'des' environment..."
	@scripts/deploy.sh des $(IMAGE_TAG)

# Target: deploy-prd - Deploys the application to the 'prd' environment
deploy-prd:
	@echo "--> Deploying application to 'prd' environment..."
	@scripts/deploy.sh prd $(IMAGE_TAG)

# Target: proxy-start - Starts the NGINX proxy
proxy-start:
	@echo "--> Starting NGINX proxy..."
	@scripts/run-proxy.sh

# Target: proxy-logs - Shows NGINX proxy logs
proxy-logs:
	@docker logs nginx-proxy

# Target: proxy-status - Shows proxy status and routing info
proxy-status:
	@echo "🔍 NGINX Proxy Status:"
	@echo "Container status:"
	@docker ps --filter name=nginx-proxy --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}" 2>/dev/null || echo "❌ Proxy not running"
	@echo ""
	@echo "Health check:"
	@curl -s http://localhost:8080/health 2>/dev/null || echo "❌ Proxy not responding"
	@echo ""
	@echo "Routing status:"
	@curl -s http://localhost:8080/status 2>/dev/null || echo "❌ Proxy not responding"

# Target: proxy-test - Tests proxy routing functionality
proxy-test:
	@echo "--> Testing NGINX proxy routing..."
	@scripts/test-proxy.sh

# Target: docs - Generates technical documentation
docs:
	@echo "--> Generating technical documentation..."
	@(cd docs && ./compile.sh)

