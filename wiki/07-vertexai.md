# Módulo 7: Google Vertex AI (Generative AI & Gemini)

O **Google Vertex AI** é a plataforma unificada de machine learning e IA generativa do GCP, disponibilizando os modelos **Gemini** (como Gemini Flash, Pro e Ultra), modelos de embeddings e suporte a chamadas de funções e RAG.

---

## 🟢 Exercícios de Nível Básico

---

### 📝 Exercício 7.1: Listar Modelos e Versões Disponíveis

**Objetivo:** Consultar os modelos de fundação suportados no catálogo.

**Passo a passo:**
```bash
curl -s "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/publishers/google/models"
```

---

### 📝 Exercício 7.2: Invocação de Texto com Gemini (`generateContent`)

**Objetivo:** Enviar um prompt de texto simples para o modelo Gemini e obter a resposta gerada.

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/publishers/google/models/gemini-1.5-flash:generateContent" \
     -H "Content-Type: application/json" \
     -d '{
       "contents": [
         {
           "role": "user",
           "parts": [{"text": "Explique arquitetura serverless no GCP em duas frases curtas."}]
         }
       ],
       "generationConfig": {
         "temperature": 0.7,
         "maxOutputTokens": 150
       }
     }'
```

---

### 📝 Exercício 7.3: Conversação em Multi-turn (Chat Context)

**Objetivo:** Manter o histórico de diálogo entre o usuário e o modelo.

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/publishers/google/models/gemini-1.5-flash:generateContent" \
     -H "Content-Type: application/json" \
     -d '{
       "contents": [
         {"role": "user", "parts": [{"text": "Qual é a capital da França?"}]},
         {"role": "model", "parts": [{"text": "A capital da França é Paris."}]},
         {"role": "user", "parts": [{"text": "Qual é o prato típico mais famoso de lá?"}]}
       ]
     }'
```

---

### 📝 Exercício 7.4: Geração de Embeddings de Texto (`text-embedding-004`)

**Objetivo:** Converter sentenças em vetores matemáticos para busca semântica e RAG.

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/publishers/google/models/text-embedding-004:predict" \
     -H "Content-Type: application/json" \
     -d '{
       "instances": [
         {"content": "Computação em nuvem com alta disponibilidade e tolerância a falhas"}
       ]
     }'
```

---

### 📝 Exercício 7.5: Configuração de Parâmetros de Segurança (Safety Settings)

**Objetivo:** Ajustar limiares de moderação para discursos de ódio, assédio e conteúdo perigoso.

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us-central1/publishers/google/models/gemini-1.5-flash:generateContent" \
     -H "Content-Type: application/json" \
     -d '{
       "contents": [{"role": "user", "parts": [{"text": "Diga uma frase inspiradora"}]}],
       "safetySettings": [
         {"category": "HARM_CATEGORY_HATE_SPEECH", "threshold": "BLOCK_LOW_AND_ABOVE"},
         {"category": "HARM_CATEGORY_DANGEROUS_CONTENT", "threshold": "BLOCK_MEDIUM_AND_ABOVE"}
       ]
     }'
```

---

## 🚀 Exercícios de Nível Intermediário

---

### 📝 Exercício 7.6: Streaming de Respostas em Tempo Real (`streamGenerateContent`)

**Objetivo:** Receber chunks parciais de texto gerados por SSE (Server-Sent Events) para fluidez na interface.

---

### 📝 Exercício 7.7: Chamada de Funções / Uso de Ferramentas (Function Calling)

**Objetivo:** Fornecer schemas JSON de funções da sua aplicação para que o Gemini decida quando acioná-las.

---

### 📝 Exercício 7.8: Integração com SDK Python (`google-genai` / `vertexai`)

**Objetivo:** Conectar o client oficial em Python da biblioteca Gemini ao emulador Floci.

---

### 📝 Exercício 7.9: Entrada Multimodal (Imagem + Prompt de Texto)

**Objetivo:** Enviar imagens codificadas em Base64 para análise visual e extração de dados com Gemini Flash/Pro.

---

### 📝 Exercício 7.10: Pipeline de RAG no GCP (GCS -> Embeddings -> Firestore/Vector Search -> Gemini)

**Objetivo:** Implementar o fluxo completo de enriquecimento de contexto onde documentos no GCS são vetorizados e usados pelo Gemini para responder dúvidas especializadas.
