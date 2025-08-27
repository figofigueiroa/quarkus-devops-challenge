#set document(
  title: "Documentação Técnica - Desafio DevSecOps",
  author: "Thiago Figueiroa Oliveira - C158896",
  date: datetime.today()
)

#set page(
  paper: "a4",
  margin: (x: 2cm, y: 2.5cm),
  numbering: "1",
  header: align(right)[
    #text(8pt, fill: gray)[Desafio Hackathon DevSecOps]
  ]
)

#set text(
  font: "Libertinus Serif",
  size: 11pt,
  lang: "pt"
)

#set heading(numbering: "1.1")

#align(center)[
  #text(24pt, weight: "bold")[
    Documentação Técnica\
    Pipeline DevOps com Quarkus
  ]
  
  #v(1cm)
  
  #text(14pt)[
    Hackathon - Automação de Deploy em Kubernetes Local
  ]
  
  #v(0.5cm)
  
  #text(12pt, style: "italic")[
    Simulação de Pipeline CI/CD
  ]
  
  #v(2fr)
  
  #rect(
    fill: rgb("f0f0f0"),
    inset: 20pt,
    radius: 10pt,
    stroke: 2pt + rgb("333333")
  )[
    #text(18pt, weight: "bold")[
      Thiago Figueiroa Oliveira
    ]
    
    #v(0.3cm)
    
    #text(14pt, style: "italic")[
      C158896
    ]
  ]
  
  #v(1cm)
]

#pagebreak()

#outline(depth: 2, indent: true)

#pagebreak()

= Visão Geral

== Objetivo do Projeto

Este projeto implementa uma solução completa de DevOps para automatizar o deployment de uma aplicação Quarkus em ambientes Kubernetes locais. A solução tem como objetivo simular algumas situações de CI/CD real, incorporando as melhores práticas de entrega contínua  e infraestrutura como código (IaC).

Caso queira ir direto para os comandos necessários, vá para o apéndice A.

Também está na documentação um apanhado de informações sobre o servidor proxy, no documento PROXY.md.

== Estrutura do proejeto

O projeto é organizado para manter uma separação clara de responsabilidades:

```
/
├── Makefile           # Ponto de entrada principal para todas as operações
├── app/               # Código-fonte da aplicação Quarkus
├── k8s/               # Manifestos do Kubernetes (base e sobreposições)
├── scripts/           # Scripts de automação e auxiliares
└── docs/              # Documentação do projeto
```

== Arquitetura da Solução

A arquitetura foi desenhada seguindo o princípio de *simplicidade sem comprometer a demonstração das práticas DevOps*. Foi utilizado ferramentas simples na tentativa de emular ambientes próximos do real, garantindo que a solução seja  educacional quanto aos quadros de cenários reais.

#figure(
  table(
    columns: (auto, auto),
    inset: 10pt,
    align: horizon,
    [*Componente*], [*Tecnologia*],
    [Aplicação], [Java com Quarkus],
    [Containerização], [Docker],
    [Orquestração], [Kubernetes],
    [Clusters Locais], [Kind (Kubernetes in Docker)],
    [Gestão de Configuração], [Kustomize],
    [Proxy/Load Balancer], [NGINX],
    [Build e Testes Unitários], [Maven],
    [Automação/CI/CD Local], [Bash Scripts + Makefile],
  ),
  caption: "Stack tecnológica do projeto"
)

= Decisões Técnicas

== Escolha das Ferramentas

=== Kind (Kubernetes in Docker)

*Justificativa:* O Kind foi escolhido por ser a ferramenta mais eficiente para simular múltiplos clusters Kubernetes localmente. Consomindo menos recursos que o Minikube, o Kind executa clusters diretamente em containers Docker, resultando em:

- Menor consumo de recursos
- Inicialização mais rápida
- Facilidade para criar múltiplos clusters simultâneos
- Integração nativa com registros Docker locais

Essa decisão foi baseada principalmente na limitação de recursos computacionais da máquina de desenvolvimento do projeto.

=== Maven

*Justificativa:* O Maven é uma das ferramenta padrão para projetos Java e Quarkus. Ele oferece:
- Layout consistente: estrutura de diretórios padrão (src/main/java, src/test/java) familiar para desenvolvedores Java
- Convenção sobre configuração: reduz a necessidade de configuração manual seguindo padrões estabelecidos
- Resolução automática: gerencia automaticamente dependências e resolve testess unitários na build.

