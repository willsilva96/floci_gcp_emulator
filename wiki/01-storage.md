# Módulo 1: Google Cloud Storage (GCS)

O **Google Cloud Storage (GCS)** é o serviço de armazenamento de objetos em nuvem da GCP (equivalente ao AWS S3). Neste módulo você aprenderá a criar buckets, enviar arquivos, listar, gerenciar controle de acesso e metadados.

---

## 🟢 Exercícios de Nível Básico

---

### 📝 Exercício 1.1: Criar um Bucket de Armazenamento (GCS Bucket)

**Objetivo:** Criar seu primeiro bucket Cloud Storage no Floci GCP via API REST ou `gcloud`.

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/storage/v1/b?project=$GCP_PROJECT_ID" \
     -H "Content-Type: application/json" \
     -d '{"name": "meu-bucket-gcp"}'
```
**Validação:**
```bash
curl -s "http://192.168.1.50:4588/storage/v1/b?project=$GCP_PROJECT_ID"
```

---

### 📝 Exercício 1.2: Upload de Arquivos (Insert Object)

**Objetivo:** Fazer upload de um arquivo de texto para o bucket GCS.

**Passo a passo:**
1. Crie um arquivo local:
   ```bash
   echo "Dados de exemplo para Google Cloud Storage no Floci" > dados.txt
   ```
2. Realize o upload via API de upload direto:
   ```bash
   curl -X POST "http://192.168.1.50:4588/upload/storage/v1/b/meu-bucket-gcp/o?uploadType=media&name=documentos/dados.txt" \
        -H "Content-Type: text/plain" \
        --data-binary @dados.txt
   ```

---

### 📝 Exercício 1.3: Download e Leitura de Objetos (Get Object)

**Objetivo:** Baixar ou exibir o conteúdo do arquivo armazenado no bucket.

**Passo a passo:**
```bash
curl -s "http://192.168.1.50:4588/storage/v1/b/meu-bucket-gcp/o/documentos%2Fdados.txt?alt=media"
```

---

### 📝 Exercício 1.4: Listagem e Filtragem de Objetos

**Objetivo:** Listar todos os arquivos contidos em um bucket com suporte a prefixo.

**Passo a passo:**
```bash
curl -s "http://192.168.1.50:4588/storage/v1/b/meu-bucket-gcp/o?prefix=documentos/"
```

---

### 📝 Exercício 1.5: Remoção de Objetos e Exclusão do Bucket

**Objetivo:** Deletar o objeto do bucket e remover o bucket do projeto.

**Passo a passo:**
1. Deletar objeto:
   ```bash
   curl -X DELETE "http://192.168.1.50:4588/storage/v1/b/meu-bucket-gcp/o/documentos%2Fdados.txt"
   ```
2. Deletar bucket:
   ```bash
   curl -X DELETE "http://192.168.1.50:4588/storage/v1/b/meu-bucket-gcp"
   ```

---

## 🚀 Exercícios de Nível Intermediário

---

### 📝 Exercício 1.6: Versionamento de Objetos (Object Versioning)

**Objetivo:** Habilitar versionamento no bucket GCS para preservar o histórico de alterações.

**Passo a passo:**
1. Crie o bucket:
   ```bash
   curl -X POST "http://192.168.1.50:4588/storage/v1/b?project=$GCP_PROJECT_ID" \
        -H "Content-Type: application/json" \
        -d '{"name": "bucket-versionado", "versioning": {"enabled": true}}'
   ```
2. Envie a versão 1:
   ```bash
   echo "Versão 1" | curl -X POST "http://192.168.1.50:4588/upload/storage/v1/b/bucket-versionado/o?uploadType=media&name=relatorio.txt" --data-binary @-
   ```
3. Envie a versão 2:
   ```bash
   echo "Versão 2 modificada" | curl -X POST "http://192.168.1.50:4588/upload/storage/v1/b/bucket-versionado/o?uploadType=media&name=relatorio.txt" --data-binary @-
   ```
4. Liste todas as gerações/versões do objeto:
   ```bash
   curl -s "http://192.168.1.50:4588/storage/v1/b/bucket-versionado/o?versions=true"
   ```

---

### 📝 Exercício 1.7: Metadados Customizados e Content-Type

**Objetivo:** Atribuir propriedades de metadados customizados (`metadata`) a objetos no GCS.

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/storage/v1/b/meu-bucket-gcp/o/documentos%2Fdados.txt" \
     -H "Content-Type: application/json" \
     -d '{"metadata": {"autor": "wilian", "ambiente": "desenvolvimento"}}'
```

---

### 📝 Exercício 1.8: URLs Assinadas (Signed URLs)

**Objetivo:** Gerar e consumir links pré-autorizados com expiração temporária para download sem autenticação.

**Passo a passo:**
```python
from google.cloud import storage
import datetime
import os

client = storage.Client()
bucket = client.bucket("meu-bucket-gcp")
blob = bucket.blob("documentos/dados.txt")

url = blob.generate_signed_url(
    version="v4",
    expiration=datetime.timedelta(minutes=15),
    method="GET"
)
print("URL Assinada:", url)
```

---

### 📝 Exercício 1.9: Upload em Lote com Python SDK (`google-cloud-storage`)

**Objetivo:** Utilizar a biblioteca cliente oficial da GCP conectando diretamente ao Floci.

**Passo a passo:**
1. Crie o script `upload_gcs.py`:
   ```python
   import os
   from google.cloud import storage

   # Apontando para o emulador
   os.environ["STORAGE_EMULATOR_HOST"] = "http://localhost:4588"

   client = storage.Client(project="projeto-floci-teste")
   bucket = client.bucket("meu-bucket-gcp")

   for i in range(3):
       blob = bucket.blob(f"lote/arquivo_{i}.txt")
       blob.upload_from_string(f"Conteudo do arquivo {i}")
       print(f"Upload concluído: {blob.name}")
   ```
2. Execute o script:
   ```bash
   python upload_gcs.py
   ```

---

### 📝 Exercício 1.10: Gerenciamento de ACLs (Access Control Lists)

**Objetivo:** Definir permissões de leitura pública ou privada em nível de bucket ou objeto.

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/storage/v1/b/meu-bucket-gcp/acl" \
     -H "Content-Type: application/json" \
     -d '{"entity": "allUsers", "role": "READER"}'
```
