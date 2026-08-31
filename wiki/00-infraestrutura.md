# Módulo 0: Subida e Infraestrutura (Docker / Docker Compose)

Este módulo aborda a preparação do ambiente, validação de portas, configuração de acesso via rede local (LAN) e diagnóstico do container Floci GCP.

---

### 📝 Exercício 0.1: Subida do Serviço Floci GCP via Docker Compose

**Objetivo:** Iniciar o container do Floci GCP configurado para aceitar tráfego de qualquer interface da rede local na porta `4588`.

**Passo a passo:**
1. Navegue até a raiz do projeto:
   ```bash
   cd D:\Git\floci_gcp_emulator
   ```
2. Execute o comando para subir o container em background:
   ```bash
   docker compose up -d
   ```
3. Verifique o status do container:
   ```bash
   docker compose ps
   ```

---

### 📝 Exercício 0.2: Validação da Integridade (Health Check) via cURL

**Objetivo:** Validar se os serviços internos do Floci GCP estão operacionais através da API de integridade.

**Passo a passo:**
1. Execute a chamada cURL no terminal (substitua `localhost` pelo IP local caso esteja em outra máquina):
   ```bash
   curl http://localhost:4588/_floci/health
   ```
2. **Resultado Esperado:** Um JSON detalhando os serviços ativos (`storage`, `pubsub`, `firestore`, `functions`, `bigquery`, `secretmanager`) com status `running`.

---

### 📝 Exercício 0.3: Teste de Acesso via Rede Local (LAN)

**Objetivo:** Validar que a porta `4588` está exposta corretamente para outros dispositivos da rede Wi-Fi/Ethernet.

**Passo a passo:**
1. Identifique o IP da sua máquina host:
   - Windows: `ipconfig` (Ex: `192.168.1.50`)
   - Linux/Mac: `hostname -I`
2. Execute o script de teste incluído no repositório:
   - **PowerShell:**
     ```powershell
     .\test-connection.ps1 -HostIP "192.168.1.50"
     ```
   - **Bash:**
     ```bash
     chmod +x test-connection.sh
     ./test-connection.sh 192.168.1.50
     ```

---

### 📝 Exercício 0.4: Inspeção e Leitura de Logs de Diagnóstico

**Objetivo:** Aprender a monitorar requisições em tempo real e identificar falhas de execução.

**Passo a passo:**
1. Abra um terminal para acompanhar os logs em modo "follow":
   ```bash
   docker compose logs -f floci-gcp
   ```
2. Em outro terminal, faça uma chamada qualquer ao Floci GCP e veja os eventos aparecendo no log.

---

### 📝 Exercício 0.5: Reinicialização Limpa e Destruição de Infraestrutura

**Objetivo:** Aprender o ciclo de vida completo de parada e limpeza do ambiente local.

**Passo a passo:**
1. Pare o serviço mantendo volumes:
   ```bash
   docker compose stop
   ```
2. Remova os containers e redes temporárias:
   ```bash
   docker compose down
   ```

---

## 🚀 Exercícios de Nível Intermediário

---

### 📝 Exercício 0.6: Filtro de Inicialização Seletiva de Serviços

**Objetivo:** Otimizar o consumo de memória iniciando apenas um subconjunto de serviços (ex: apenas `storage` e `pubsub`).

**Conceito:** A variável `SERVICES` no ambiente do Floci controla quais subsistemas são inicializados na subida do container.

**Passo a passo:**
1. Altere temporariamente a variável `SERVICES` no `.env` ou via comando:
   ```bash
   SERVICES="storage,pubsub" docker compose up -d
   ```
2. Inspecione o endpoint de health:
   ```bash
   curl -s http://localhost:4588/_floci/health
   ```
3. Observe que apenas os serviços selecionados estarão com status `running`, economizando memória e CPU.

---

### 📝 Exercício 0.7: Validação de Conectividade do Docker Socket Interno

**Objetivo:** Verificar se o container do Floci GCP consegue se comunicar com o Docker Host via `/var/run/docker.sock` para inicializar sidecars (como Cloud Functions e UI).

**Passo a passo:**
1. Execute uma inspeção dentro do container do Floci:
   ```bash
   docker compose exec floci-gcp ls -la /var/run/docker.sock
   ```
2. **Resultado Esperado:** O arquivo deve existir como um socket Unix (`srw-rw----` ou `srwxrwxrwx`).
3. Se o arquivo não existir, revise o volume montado no `docker-compose.yml`.

---

### 📝 Exercício 0.8: Habilitação de Modo Debug e Rastreamento Detalhado de Requisições

**Objetivo:** Ativar o modo verboso (`DEBUG=1`) para analisar headers, payloads e rotas REST recebidas pelo emulador.

**Passo a passo:**
1. Suba o container com a flag de depuração ativada:
   ```bash
   DEBUG=1 docker compose up -d
   ```
2. Monitore os logs em tempo real:
   ```bash
   docker compose logs -f floci-gcp
   ```
3. Em outro terminal, envie qualquer requisição HTTP ou gRPC e observe o log estruturado do tráfego.

---

### 📝 Exercício 0.9: Integração de Rede Bridge Personalizada entre Containers

**Objetivo:** Conectar uma aplicação externa rodando em outro container Docker na mesma rede do Floci sem passar pela porta exposta no host.

**Passo a passo:**
1. Descubra o nome da rede criada pelo Compose:
   ```bash
   docker network ls | grep floci
   ```
2. Execute um container Alpine/Curl conectado diretamente na mesma rede interna:
   ```bash
   docker run --rm --network floci_gcp_emulator_default curlimages/curl -s http://floci-gcp:4588/_floci/health
   ```
3. Note como o nome do serviço `floci-gcp` é resolvido automaticamente pelo DNS interno do Docker.

---

### 📝 Exercício 0.10: Coleta de Métricas e Status dos Serviços via cURL

**Objetivo:** Extrair programaticamente o status de saúde dos serviços emulados para uso em scripts de automação ou CI/CD.

**Passo a passo:**
- **No Linux/macOS (usando `jq`):**
   ```bash
   curl -s http://localhost:4588/_floci/health | jq '.services'
   ```
- **No Windows (PowerShell):**
   ```powershell
   (Invoke-RestMethod -Uri "http://localhost:4588/_floci/health").services
   ```
- **Validação:** Crie uma validação condicional simples que garanta que o serviço `storage` está `running` antes de rodar seus testes.