=== Kustomize

*Justificativa:* Optamos pelo Kustomize em vez de Helm por sua simplicidade e integração nativa com kubectl. Para uma aplicação de demonstração, o Kustomize oferece:

- Gerenciamento declarativo de configurações
- Overlays para diferentes ambientes sem duplicação
- Curva de aprendizado mais suave

=== Make e bash CI/CD Local

*Justificativa:* como a esteira deveria ser uma funcionalidade local, então não poderíamos executar a pipeline via Githhub Actions, por exemplo. Assim, resolvi optar por um Makefile que orquestra scripts bash para cada etapa do pipeline. Isso proporciona:

- Universalidade em sistema UNIX
- O bash é uma ferramenta muito comum de ser utilizada em scripts de automação de esteiras remotas

=== NGINX como Proxy

*Justificativa:* O NGINX atua como ponto único de entrada, simulando um ingress controller real:

- Roteamento baseado em headers para diferentes ambientes
- Health checks integrados
- Logging centralizado
- Configuração simples e declarativa

== Estrutura de Ambientes

Implementamos dois ambientes distintos para demonstrar práticas de promoção entre stages:

#table(
  columns: (auto, auto, auto),
  inset: 10pt,
  [*Ambiente*], [*Porta*], [*Propósito*],
  [DES (Desenvolvimento)], [30000], [Testes e validações],
  [PRD (Produção)], [30001], [Versão estável],
)

Os ambientes são isolados em clusters, para simular uma forma de separação existente no quadro real. Foi colocado o proxy que serve como porta de entrada, oferecendo uma camada de segurança inicial para qualquer rede e roteando a chamada de acordo com a identificação do IP. Na realidade, há que se considerar tradeoffs da exposição do ambiente de desenvolvimento: a exposição a rede externa aproxima esse ambiente do de PRD em termos de semelhança, contribuindo para validação mais realista da aplicação no estágio de desenvolvimento. Por outro lado, expor o ambiente de desenvolvimento pode introduzir riscos de segurança, especialmente se não houver controles adequados. Portanto, é crucial implementar medidas de segurança robustas, como firewalls, autenticação e monitoramento contínuo para mitigar esses riscos.

Em termos de versionamento não foram introduzidos nenhum além do controle de artefatos no registro local de imagens do docker. Indo para o desenolvimento real ou prática de mercado é claro que isso não seria feito, utilizando o git+github para VSC e a estratégia de gitflow, por exemplo, para controlar branchs de histórico de entrega e histórico de adição de funcionalidade.

O objetivo principal era a automatização da esteira e a demonstração das capacidades elásticas do k8s e o porque essa flexibilidade é um diferencial em relação a abordagem tecnológica tradicional de VMs na nuvem: com a ideia de componentes efêmeros, que podem ser criados e destruídos a qualquer momento, o k8s permite uma escalabilidade dinâmica e otimização de recursos que não é possível com VMs fixas.

= Guia de Uso

== Pré-requisitos

Antes de iniciar, essa demonstração foi desenvolvida numa máquina Ubuntu 24.04.3. Certifique-se de ter instalado:

- Docker (versão 20.10+)
- Make
- curl
- Git

== Comandos Disponíveis

O Makefile fornece uma interface simplificada para todas as operações. Abaixo estão os comandos disponíveis e suas funcionalidades:

=== Comando Principal

```bash
make all
```

Executa o pipeline completo:
1. Limpa ambiente anterior
2. Configura clusters e registry
3. Compila aplicação Quarkus
4. Constrói imagem Docker
5. Deploy em DES
6. Deploy em PRD
7. Inicia proxy NGINX
8. Executa testes de aceitação

=== Comandos Individuais

#table(
  columns: (auto, auto),
  inset: 8pt,
  align: (left, left),
  [*Comando*], [*Descrição*],
  [`make setup`], [Cria clusters Kind e registry local],
  [`make build`], [Compila aplicação Quarkus com Maven],
  [`make docker-build`], [Constrói imagem Docker],
  [`make deploy-des`], [Deploy no ambiente de desenvolvimento],
  [`make deploy-prd`], [Deploy no ambiente de produção],
  [`make proxy-start`], [Inicia proxy NGINX],
  [`make proxy-test`], [Testa roteamento do proxy],
  [`make proxy-status`], [Verifica status do proxy],
  [`make proxy-logs`], [Exibe logs do NGINX],
  [`make cleanup`], [Remove clusters e containers],
  [`make docs`], [Gera documentação técnica em PDF],
)

