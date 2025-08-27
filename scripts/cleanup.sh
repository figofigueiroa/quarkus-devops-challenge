#!/bin/bash

# Parar e remover registro local
echo "Stopping and removing local registry..."
docker stop registry && docker rm registry

# Deletar cluster DES
echo "Deleting DES cluster..."
kind delete cluster --name des

# Deletar cluster PRD
echo "Deleting PRD cluster..."
kind delete cluster --name prd

echo "Cleanup complete."
