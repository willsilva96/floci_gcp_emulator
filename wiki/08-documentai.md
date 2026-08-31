# Módulo 8: Google Cloud Document AI (Intelligent Document Processing & OCR)

O **Google Cloud Document AI** é a plataforma de processamento inteligente de documentos (IDP) e Machine Learning do GCP (equivalente ao AWS Textract). Ele utiliza modelos avançados de visão computacional e NLP para transformar documentos não estruturados (PDFs, TIFF, PNG, JPEG) em dados estruturados.

---

## 🟢 Exercícios de Nível Básico

---

### 📝 Exercício 8.1: Criar um Processador de Documentos (General OCR Processor)

**Objetivo:** Criar uma instância de processador OCR genérico no projeto.

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us/processors" \
     -H "Content-Type: application/json" \
     -d '{
       "type": "OCR_PROCESSOR",
       "displayName": "LeitorOCR-Geral"
     }'
```

---

### 📝 Exercício 8.2: Processamento Síncrono de Imagem Local (`processDocument`)

**Objetivo:** Enviar os bytes brutos de um documento local (PNG ou PDF) codificados em Base64 para extração textual imediata.

**Passo a passo:**
1. Codifique o documento:
   - Linux/Mac: `DOC_B64=$(base64 -w 0 fatura.png)`
   - Windows PowerShell: `$DOC_B64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes("fatura.png"))`
2. Invoque o processador:
   ```bash
   curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us/processors/SEU_PROCESSOR_ID:process" \
        -H "Content-Type: application/json" \
        -d '{
          "rawDocument": {
            "content": "'"$DOC_B64"'",
            "mimeType": "image/png"
          }
        }'
   ```
3. **Resultado:** O Document AI retorna a representação `Document` com o texto consolidado, blocos, parágrafos, linhas e tokens com suas coordenadas de caixas delimitadoras (`boundingPoly`).

---

### 📝 Exercício 8.3: Extração e Filtragem do Texto Completo com `jq`

**Objetivo:** Obter apenas o texto corrido legível retornado pelo processamento.

**Passo a passo:**
```bash
curl -s -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us/processors/SEU_PROCESSOR_ID:process" \
     -H "Content-Type: application/json" \
     -d "{\"rawDocument\": {\"content\": \"$DOC_B64\", \"mimeType\": \"image/png\"}}" \
     | jq -r '.document.text'
```

---

### 📝 Exercício 8.4: Processador Especializado de Formulários (Form Parser)

**Objetivo:** Criar e executar um analisador de formulários que extrai pares chave-valor (`formFields`).

**Passo a passo:**
1. Crie o processador do tipo `FORM_PARSER_PROCESSOR`:
   ```bash
   curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us/processors" \
        -H "Content-Type: application/json" \
        -d '{"type": "FORM_PARSER_PROCESSOR", "displayName": "FormParser-Geral"}'
   ```
2. Invoque o processador com uma ficha cadastral ou formulário.
3. Inspecione o objeto `document.pages[].formFields[]` com as relações de `fieldName` e `fieldValue`.

---

### 📝 Exercício 8.5: Listagem e Desativação de Processadores

**Objetivo:** Consultar todos os processadores criados e desativá-los quando não estiverem em uso.

**Passo a passo:**
```bash
# Listar
curl -s "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us/processors"

# Desativar (Disable)
curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us/processors/SEU_PROCESSOR_ID:disable"
```

---

## 🚀 Exercícios de Nível Intermediário

---

### 📝 Exercício 8.6: Extração de Tabelas Estruturadas e Células

**Objetivo:** Identificar cabeçalhos, linhas e colunas de tabelas presentes em relatórios financeiros.

**Passo a passo:**
```bash
curl -s -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us/processors/SEU_PROCESSOR_ID:process" \
     -H "Content-Type: application/json" \
     -d "{\"rawDocument\": {\"content\": \"$DOC_B64\", \"mimeType\": \"application/pdf\"}}" \
     | jq -r '.document.pages[].tables[].bodyRows[].cells[].layout.textAnchor.content // empty'
```

---

### 📝 Exercício 8.7: Parser Especializado em Faturas e Recibos (Invoice / Expense Parser)

**Objetivo:** Utilizar modelos pré-treinados para extrair entidades especializadas (número da nota, CNPJ/CPF, data de emissão, itens de linha e valor total).

**Passo a passo:**
1. Crie o processador `INVOICE_PROCESSOR`:
   ```bash
   curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us/processors" \
        -H "Content-Type: application/json" \
        -d '{"type": "INVOICE_PROCESSOR", "displayName": "ParserFaturas"}'
   ```
2. Processe uma nota fiscal e filtre o array `document.entities[]` verificando campos como `total_amount`, `invoice_date` e `supplier_name`.

---

### 📝 Exercício 8.8: Processamento em Lote Assíncrono com GCS (`batchProcessDocuments`)

**Objetivo:** Enviar múltiplos PDFs volumosos armazenados no Cloud Storage para processamento assíncrono em segundo plano gravando os resultados no GCS.

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/locations/us/processors/SEU_PROCESSOR_ID:batchProcess" \
     -H "Content-Type: application/json" \
     -d '{
       "inputDocuments": {
         "gcsPrefix": {
           "gcsUriPrefix": "gs://meu-bucket-gcp/entrada-documentos/"
         }
       },
       "documentOutputConfig": {
         "gcsOutputConfig": {
           "gcsUri": "gs://meu-bucket-gcp/saida-ocr/"
         }
       }
     }'
```

---

### 📝 Exercício 8.9: Integração com SDK Python (`google-cloud-documentai`)

**Objetivo:** Criar um script em Python para ler faturas e imprimir campos estruturados.

**Passo a passo:**
1. Crie o arquivo `parse_doc.py`:
   ```python
   import os
   from google.cloud import documentai

   client = documentai.DocumentProcessorServiceClient()
   name = client.processor_path("projeto-floci-teste", "us", "SEU_PROCESSOR_ID")

   with open("fatura.pdf", "rb") as image:
       image_content = image.read()

   raw_document = documentai.RawDocument(content=image_content, mime_type="application/pdf")
   request = documentai.ProcessRequest(name=name, raw_document=raw_document)
   result = client.process_document(request=request)
   document = result.document

   print("Texto extraído com sucesso:")
   print(document.text[:300])
   ```

---

### 📝 Exercício 8.10: Pipeline de IDP Serverless (GCS Trigger -> Cloud Functions -> Document AI -> BigQuery)

**Objetivo:** Arquitetar um fluxo automatizado: ao receber um PDF no bucket GCS, a Cloud Function invoca o Document AI e insere os dados da fatura na tabela do BigQuery.
