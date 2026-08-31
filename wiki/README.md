# 📚 Wiki de Aprendizado Prático: Floci & Google Cloud Platform (GCP) Services

Esta wiki foi criada para guiá-lo no aprendizado prático da arquitetura de nuvem utilizando o **Floci GCP** como emulador local e na rede (LAN).

---

## 🗂️ Estrutura dos Exercícios

A wiki está organizada por módulos de serviço GCP. Cada módulo contém **exercícios práticos de nível Básico e Intermediário** com passo a passo executável via `gcloud`, APIs REST (`cURL`) ou SDKs (Python / Node.js):

1. [**Módulo 0: Subida e Infraestrutura (Docker / Docker Compose)**](00-infraestrutura.md) *(10 exercícios: Subida, Healthcheck, LAN, Logs, Filtro de Serviços, Docker Socket, Debug e Métricas)*
2. [**Módulo 0.5: Autenticação & Configuração do Ambiente GCP**](00-autenticacao.md) *(Configuração de Projetos, Variáveis de Emuladores `STORAGE_EMULATOR_HOST`, `PUBSUB_EMULATOR_HOST`, `FIRESTORE_EMULATOR_HOST` e gcloud configs)*
3. [**Módulo 1: Google Cloud Storage (GCS)**](01-storage.md) *(10 exercícios: Criação de Buckets, Upload/Download de Objetos, Versionamento, Signed URLs, ACLs e Metadados)*
4. [**Módulo 2: Google Cloud Pub/Sub**](02-pubsub.md) *(10 exercícios: Tópicos, Assinaturas Pull/Push, Dead Letter Topics, Filtros de Atributos, Fanout e Batching)*
5. [**Módulo 3: Google Cloud Firestore / Datastore**](03-firestore.md) *(10 exercícios: Documentos, Coleções, Subcoleções, Consultas Indexadas, Transações Atômicas e Batch Writes)*
6. [**Módulo 4: Google Cloud Functions (Serverless Compute)**](04-functions.md) *(10 exercícios: Deploy HTTP & Event-Driven, Invocação REST, Variáveis de Ambiente, Triggers do Pub/Sub e Storage)*
7. [**Módulo 5: Google BigQuery (Data Analytics & Warehousing)**](05-bigquery.md) *(10 exercícios: Datasets, Criação de Tabelas, Inserção de Linhas/Streaming, Consultas SQL e Exportação)*
8. [**Módulo 6: Google Secret Manager**](06-secretmanager.md) *(10 exercícios: Criação de Segredos, Versionamento, Recuperação de Payloads, IAM Policies e Rotação)*
9. [**Módulo 7: Google Vertex AI (Generative AI & Gemini)**](07-vertexai.md) *(10 exercícios: Modelos Gemini, Invocação REST, Text Embeddings, Chat Multi-turn, Function Calling e Pipeline RAG)*
10. [**Módulo 8: Google Document AI (Intelligent Document Processing & OCR)**](08-documentai.md) *(10 exercícios: Processadores OCR, Form Parsers, Invoice Parser, Processamento Batch GCS e Pipeline IDP)*
11. [**Módulo 9: Google Cloud Tasks & Cloud Scheduler (Task Queues & Cron)**](09-cloudtasks.md) *(10 exercícios: Criação de Filas, Agendamento Futuro, Rate Limiting, Retries, Cron Jobs e Purge)*
12. [**Módulo 10: Google Cloud Run (Serverless Containers)**](10-cloudrun.md) *(10 exercícios: Deploy de Containers Docker, Invocação HTTP, Variáveis & Segredos, Auto-scaling e Traffic Splitting)*

---

## 🛠️ Configuração de Ambiente para os Exercícios

Para executar os exercícios a partir de qualquer máquina da sua rede local (LAN), configure as variáveis de ambiente com o IP da máquina onde o Floci GCP está rodando:

### No Linux / macOS:
```bash
export GCP_ENDPOINT="http://192.168.1.50:4588"
export GCP_PROJECT_ID="projeto-floci-teste"
export STORAGE_EMULATOR_HOST="http://192.168.1.50:4588"
export PUBSUB_EMULATOR_HOST="192.168.1.50:4588"
export FIRESTORE_EMULATOR_HOST="192.168.1.50:4588"
```

### No Windows (PowerShell):
```powershell
$env:GCP_ENDPOINT="http://192.168.1.50:4588"
$env:GCP_PROJECT_ID="projeto-floci-teste"
$env:STORAGE_EMULATOR_HOST="http://192.168.1.50:4588"
$env:PUBSUB_EMULATOR_HOST="192.168.1.50:4588"
$env:FIRESTORE_EMULATOR_HOST="192.168.1.50:4588"
```

---

## 📌 Projetos e Referências

- **Projeto Floci (Repositório Original):** [https://github.com/floci-io/floci](https://github.com/floci-io/floci)
- **Documentação Principal:** Veja o [`README.md`](../README.md) na raiz deste repositório.
