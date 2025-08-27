#!/bin/bash

set -e

# Função para exibir mensagem de uso
usage() {
	echo "Uso: $0 <ambiente> <tag>"
	echo "Ambientes disponíveis: des, prd"
	exit 1
}

# Verifica se os argumentos foram fornecidos
if [ "$#" -ne 2 ]; then
	usage
fi

ENVIRONMENT=$1
IMAGE_TAG=$2
IMAGE_NAME="localhost:5000/quarkus-devops-challenge-jvm"
OVERLAY_PATH="k8s/overlays/${ENVIRONMENT}"

# Verifica se o ambiente é válido
if [ "$ENVIRONMENT" != "des" ] && [ "$ENVIRONMENT" != "prd" ]; then
	echo "Erro: Ambiente inválido."
	usage
fi

# Verifica se o diretório do overlay existe
if [ ! -d "$OVERLAY_PATH" ]; then
	echo "Erro: Diretório do overlay para o ambiente '${ENVIRONMENT}' não encontrado em '${OVERLAY_PATH}'."
	exit 1
fi

echo ">>> Iniciando build e deploy para o ambiente: ${ENVIRONMENT}"

# 1. Build da aplicação Quarkus
echo "--> Compilando a aplicação e rodando testes..."
(cd app && ./mvnw package)

# 2. Build da imagem Docker
echo "--> Construindo a imagem Docker: ${IMAGE_NAME}:${IMAGE_TAG}"
docker build -t "${IMAGE_NAME}:${IMAGE_TAG}" app/

# 3. Push da imagem para o registro local
echo "--> Enviando a imagem para o registro local..."
docker push "${IMAGE_NAME}:${IMAGE_TAG}"

# 4. Define o contexto do kubectl
echo "--> Configurando contexto do kubectl para kind-${ENVIRONMENT}..."
kubectl config use-context "kind-${ENVIRONMENT}"

# 5. Atualiza a imagem no kustomization.yaml
echo "--> Atualizando a imagem para: ${IMAGE_NAME}:${IMAGE_TAG}"
(cd ${OVERLAY_PATH} && kustomize edit set image "quarkus-app=${IMAGE_NAME}:${IMAGE_TAG}")

# 6. Aplica as configurações com kustomize
echo "--> Aplicando manifestos do Kubernetes..."
kubectl apply -k "${OVERLAY_PATH}"

# 6.1. Correção específica para PRD - ajusta nodePort
if [ "$ENVIRONMENT" = "prd" ]; then
	echo "--> Corrigindo nodePort do serviço PRD para 30001..."
	kubectl patch service quarkus-app -n prd --context kind-prd -p '{"spec":{"ports":[{"port":8080,"nodePort":30001,"targetPort":8080}]}}'
fi

# 7. Teste de aceite
echo "--> Aguardando o deploy ficar pronto..."
kubectl wait --for=condition=available deployment/quarkus-app -n "${ENVIRONMENT}" --timeout=120s

echo "--> Configurando port-forward..."
kubectl port-forward -n "${ENVIRONMENT}" svc/quarkus-app 8080:8080 &
PORT_FORWARD_PID=$!

# Garante que o port-forward será encerrado ao final do script
trap 'kill $PORT_FORWARD_PID' EXIT

echo "--> Executando teste de aceite..."
URL="http://localhost:8080/hello"

# Tenta acessar a aplicação com retry
for i in {1..10}; do
	if curl -s -f "${URL}" >/dev/null; then
		echo "--> Teste de aceite passou!"
		curl "${URL}"
		break
	else
		echo "--> Tentativa $i falhou. Aguardando 5 segundos..."
		sleep 5
	fi
done

if ! curl -s -f "${URL}" >/dev/null; then
	echo "--> Erro: Teste de aceite falhou após várias tentativas."
	exit 1
fi

echo ">>> Deploy no ambiente ${ENVIRONMENT} concluído com sucesso!"
