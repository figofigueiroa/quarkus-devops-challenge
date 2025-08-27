#!/bin/bash
# Script rápido para verificar dependências

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "🔍 Verificando dependências do projeto..."
echo ""

check_tool() {
	local tool=$1
	local version_cmd=$2

	if command -v "$tool" >/dev/null 2>&1; then
		version=$($version_cmd 2>/dev/null || echo "versão desconhecida")
		echo -e "${GREEN}✓${NC} $tool: $version"
	else
		echo -e "${RED}✗${NC} $tool: não encontrado"
		return 1
	fi
}

# Verifica cada ferramenta
check_tool "docker" "docker --version"
check_tool "kind" "kind --version"
check_tool "kubectl" "kubectl version --client"
# check_tool "kustomize" "kustomize version"
check_tool "act" "act --version"
check_tool "java" "java -version"
check_tool "mvn" "mvn -v"
check_tool "make" "make --version"
check_tool "git" "git --version"

echo "✅ Verificação completa!"
