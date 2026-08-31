# Módulo 10: Google Cloud Run (Serverless Containers)

O **Google Cloud Run** é a principal plataforma de computação sem servidor do GCP, permitindo executar containers Docker diretamente sem necessidade de gerenciar nós de Kubernetes. Ele escala automaticamente a partir do zero até milhares de instâncias em resposta a requisições HTTP e eventos.

---

## 🟢 Exercícios de Nível Básico

---

### 📝 Exercício 10.1: Estruturar a Aplicação e Dockerfile

**Objetivo:** Criar um microserviço HTTP empacotado em container para rodar no Cloud Run.

**Passo a passo:**
1. Crie o arquivo `server.js`:
   ```javascript
   const http = require("http");
   const port = process.env.PORT || 8080;

   const server = http.createServer((req, res) => {
       res.writeHead(200, { "Content-Type": "application/json" });
       res.end(JSON.stringify({
           servico: "cloud-run-demo",
           mensagem: "Container executado com sucesso no Cloud Run!",
           instancia: process.env.K_REVISION || "rev-local"
       }));
   });

   server.listen(port, () => {
       console.log(`Servidor ouvindo na porta ${port}`);
   });
   ```
2. Crie o `Dockerfile`:
   ```dockerfile
   FROM node:18-alpine
   WORKDIR /app
   COPY server.js .
   ENV PORT=8080
   EXPOSE 8080
   CMD ["node", "server.js"]
   ```

---

### 📝 Exercício 10.2: Deploy do Serviço no Cloud Run (CreateService)

**Objetivo:** Publicar a definição do serviço apontando para uma imagem Docker.

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/services" \
     -H "Content-Type: application/json" \
     -d '{
       "apiVersion": "serving.knative.dev/v1",
       "kind": "Service",
       "metadata": {
         "name": "meu-app-run",
         "namespace": "'"$GCP_PROJECT_ID"'"
       },
       "spec": {
         "template": {
           "spec": {
             "containers": [
               {
                 "image": "node:18-alpine",
                 "resources": {
                   "limits": {"memory": "256Mi", "cpu": "1"}
                 }
               }
             ]
           }
         }
       }
     }'
```

---

### 📝 Exercício 10.3: Invocar o Serviço Cloud Run via HTTP

**Objetivo:** Enviar uma requisição HTTP para o endpoint gerado do serviço.

**Passo a passo:**
```bash
curl -s "http://192.168.1.50:4588/us-central1/meu-app-run"
```

---

### 📝 Exercício 10.4: Consultar Detalhes e Status de Saúde do Serviço

**Objetivo:** Obter URLs públicas, condições de prontidão (`Ready`) e última revisão criada.

**Passo a passo:**
```bash
curl -s "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/services/meu-app-run"
```

---

### 📝 Exercício 10.5: Deletar o Serviço Cloud Run

**Objetivo:** Encerrar o serviço e remover seus containers associados.

**Passo a passo:**
```bash
curl -X DELETE "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/services/meu-app-run"
```

---

## 🚀 Exercícios de Nível Intermediário

---

### 📝 Exercício 10.6: Configuração de Variáveis de Ambiente e Injeção de Segredos

**Objetivo:** Passar variáveis de configuração e montar segredos do Secret Manager dentro do container.

**Passo a passo:**
```bash
curl -X PUT "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/services/meu-app-run" \
     -H "Content-Type: application/json" \
     -d '{
       "spec": {
         "template": {
           "spec": {
             "containers": [
               {
                 "image": "node:18-alpine",
                 "env": [
                   {"name": "NODE_ENV", "value": "production"},
                   {"name": "LOG_LEVEL", "value": "info"}
                 ]
               }
             ]
           }
         }
       }
     }'
```

---

### 📝 Exercício 10.7: Concorrência e Auto-Scaling (Min/Max Instances)

**Objetivo:** Ajustar o número máximo de requisições simultâneas por container (`containerConcurrency`) e limites de escalabilidade (`minScale` e `maxScale`).

**Passo a passo:**
```bash
curl -X PUT "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/services/meu-app-run" \
     -H "Content-Type: application/json" \
     -d '{
       "spec": {
         "template": {
           "metadata": {
             "annotations": {
               "autoscaling.knative.dev/minScale": "1",
               "autoscaling.knative.dev/maxScale": "10"
             }
           },
           "spec": {
             "containerConcurrency": 80
           }
         }
       }
     }'
```

---

### 📝 Exercício 10.8: Divisão de Tráfego e Canary Deployments (Traffic Splitting)

**Objetivo:** Direcionar 80% do tráfego para a versão estável e 20% para uma nova versão de teste (Canary).

**Passo a passo:**
```bash
curl -X PUT "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/services/meu-app-run" \
     -H "Content-Type: application/json" \
     -d '{
       "spec": {
         "traffic": [
           {"revisionName": "meu-app-run-00001", "percent": 80},
           {"revisionName": "meu-app-run-00002", "percent": 20}
         ]
       }
     }'
```

---

### 📝 Exercício 10.9: Integração Event-Driven com Cloud Pub/Sub Push

**Objetivo:** Receber mensagens do Pub/Sub via endpoint HTTP exposto no Cloud Run.

---

### 📝 Exercício 10.10: Cloud Run Jobs (Processamento Batch em Segundo Plano)

**Objetivo:** Executar tarefas batch finitas que executam até a conclusão sem necessidade de manter uma porta HTTP aberta.
