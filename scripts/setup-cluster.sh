#!/bin/bash
set -e

echo "🚀 Iniciando setup do ambiente DevOps..."

# Instalação do Kind
if ! command -v kind &>/dev/null; then
	curl -Lo ./kind https://kind.sigs.k8s.io/dl/v0.20.0/kind-linux-amd64
	chmod +x ./kind
	sudo mv ./kind /usr/local/bin/kind
fi

# Criação dos clusters com configuração otimizada
cat <<EOF | kind create cluster --name des --config=-
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
containerdConfigPatches:
- |-
  [plugins."io.containerd.grpc.v1.cri".registry.mirrors."localhost:5000"]
    endpoint = ["http://registry:5000"]
nodes:
- role: control-plane
  extraPortMappings:
  - containerPort: 30000
    hostPort: 30000
    protocol: TCP
EOF

cat <<EOF | kind create cluster --name prd --config=-
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
containerdConfigPatches:
- |-
  [plugins."io.containerd.grpc.v1.cri".registry.mirrors."localhost:5000"]
    endpoint = ["http://registry:5000"]
nodes:
- role: control-plane
  extraPortMappings:
  - containerPort: 30001
    hostPort: 30001
    protocol: TCP
EOF

# Create namespaces
echo "--> Creating namespaces..."
kubectl create namespace des --context kind-des
kubectl create namespace prd --context kind-prd

# Registry local
docker run -d -p 5000:5000 --restart=always --name registry registry:2

# Conectar registry aos clusters
docker network connect kind registry



# NOTA DE DEBUG:
# Se houver problemas para acessar a aplicação via NodePort (ex: localhost:30000),
# o que pode acontecer em alguns ambientes Docker, use o comando abaixo para criar
# um túnel direto para o serviço no cluster 'des'. Isso ajuda a validar se a
# aplicação está funcionando, isolando problemas de rede do Kind/Docker.

# kubectl port-forward -n des svc/quarkus-app 8080:8080 --context kind-des

# Depois de executar, acesse a aplicação em http://localhost:8080
