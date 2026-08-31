# Módulo 3: Google Cloud Firestore / Datastore

O **Google Cloud Firestore** é um banco de dados NoSQL de documentos altamente escalável e flexível (equivalente conceitual ao DynamoDB / MongoDB). Ele organiza os dados em documentos contidos dentro de coleções.

---

## 🟢 Exercícios de Nível Básico

---

### 📝 Exercício 3.1: Criar / Inserir um Documento em uma Coleção

**Objetivo:** Criar um documento na coleção `usuarios` com ID específico.

**Passo a passo:**
```bash
curl -X PATCH "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/databases/(default)/documents/usuarios/usr_100" \
     -H "Content-Type: application/json" \
     -d '{
       "fields": {
         "nome": {"stringValue": "Ana Souza"},
         "email": {"stringValue": "ana@empresa.com"},
         "idade": {"integerValue": "29"},
         "ativo": {"booleanValue": true}
       }
     }'
```

---

### 📝 Exercício 3.2: Ler um Documento pelo ID (Get Document)

**Objetivo:** Consultar o documento `usr_100` diretamente pelo path REST.

**Passo a passo:**
```bash
curl -s "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/databases/(default)/documents/usuarios/usr_100"
```

---

### 📝 Exercício 3.3: Atualizar Campos de um Documento (Update / Patch)

**Objetivo:** Atualizar apenas campos específicos usando máscaras de atualização (`updateMask.fieldPaths`).

**Passo a passo:**
```bash
curl -X PATCH "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/databases/(default)/documents/usuarios/usr_100?updateMask.fieldPaths=idade" \
     -H "Content-Type: application/json" \
     -d '{
       "fields": {
         "idade": {"integerValue": "30"}
       }
     }'
```

---

### 📝 Exercício 3.4: Listar Todos os Documentos de uma Coleção

**Objetivo:** Obter a lista paginada de todos os documentos dentro da coleção `usuarios`.

**Passo a passo:**
```bash
curl -s "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/databases/(default)/documents/usuarios"
```

---

### 📝 Exercício 3.5: Deletar um Documento

**Objetivo:** Remover o documento `usr_100` da coleção.

**Passo a passo:**
```bash
curl -X DELETE "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/databases/(default)/documents/usuarios/usr_100"
```

---

## 🚀 Exercícios de Nível Intermediário

---

### 📝 Exercício 3.6: Subcoleções e Relacionamentos Hierárquicos

**Objetivo:** Modelar dados aninhados criando uma subcoleção de `pedidos` dentro do documento do usuário.

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/databases/(default)/documents/usuarios/usr_100/pedidos" \
     -H "Content-Type: application/json" \
     -d '{
       "fields": {
         "valor": {"doubleValue": 149.90},
         "status": {"stringValue": "PAGO"},
         "criadoEm": {"timestampValue": "2026-08-27T10:00:00Z"}
       }
     }'
```

---

### 📝 Exercício 3.7: Consultas Estruturadas com Filtros (`runQuery`)

**Objetivo:** Executar queries no Firestore com filtros de comparação (onde `idade >= 18`).

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/databases/(default)/documents:runQuery" \
     -H "Content-Type: application/json" \
     -d '{
       "structuredQuery": {
         "from": [{"collectionId": "usuarios"}],
         "where": {
           "fieldFilter": {
             "field": {"fieldPath": "idade"},
             "op": "GREATER_THAN_OR_EQUAL",
             "value": {"integerValue": "18"}
           }
         }
       }
     }'
```

---

### 📝 Exercício 3.8: Operações em Lote (Batch Writes / Commit)

**Objetivo:** Inserir ou modificar múltiplos documentos atomicamente em uma única requisição.

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/databases/(default)/documents:commit" \
     -H "Content-Type: application/json" \
     -d '{
       "writes": [
         {
           "update": {
             "name": "projects/'"$GCP_PROJECT_ID"'/databases/(default)/documents/produtos/prod_1",
             "fields": {"nome": {"stringValue": "Notebook"}, "preco": {"doubleValue": 3500.00}}
           }
         },
         {
           "update": {
             "name": "projects/'"$GCP_PROJECT_ID"'/databases/(default)/documents/produtos/prod_2",
             "fields": {"nome": {"stringValue": "Mouse Sem Fio"}, "preco": {"doubleValue": 120.00}}
           }
         }
       ]
     }'
```

---

### 📝 Exercício 3.9: Uso com SDK Python (`google-cloud-firestore`)

**Objetivo:** Conectar a biblioteca oficial do Firestore ao emulador local Floci.

**Passo a passo:**
1. Crie o script `app_firestore.py`:
   ```python
   import os
   from google.cloud import firestore

   os.environ["FIRESTORE_EMULATOR_HOST"] = "localhost:4588"

   db = firestore.Client(project="projeto-floci-teste")

   # Inserir
   doc_ref = db.collection("clientes").document("cli_1")
   doc_ref.set({"nome": "Carlos", "pontos": 150})

   # Ler
   doc = doc_ref.get()
   print("Cliente recuperado:", doc.to_dict())
   ```
2. Execute o script:
   ```bash
   python app_firestore.py
   ```

---

### 📝 Exercício 3.10: Transações com Consistência Forte

**Objetivo:** Executar leitura e escrita concorrente segura com rollback automático em caso de conflito.
