# NGINX Proxy - Roteamento Inteligente

## Visão Geral

O proxy NGINX implementa roteamento baseado em IP do cliente, direcionando tráfego automaticamente entre os ambientes DES e PRD:

- **IPs Conhecidos/Locais** → Ambiente DES (Desenvolvimento)
- **IPs Externos/Quaisquer** → Ambiente PRD (Produção)

## Arquitetura

```
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│   Cliente       │    │   NGINX Proxy    │    │   Kubernetes    │
│   (IP Origin)   │───▶│  (localhost:8080)│───▶│   Clusters      │
└─────────────────┘    └──────────────────┘    └─────────────────┘
                               │
                               ├─ IP Local → DES (localhost:30000)
                               └─ IP Externo → PRD (localhost:8082)
```

## Regras de Roteamento

### IPs que vão para DES:

- `127.x.x.x` (localhost)
- `192.168.x.x` (rede local)
- `10.x.x.x` (rede interna)
- `172.16.x.x - 172.31.x.x` (rede privada)

### IPs que vão para PRD:

- Todos os outros IPs (externos, públicos)

## Como Usar

### 1. Iniciar o Proxy

```bash
make proxy-start
```

### 2. Testar Roteamento

```bash
make proxy-test
```

### 3. Verificar Status

```bash
make proxy-status
```

### 4. Ver Logs

```bash
make proxy-logs
```

### 5. Parar o Proxy

```bash
make proxy-stop
```

## Endpoints Especiais

### Health Check

```bash
curl http://localhost:8080/health
```

Retorna status de saúde do proxy.

### Status de Roteamento

```bash
curl http://localhost:8080/status
```

Mostra qual backend seria usado para sua requisição.

## Testando Manualmente

### Simular IP Local (vai para DES):

```bash
curl -H "X-Real-IP: 192.168.1.100" http://localhost:8080/
```

### Simular IP Externo (vai para PRD):

```bash
curl -H "X-Real-IP: 8.8.8.8" http://localhost:8080/
```

## Configuração

### Arquivo: `proxy/nginx.conf`

- Configuração principal do NGINX
- Mapeamento de IPs para backends
- Headers de debug

### Arquivo: `proxy/Dockerfile`

- Imagem Alpine otimizada
- Health checks configurados
- Logs estruturados

## Monitoramento

### Headers de Debug

O proxy adiciona headers úteis em cada resposta:

- `X-Routed-To`: Backend escolhido (des/prd)
- `X-Client-IP`: IP detectado do cliente

### Logs Estruturados

```bash
docker logs nginx-proxy
```

Mostra logs com informações de roteamento.

## Solução de Problemas

### Proxy não responde

```bash
# Verificar se está rodando
docker ps | grep nginx-proxy

# Ver logs
make proxy-logs

# Reiniciar
make proxy-stop
make proxy-start
```

### Roteamento incorreto

```bash
# Verificar configuração
curl http://localhost:8080/status

# Testar com IP específico
curl -H "X-Real-IP: SEU_IP" http://localhost:8080/
```

### Clusters não respondem

```bash
# Verificar clusters Kind
kind get clusters

# Verificar se aplicações estão rodando
kubectl get pods --context kind-des
kubectl get pods --context kind-prd
```

## Integração com Pipeline

O proxy pode ser integrado na pipeline CI/CD para:

1. **Testes de Smoke**: Validar se ambos ambientes respondem
2. **Blue-Green Deploy**: Alternar tráfego entre versões
3. **Canary Deploy**: Rotear percentual de tráfego

## Exemplo de Uso em Produção

Em um cenário real, este proxy poderia ser expandido para:

- **Roteamento por Geografia**: IP ranges por região
- **A/B Testing**: Baseado em cookies ou headers
- **Rate Limiting**: Por IP ou usuário
- **SSL Termination**: Certificados TLS
- **Load Balancing**: Entre múltiplas instâncias

## Comandos Rápidos

```bash
# Setup completo
make setup && make proxy-start

# Status geral
make proxy-status

# Teste completo
make proxy-test

# Limpeza
make proxy-stop
```
