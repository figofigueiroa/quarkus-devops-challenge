#!/bin/bash

# Script para testar o roteamento do proxy NGINX
# Valida se está roteando corretamente baseado no IP

set -e

PROXY_URL="http://localhost"

echo "🧪 Testando roteamento do proxy NGINX..."
echo ""

# Função para testar uma requisição e mostrar resultado
test_request() {
    local test_name="$1"
    local curl_options="$2"
    
    echo "📋 Teste: $test_name"
    echo "   Comando: curl $curl_options $PROXY_URL/"
    
    # Fazer requisição e capturar cabeçalhos de debug
    response=$(curl -s -i $curl_options "$PROXY_URL/" 2>/dev/null || echo "ERRO")
    
    if echo "$response" | grep -q "X-Routed-To:"; then
        routed_to=$(echo "$response" | grep "X-Routed-To:" | cut -d' ' -f2 | tr -d '\r')
        client_ip=$(echo "$response" | grep "X-Client-IP:" | cut -d' ' -f2 | tr -d '\r')
        
        echo "   ✅ Roteado para: $routed_to"
        echo "   📍 IP detectado: $client_ip"
        
        # Verificar se o corpo da resposta contém conteúdo esperado do Quarkus
        if echo "$response" | grep -q "hello"; then
            echo "   🎯 Aplicação Quarkus respondeu corretamente"
        else
            echo "   ⚠️  Resposta não contém conteúdo esperado do Quarkus"
        fi
    else
        echo "   ❌ Falha na requisição ou cabeçalhos de debug ausentes"
        if echo "$response" | grep -q "502\|503\|504"; then
            echo "   💡 Possível problema: aplicação não está rodando no cluster de destino"
        fi
    fi
    echo ""
}

# Verificar se o proxy está rodando
echo "🔍 Verificando se proxy está ativo..."
if ! curl -s "$PROXY_URL/health" >/dev/null 2>&1; then
    echo "❌ Proxy não está respondendo em $PROXY_URL"
    echo "💡 Execute 'make proxy-start' primeiro"
    exit 1
fi
echo "✅ Proxy está ativo"
echo ""

# Teste 1: Requisição local (deve ir para DES)
test_request "IP Local (127.0.0.1) → DES" "-H 'X-Real-IP: 127.0.0.1'"

# Teste 2: Requisição de rede privada (deve ir para DES)
test_request "IP Rede Privada (192.168.1.100) → DES" "-H 'X-Real-IP: 192.168.1.100'"

# Teste 3: Requisição de IP externo (deve ir para PRD)
test_request "IP Externo (8.8.8.8) → PRD" "-H 'X-Real-IP: 8.8.8.8'"

# Teste 4: Requisição sem cabeçalho personalizado (IP real do container)
test_request "IP Real do Container → PRD" ""

# Testar endpoint de status
echo "📊 Status do proxy:"
curl -s "$PROXY_URL/status" || echo "❌ Erro ao obter status"
echo ""

# Mostrar logs recentes do proxy
echo "📝 Logs recentes do proxy (últimas 10 linhas):"
docker logs --tail 10 nginx-proxy 2>/dev/null || echo "❌ Não foi possível obter logs"

echo ""
echo "🎉 Testes concluídos!"
echo ""
echo "💡 Dicas:"
echo "   • Para testar manualmente: curl -H 'X-Real-IP: SEU_IP' http://localhost/"
echo "   • Ver logs completos: make proxy-logs"
echo "   • Status do proxy: make proxy-status"