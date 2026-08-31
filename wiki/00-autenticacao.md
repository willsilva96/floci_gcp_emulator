# Módulo 0.5: Autenticação & Configuração do Ambiente GCP

Ao contrário da nuvem real do Google Cloud onde credenciais OAuth2 / Service Account Keys com assinatura RSA são validadas nos servidores da Google, o **Floci GCP** opera em modo de desenvolvimento local com **Zero-Config Auth**.

No entanto, as bibliotecas clientes oficiais do GCP (Google Cloud SDK, `@google-cloud/*` para Node.js, `google-cloud-*` para Python, Java SDK) necessitam que certas variáveis de ambiente ou configurações de projeto sejam apontadas para o emulador local.

---

## 🛠️ Método 1: Configurando o Google Cloud CLI (`gcloud`)

Para direcionar comandos do `gcloud` ou utilitários para o emulador:

### Passo 1: Criar uma Configuração Local no `gcloud`
```bash
gcloud config configurations create floci-gcp
gcloud config set project projeto-floci-teste
gcloud config set auth/disable_credentials true
```

### Passo 2: Configurar Variáveis de Ambiente dos Emuladores
O ecossistema GCP padroniza nomes de variáveis de ambiente para redirecionar SDKs automaticamente:

- **Google Cloud Storage:** `STORAGE_EMULATOR_HOST=http://<HOST_IP>:4588`
- **Cloud Pub/Sub:** `PUBSUB_EMULATOR_HOST=<HOST_IP>:4588`
- **Cloud Firestore:** `FIRESTORE_EMULATOR_HOST=<HOST_IP>:4588`
- **Cloud BigQuery:** `BIGQUERY_EMULATOR_HOST=http://<HOST_IP>:4588`

---

## 🌐 Método 2: Configuração via Variáveis de Ambiente no Terminal

### No Linux / macOS:
```bash
export GCP_PROJECT_ID="projeto-floci-teste"
export STORAGE_EMULATOR_HOST="http://192.168.1.50:4588"
export PUBSUB_EMULATOR_HOST="192.168.1.50:4588"
export FIRESTORE_EMULATOR_HOST="192.168.1.50:4588"
export BIGQUERY_EMULATOR_HOST="http://192.168.1.50:4588"
```

### No Windows (PowerShell):
```powershell
$env:GCP_PROJECT_ID="projeto-floci-teste"
$env:STORAGE_EMULATOR_HOST="http://192.168.1.50:4588"
$env:PUBSUB_EMULATOR_HOST="192.168.1.50:4588"
$env:FIRESTORE_EMULATOR_HOST="192.168.1.50:4588"
$env:BIGQUERY_EMULATOR_HOST="http://192.168.1.50:4588"
```

### No Windows (CMD):
```cmd
set GCP_PROJECT_ID=projeto-floci-teste
set STORAGE_EMULATOR_HOST=http://192.168.1.50:4588
set PUBSUB_EMULATOR_HOST=192.168.1.50:4588
set FIRESTORE_EMULATOR_HOST=192.168.1.50:4588
set BIGQUERY_EMULATOR_HOST=http://192.168.1.50:4588
```

---

## 📝 Exercício Prático de Autenticação

### 📝 Exercício 0.6: Criar Configuração e Validar Acesso com Projeto Simulado

**Objetivo:** Configurar variáveis de ambiente do projeto fictício e realizar chamadas REST sem necessidade de credenciais de cartão de crédito ou conta Google.

**Passo a passo:**
1. Configure a variável `GCP_PROJECT_ID`:
   ```bash
   export GCP_PROJECT_ID="projeto-floci-teste"
   ```
2. Teste a listagem de buckets Cloud Storage via REST API pura:
   ```bash
   curl -s "http://192.168.1.50:4588/storage/v1/b?project=projeto-floci-teste"
   ```
3. **Resultado Esperado:** Retorno JSON com `{ "kind": "storage#buckets", "items": [] }` indicando resposta com código HTTP 200 de sucesso.
