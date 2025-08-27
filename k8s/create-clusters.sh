#!/bin/bash

# Criar cluster DES
echo "Creating DES cluster..."
kind create cluster --config kind-des-config.yaml

# Criar cluster PRD
echo "Creating PRD cluster..."
kind create cluster --config kind-prd-config.yaml

# Aplicar manifestos do k8s
echo "Applying k8s manifests..."
kubectl apply -k overlays/des --context kind-des
kubectl apply -k overlays/prd --context kind-prd

echo "Clusters created and configured."