=== Versionamento

Para especificar uma versão específica:

```bash
IMAGE_TAG=v1.2.0 make deploy-des
IMAGE_TAG=v1.2.0 make deploy-prd
```

== Testando a Aplicação

=== Acesso Direto aos Ambientes

Após o deploy, você pode acessar cada ambiente diretamente:

```bash
# Ambiente de Desenvolvimento
curl http://localhost:30000/hello

# Ambiente de Produção  
curl http://localhost:30001/hello
```


=== Teste Automatizado

Execute o teste completo de roteamento:

```bash
make proxy-test
```

Este comando valida:
- Conectividade com cada ambiente
- Roteamento correto baseado em headers
- Health checks dos serviços
- Tempo de resposta

= Pipeline CI/CD

== Fluxo de Deploy

O pipeline implementa o seguinte fluxo:

#set enum(numbering: "1.", indent: 1em)

+ *Build*: Compilação da aplicação Quarkus com Maven
  - Execução de testes unitários
  - Geração do JAR otimizado

+ *Containerização*: Construção da imagem Docker
  - Multi-stage build para otimização
  - Camadas cacheadas para builds rápidos

+ *Push para Registry*: Envio para registro local
  - Tag com versionamento semântico
  - Registry compartilhado entre clusters

+ *Deploy com Kustomize*: Aplicação dos manifestos
  - Base comum para todos ambientes
  - Overlays específicos por ambiente

+ *Validação*: Testes de aceitação
  - Health checks
  - Smoke tests funcionais
  - Validação de endpoints


== Testando a Aplicação

=== Acesso Direto aos Ambientes

Após o deploy, você pode acessar cada ambiente diretamente:

```bash
# Ambiente de Desenvolvimento
curl http://localhost:30000/hello

# Ambiente de Produção  
curl http://localhost:30001/hello
```

=== Acesso via Proxy NGINX

O proxy roteia requisições baseado no header `X-Environment`:

 **Porta**: localhost:80
 **Roteamento por IP**:
   `127.x.x.x, 192.168.x.x, 10.x.x.x, 172.16-31.x.x` → **DES**
   `Qualquer outro IP` → **PRD**
 **Headers de Debug**: X-Routed-To, X-Client-IP
 **Endpoints especiais**: `/health`, `/status`

```bash
# Roteamento para DES
curl -v -H "X-Environment: des" http://localhost:80/hello

# Roteamento para PRD
curl -v -H "X-Environment: prd" http://localhost:80/hello

# Status do proxy
curl http://localhost:8080/status

# Testar roteamento
curl -v -H "X-Real-IP: 192.168.1.100" http://localhost:80/hello  # → DES
curl -v -H "X-Real-IP: 8.8.8.8" http://localhost:80/hello       # → PRD

```



= Troubleshooting

== Problemas Comuns

=== Porto 5000 já em uso

```bash
# Para o registry existente
docker stop registry
docker rm registry
```

=== Cluster Kind não responde

```bash
# Recria o cluster
kind delete cluster --name des
make setup
```

=== Aplicação não acessível via NodePort

Em alguns ambientes Docker, use port-forward:

```bash
kubectl port-forward -n des svc/quarkus-app 8080:8080 --context kind-des
```

=== Build Maven falha

Verifique a versão do Java:

```bash
java -version  # Requer Java 17+
```

== Logs e Diagnóstico

Para investigar problemas:

```bash
# Logs do pod
kubectl logs -n des deployment/quarkus-app --context kind-des

# Eventos do cluster
kubectl get events -n des --context kind-des

# Status dos pods
kubectl get pods -n des --context kind-des

# Logs do proxy
docker logs nginx-proxy
```

= Extensões e Melhorias

== Evolução Natural

Este projeto serve como base para aprendizado de implementações mais complexas. Possíveis extensões incluem:

=== Monitoramento
- Prometheus para métricas
- Grafana para visualização

