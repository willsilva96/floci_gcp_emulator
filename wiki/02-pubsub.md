# Módulo 2: Google Cloud Pub/Sub

O **Google Cloud Pub/Sub** é um serviço de mensageria assíncrona global corporativo (equivalente ao SNS + SQS combinados na AWS). Ele suporta comunicação desacoplada Many-to-Many com garantias de entrega At-Least-Once.

---

## 🟢 Exercícios de Nível Básico

---

### 📝 Exercício 2.1: Criar um Tópico no Pub/Sub

**Objetivo:** Criar o tópico `topico-pedidos` no projeto.

**Passo a passo:**
```bash
curl -X PUT "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/topics/topico-pedidos"
```
**Validação:**
```bash
curl -s "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/topics"
```

---

### 📝 Exercício 2.2: Criar uma Assinatura (Pull Subscription)

**Objetivo:** Criar uma assinatura do tipo Pull para ler mensagens do tópico `topico-pedidos`.

**Passo a passo:**
```bash
curl -X PUT "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/subscriptions/sub-pedidos" \
     -H "Content-Type: application/json" \
     -d "{\"topic\": \"projects/$GCP_PROJECT_ID/topics/topico-pedidos\"}"
```

---

### 📝 Exercício 2.3: Publicar Mensagens no Tópico (Publish)

**Objetivo:** Publicar uma mensagem codificada em Base64 no tópico.

**Passo a passo:**
1. Crie a mensagem codificada:
   - Linux/Mac: `MSG_B64=$(echo -n '{"pedidoId": 1001, "valor": 250.00}' | base64)`
   - Windows PowerShell: `$MSG_B64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes('{"pedidoId": 1001, "valor": 250.00}'))`
2. Envie para a API:
   ```bash
   curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/topics/topico-pedidos:publish" \
        -H "Content-Type: application/json" \
        -d "{\"messages\": [{\"data\": \"$MSG_B64\"}]}"
   ```

---

### 📝 Exercício 2.4: Consumir Mensagens via Pull (Pull & Decode)

**Objetivo:** Obter as mensagens pendentes na assinatura.

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/subscriptions/sub-pedidos:pull" \
     -H "Content-Type: application/json" \
     -d '{"maxMessages": 5}'
```

---

### 📝 Exercício 2.5: Confirmar Mensagens Processadas (Acknowledge / ACK)

**Objetivo:** Enviar a confirmação de leitura (`ackIds`) para que o Pub/Sub remova a mensagem da fila.

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/subscriptions/sub-pedidos:acknowledge" \
     -H "Content-Type: application/json" \
     -d '{"ackIds": ["SEU_ACK_ID_AQUI"]}'
```

---

## 🚀 Exercícios de Nível Intermediário

---

### 📝 Exercício 2.6: Filtros de Atributos em Assinaturas (Subscription Filters)

**Objetivo:** Criar assinaturas que recebem apenas mensagens com atributos específicos (ex: `attributes.tipo = "VIP"`).

**Passo a passo:**
```bash
curl -X PUT "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/subscriptions/sub-pedidos-vip" \
     -H "Content-Type: application/json" \
     -d "{
       \"topic\": \"projects/$GCP_PROJECT_ID/topics/topico-pedidos\",
       \"filter\": \"attributes.tipo = \\\"VIP\\\"\"
     }"
```

---

### 📝 Exercício 2.7: Tópico de Mensagens Mortas (Dead Letter Topic - DLT)

**Objetivo:** Encaminhar automaticamente mensagens que falharem no processamento após $N$ tentativas para um tópico de quarentena.

**Passo a passo:**
1. Crie o tópico de Dead Letter:
   ```bash
   curl -X PUT "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/topics/topico-pedidos-dlt"
   ```
2. Crie a assinatura configurando a `deadLetterPolicy`:
   ```bash
   curl -X PUT "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/subscriptions/sub-com-dlt" \
        -H "Content-Type: application/json" \
        -d "{
          \"topic\": \"projects/$GCP_PROJECT_ID/topics/topico-pedidos\",
          \"deadLetterPolicy\": {
            \"deadLetterTopic\": \"projects/$GCP_PROJECT_ID/topics/topico-pedidos-dlt\",
            \"maxDeliveryAttempts\": 5
          }
        }"
   ```

---

### 📝 Exercício 2.8: Padrão Fanout com Múltiplas Assinaturas

**Objetivo:** Distribuir a mesma mensagem em paralelo para assinaturas de auditoria, faturamento e estoque.

**Passo a passo:**
1. Crie as assinaturas `sub-estoque` e `sub-faturamento` associadas ao mesmo tópico `topico-pedidos`.
2. Publique uma mensagem no tópico.
3. Realize o Pull em ambas as assinaturas e confirme que cada uma recebeu uma cópia independente da mensagem.

---

### 📝 Exercício 2.9: Consumo Contínuo com StreamingPull via Python SDK

**Objetivo:** Utilizar o cliente oficial `google-cloud-pubsub` com callback em tempo real.

**Passo a passo:**
1. Crie o script `consumer_pubsub.py`:
   ```python
   import os
   from google.cloud import pubsub_v1

   os.environ["PUBSUB_EMULATOR_HOST"] = "localhost:4588"

   project_id = "projeto-floci-teste"
   subscription_id = "sub-pedidos"

   subscriber = pubsub_v1.SubscriberClient()
   sub_path = subscriber.subscription_path(project_id, subscription_id)

   def callback(message):
       print(f"Mensagem recebida: {message.data.decode('utf-8')}")
       print(f"Atributos: {message.attributes}")
       message.ack()

   streaming_pull_future = subscriber.subscribe(sub_path, callback=callback)
   print(f"Ouvindo mensagens em {sub_path}...")
   ```
2. Execute o script e faça publicações em outro terminal para observar o processamento assíncrono.

---

### 📝 Exercício 2.10: Limpeza de Recursos do Pub/Sub

**Objetivo:** Excluir assinaturas e tópicos criados.

**Passo a passo:**
```bash
curl -X DELETE "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/subscriptions/sub-pedidos"
curl -X DELETE "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/topics/topico-pedidos"
```
