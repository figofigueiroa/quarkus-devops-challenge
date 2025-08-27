#!/bin/bash

# Delete DES cluster
echo "Deleting DES cluster..."
kind delete cluster --name des

# Delete PRD cluster
echo "Deleting PRD cluster..."
kind delete cluster --name prd

echo "Clusters deleted."