=== Segurança
- Vault para gestão de secrets
- Trivy para scan de vulnerabilidades

=== CI/CD Avançado
- ArgoCD para GitOps completo
- Tekton para pipelines nativas em K8s
- Flux para sincronização automática

= Referências

- Documentação Quarkus: https://quarkus.io
- Kind Documentation: https://kind.sigs.k8s.io
- Kustomize Documentation: https://kustomize.io
- Act GitHub: https://github.com/nektos/act
- Kubernetes Documentation: https://kubernetes.io/docs

#pagebreak()

#align(center)[
  #v(2cm)
  
  #text(14pt, weight: "bold")[
    Apêndice A: Quick Start
  ]
]

#rect(
  fill: rgb("f0f0f0"),
  inset: 15pt,
  radius: 5pt,
)[
  #text(10pt)[
    #set enum(numbering: "1.")
    
    *Início Rápido (8 comandos):*
    
    + Execute o pipeline completo
      ```bash
      make all
      ```
    
    + Teste a aplicação
      ```bash
      curl http://localhost:8080/hello
      ```
    
    + Ambiente de Desenvolvimento
      ```bash
      curl http://localhost:30000/hello
      ```

    + Ambiente de Produção  
      ```bash
      curl http://localhost:30001/hello
      ```
      
    + Roteamento para DES
      ```bash
      curl -v -H "X-Environment: des" http://localhost:80/hello
      ```
      
    + Roteamento para PRD
      ```bash
      curl -v -H "X-Environment: prd" http://localhost:80/hello
      ```
      
    + Status do proxy
      ```bash
      curl http://localhost:8080/status
      ```

    + Testar roteamento
      ```bash
      curl -v -H "X-Real-IP: 192.168.1.100" http://localhost:80/hello  # → DES
      curl -v -H "X-Real-IP: 8.8.8.8" http://localhost:80/hello       # → PRD
      ```
    
  ]
]

#pagebreak()

#align(center)[
  #v(2cm)
  
  #text(14pt, weight: "bold")[
    Apêndice B: Exemplos de Código
  ]
]

== Exemplo de Deployment Kubernetes

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: quarkus-app
  namespace: des
spec:
  replicas: 2
  selector:
    matchLabels:
      app: quarkus-app
  template:
    metadata:
      labels:
        app: quarkus-app
    spec:
      containers:
      - name: quarkus-app
        image: localhost:5000/quarkus-devops-challenge-jvm:latest
        ports:
        - containerPort: 8080
        resources:
          requests:
            memory: "128Mi"
            cpu: "250m"
          limits:
            memory: "512Mi"
            cpu: "500m"
```

== Exemplo de Kustomization

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization

namespace: prd

bases:
  - ../../base

patchesStrategicMerge:
  - service-patch.yaml

replicas:
  - name: quarkus-app
    count: 3

images:
  - name: quarkus-app
    newTag: v1.0.0
```

== Script de Deploy Automatizado

```bash
#!/bin/bash
set -e

# Variáveis
ENVIRONMENT=$1
IMAGE_TAG=$2
IMAGE_NAME="localhost:5000/quarkus-devops-challenge-jvm"

# Build e push da imagem
docker build -t "${IMAGE_NAME}:${IMAGE_TAG}" app/
docker push "${IMAGE_NAME}:${IMAGE_TAG}"

# Deploy com Kustomize
kubectl config use-context "kind-${ENVIRONMENT}"
(cd k8s/overlays/${ENVIRONMENT} && \
 kustomize edit set image "quarkus-app=${IMAGE_NAME}:${IMAGE_TAG}")
kubectl apply -k "k8s/overlays/${ENVIRONMENT}"

# Validação
kubectl wait --for=condition=available \
  deployment/quarkus-app -n "${ENVIRONMENT}" --timeout=120s

echo "Deploy concluído com sucesso!"
```

== Configuração NGINX para Roteamento

```nginx
upstream des_backend {
    server host.docker.internal:30000;
}

upstream prd_backend {
    server host.docker.internal:30001;
}

server {
    listen 80;
    
    location / {
        set $backend "prd_backend";
        
        if ($http_x_environment = "des") {
            set $backend "des_backend";
        }
        
        proxy_pass http://$backend;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
    
    location /health {
        access_log off;
        return 200 "OK\n";
    }
}
```
