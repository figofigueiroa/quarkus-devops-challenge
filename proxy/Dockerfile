FROM nginx:alpine

# Copiar configuração personalizada
COPY nginx.conf /etc/nginx/nginx.conf

# Criar diretório de logs se não existir
RUN mkdir -p /var/log/nginx

# Expor porta 80
EXPOSE 80

# Rótulos para identificação
LABEL maintainer="DevOps Team"
LABEL description="NGINX Proxy para roteamento entre ambientes DES/PRD"
LABEL version="1.0"

# Verificação de saúde
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD curl -f http://localhost/health || exit 1

# Comando padrão
CMD ["nginx", "-g", "daemon off;"]
