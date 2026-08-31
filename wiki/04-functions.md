# Módulo 4: Google Cloud Functions (Serverless Compute)

O **Google Cloud Functions** é uma plataforma de computação sem servidor orientada a eventos e HTTP (equivalente ao AWS Lambda). No Floci GCP, o código é instanciado em containers efêmeros via Docker socket.

---

## 🟢 Exercícios de Nível Básico

---

### 📝 Exercício 4.1: Escrever o Código Fonte da Cloud Function

**Objetivo:** Criar uma Cloud Function HTTP em Node.js ou Python.

**Passo a passo:**
1. Crie o arquivo `index.js`:
   ```javascript
   exports.saudacaoHttp = (req, res) => {
       const nome = req.query.nome || req.body.nome || "Visitante GCP";
       res.status(200).json({
           mensagem: `Olá, ${nome}! Executado no Cloud Functions via Floci.`,
           timestamp: new Date().toISOString()
       });
   };
   ```
2. Crie o arquivo `package.json`:
   ```json
   {
     "name": "minha-funcao-gcp",
     "version": "1.0.0",
     "main": "index.js"
   }
   ```
3. Compacte os arquivos: `zip funcao.zip index.js package.json`.

---

### 📝 Exercício 4.2: Fazer Deploy da Cloud Function

**Objetivo:** Registrar a função no Floci GCP apontando para o arquivo compactado ou upload direto.

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/functions" \
     -H "Content-Type: application/json" \
     -d '{
       "name": "projects/'"$GCP_PROJECT_ID"'/locations/us-central1/functions/saudacao",
       "entryPoint": "saudacaoHttp",
       "runtime": "nodejs18",
       "httpsTrigger": {}
     }'
```

---

### 📝 Exercício 4.3: Invocar a Cloud Function via HTTP GET / POST

**Objetivo:** Chamar a função diretamente pelo endpoint REST.

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/us-central1/saudacao" \
     -H "Content-Type: application/json" \
     -d '{"nome": "Engenheiro GCP"}'
```

---

### 📝 Exercício 4.4: Inspecionar Detalhes da Função (GetFunction)

**Objetivo:** Consultar as configurações de runtime, status e endpoints da função.

**Passo a passo:**
```bash
curl -s "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/functions/saudacao"
```

---

### 📝 Exercício 4.5: Deletar a Cloud Function

**Objetivo:** Remover a função do ambiente.

**Passo a passo:**
```bash
curl -X DELETE "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/functions/saudacao"
```

---

## 🚀 Exercícios de Nível Intermediário

---

### 📝 Exercício 4.6: Variáveis de Ambiente e Configuração de Recursos

**Objetivo:** Injetar variáveis de ambiente personalizadas (`environmentVariables`) e definir limites de memória (`availableMemoryMb`).

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/functions" \
     -H "Content-Type: application/json" \
     -d '{
       "name": "projects/'"$GCP_PROJECT_ID"'/locations/us-central1/functions/funcao-env",
       "entryPoint": "handler",
       "runtime": "nodejs18",
       "availableMemoryMb": 256,
       "timeout": "30s",
       "environmentVariables": {
         "APP_ENV": "staging",
         "API_SECRET": "minha_chave_secreta"
       }
     }'
```

---

### 📝 Exercício 4.7: Event-Driven Function com Gatilho Pub/Sub (Event Trigger)

**Objetivo:** Disparar a Cloud Function automaticamente sempre que uma mensagem for publicada em um tópico do Pub/Sub.

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/functions" \
     -H "Content-Type: application/json" \
     -d '{
       "name": "projects/'"$GCP_PROJECT_ID"'/locations/us-central1/functions/processador-pedidos",
       "entryPoint": "processarMensagemPubSub",
       "runtime": "nodejs18",
       "eventTrigger": {
         "eventType": "google.pubsub.topic.publish",
         "resource": "projects/'"$GCP_PROJECT_ID"'/topics/topico-pedidos"
       }
     }'
```

---

### 📝 Exercício 4.8: Gatilho de Armazenamento Cloud Storage (GCS Trigger)

**Objetivo:** Executar código automaticamente quando novos arquivos forem adicionados em um bucket GCS.

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/functions" \
     -H "Content-Type: application/json" \
     -d '{
       "name": "projects/'"$GCP_PROJECT_ID"'/locations/us-central1/functions/redimensionador-fotos",
       "entryPoint": "aoCriarObjeto",
       "runtime": "python311",
       "eventTrigger": {
         "eventType": "google.storage.object.finalize",
         "resource": "projects/'"$GCP_PROJECT_ID"'/buckets/meu-bucket-gcp"
       }
     }'
```

---

### 📝 Exercício 4.9: Cloud Function em Python com `functions-framework`

**Objetivo:** Criar e rodar uma função em Python com a especificação padrão do GCP Functions Framework.

**Passo a passo:**
1. Crie o arquivo `main.py`:
   ```python
   import functions_framework

   @functions_framework.http
   def ola_gcp(request):
       request_json = request.get_json(silent=True)
       request_args = request.args

       if request_json and "nome" in request_json:
           nome = request_json["nome"]
       elif request_args and "nome" in request_args:
           nome = request_args["nome"]
       else:
           nome = "Mundo GCP"
       return f"Olá, {nome}!"
   ```

---

### 📝 Exercício 4.10: Monitoramento e Logs de Execução

**Objetivo:** Acompanhar saídas do `console.log` e `print` inspecionando os logs do container Floci GCP.
