# Módulo 9: Google Cloud Tasks & Cloud Scheduler (Task Queues & Cron Jobs)

O **Google Cloud Tasks** é um serviço totalmente gerenciado de filas de tarefas que permite executar, despachar e realizar a entrega assíncrona de um grande volume de tarefas independentes com controle de taxa (*rate limiting*) e retentativas configuráveis. O **Cloud Scheduler** gerencia o disparo periódico (Cron Jobs).

---

## 🟢 Exercícios de Nível Básico

---

### 📝 Exercício 9.1: Criar uma Fila de Tarefas (Queue)

**Objetivo:** Criar uma fila chamada `fila-emails` definindo limites de envio.

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/queues" \
     -H "Content-Type: application/json" \
     -d '{
       "name": "projects/'"$GCP_PROJECT_ID"'/locations/us-central1/queues/fila-emails"
     }'
```

---

### 📝 Exercício 9.2: Criar e Enfileirar uma Tarefa HTTP (CreateTask)

**Objetivo:** Agendar uma requisição HTTP POST para um endpoint de webhook.

**Passo a passo:**
1. Codifique o corpo da requisição:
   - Linux/Mac: `BODY_B64=$(echo -n '{"email": "cliente@email.com", "assunto": "Bem-vindo"}' | base64)`
   - Windows PowerShell: `$BODY_B64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes('{"email": "cliente@email.com", "assunto": "Bem-vindo"}'))`
2. Envie a tarefa:
   ```bash
   curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/queues/fila-emails/tasks" \
        -H "Content-Type: application/json" \
        -d '{
          "task": {
            "httpRequest": {
              "httpMethod": "POST",
              "url": "http://192.168.1.50:4588/us-central1/saudacao",
              "headers": {"Content-Type": "application/json"},
              "body": "'"$BODY_B64"'"
            }
          }
        }'
   ```

---

### 📝 Exercício 9.3: Agendamento Futuro de Tarefas (`scheduleTime`)

**Objetivo:** Enfileirar uma tarefa para ser executada apenas após um atraso específico (ex: daqui a 5 minutos).

**Passo a passo:**
```bash
# Execução agendada para daqui a 5 minutos
SCHEDULE_TIME=$(date -u -d "+5 minutes" +"%Y-%m-%dT%H:%M:%SZ" 2>/dev/null || echo "2026-08-27T16:00:00Z")

curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/queues/fila-emails/tasks" \
     -H "Content-Type: application/json" \
     -d '{
       "task": {
         "scheduleTime": "'"$SCHEDULE_TIME"'",
         "httpRequest": {
           "httpMethod": "POST",
           "url": "http://192.168.1.50:4588/us-central1/saudacao",
           "body": "'"$BODY_B64"'"
         }
       }
     }'
```

---

### 📝 Exercício 9.4: Consultar Detalhes e Status da Fila

**Objetivo:** Obter as métricas e configurações da fila.

**Passo a passo:**
```bash
curl -s "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/queues/fila-emails"
```

---

### 📝 Exercício 9.5: Pausar e Retomar uma Fila de Tarefas

**Objetivo:** Interromper temporariamente o envio de tarefas sem apagá-las.

**Passo a passo:**
```bash
# Pausar
curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/queues/fila-emails:pause"

# Retomar
curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/queues/fila-emails:resume"
```

---

## 🚀 Exercícios de Nível Intermediário

---

### 📝 Exercício 9.6: Controle de Taxa e Concorrência (Rate Limits & Max Concurrent Dispatches)

**Objetivo:** Configurar a fila para processar no máximo 5 requisições por segundo (`maxDispatchesPerSecond`) e no máximo 2 simultâneas (`maxConcurrentDispatches`) para proteger microsserviços legados.

**Passo a passo:**
```bash
curl -X PATCH "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/queues/fila-emails?updateMask=rateLimits" \
     -H "Content-Type: application/json" \
     -d '{
       "rateLimits": {
         "maxDispatchesPerSecond": 5.0,
         "maxConcurrentDispatches": 2
       }
     }'
```

---

### 📝 Exercício 9.7: Configuração de Política de Retentativas (Retry Config)

**Objetivo:** Definir número máximo de tentativas (`maxAttempts`), backoff exponencial e timeout de retentativa.

**Passo a passo:**
```bash
curl -X PATCH "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/queues/fila-emails?updateMask=retryConfig" \
     -H "Content-Type: application/json" \
     -d '{
       "retryConfig": {
         "maxAttempts": 5,
         "minBackoff": "1s",
         "maxBackoff": "60s",
         "maxDoublings": 3
       }
     }'
```

---

### 📝 Exercício 9.8: Forçar a Execução Imediata de uma Tarefa (`runTask`)

**Objetivo:** Disparar manualmente a execução de uma tarefa agendada sem esperar o `scheduleTime`.

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/queues/fila-emails/tasks/NOME_DA_TASK:run"
```

---

### 📝 Exercício 9.9: Agendamento Recorrente com Cloud Scheduler (Cron Jobs)

**Objetivo:** Criar um job agendado para disparar uma requisição HTTP ou publicar no Pub/Sub a cada 10 minutos (`*/10 * * * *`).

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/jobs" \
     -H "Content-Type: application/json" \
     -d '{
       "name": "projects/'"$GCP_PROJECT_ID"'/locations/us-central1/jobs/job-relatorio-diario",
       "schedule": "0 8 * * *",
       "timeZone": "America/Sao_Paulo",
       "httpTarget": {
         "uri": "http://192.168.1.50:4588/us-central1/gerar-relatorio",
         "httpMethod": "POST"
       }
     }'
```

---

### 📝 Exercício 9.10: Limpeza e Purgamento de Tarefas (`purgeQueue`)

**Objetivo:** Esvaziar todas as tarefas pendentes na fila e deletar o recurso.

**Passo a passo:**
```bash
# Limpar tarefas
curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/queues/fila-emails:purge"

# Deletar fila
curl -X DELETE "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/queues/fila-emails"
```
