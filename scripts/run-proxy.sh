#!/bin/bash

# Script para executar o proxy NGINX localmente
# Integra com os clusters Kind DES e PRD

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
PROXY_DIR="$PROJECT_ROOT/proxy"

echo "🔧 Iniciando setup do proxy NGINX..."

# Verificar se Docker está rodando
if ! docker info >/dev/null 2>&1; then
	echo "❌ Docker não está rodando. Por favor, inicie o Docker primeiro."
	exit 1
fi

# Verificar se os clusters estão rodando
echo "🔍 Verificando clusters Kind..."
if ! kind get clusters | grep -q "des"; then
	echo "⚠️  Cluster DES não encontrado. Execute 'make setup' primeiro."
	exit 1
fi

if ! kind get clusters | grep -q "prd"; then
	echo "⚠️  Cluster PRD não encontrado. Execute 'make setup' primeiro."
	exit 1
fi

# Build da imagem NGINX
echo "🏗️  Construindo imagem do proxy NGINX..."
cd "$PROXY_DIR"
docker build -t nginx-proxy:alpine .

# Parar container anterior se existir
echo "🧹 Removendo container anterior (se existir)..."
docker rm -f nginx-proxy >/dev/null 2>&1 || true

# Executar o proxy
echo "🚀 Iniciando proxy NGINX..."
docker run -d \
	--name nginx-proxy \
	--network host \
	nginx-proxy:alpine

# Aguardar o proxy ficar pronto
echo "⏳ Aguardando proxy ficar pronto..."
for i in {1..30}; do
	if curl -s http://localhost/health >/dev/null 2>&1; then
		echo "✅ Proxy NGINX está rodando!"
		break
	fi
	sleep 1
	if [ $i -eq 30 ]; then
		echo "❌ Timeout aguardando proxy ficar pronto"
		docker logs nginx-proxy
		exit 1
	fi
done

echo ""
echo "🎉 Setup concluído!"
echo ""
echo "📊 Informações do proxy:"
echo "  • URL: http://localhost"
echo "  • Health check: http://localhost/health"
echo "  • Status: http://localhost/status"
echo ""
echo "🎯 Roteamento:"
echo "  • IPs locais (127.x, 192.168.x, 10.x, 172.16-31.x) → DES (localhost:30000)"
echo "  • Outros IPs → PRD (localhost:30001)"
echo ""
echo "📋 Comandos úteis:"
echo "  • Ver logs: docker logs nginx-proxy"
echo "  • Parar: docker stop nginx-proxy"
echo "  • Status: curl http://localhost/status"
