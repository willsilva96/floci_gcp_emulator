# Módulo 5: Google BigQuery (Data Analytics & Warehousing)

O **Google BigQuery** é um data warehouse sem servidor para análise em escala de petabytes. No Floci GCP, você pode criar Datasets, definir esquemas de tabelas, realizar streaming de dados e executar consultas SQL padrão.

---

## 🟢 Exercícios de Nível Básico

---

### 📝 Exercício 5.1: Criar um Dataset no BigQuery

**Objetivo:** Criar o dataset `vendas_analytics` no projeto.

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/bigquery/v2/projects/$GCP_PROJECT_ID/datasets" \
     -H "Content-Type: application/json" \
     -d '{
       "datasetReference": {
         "datasetId": "vendas_analytics",
         "projectId": "'"$GCP_PROJECT_ID"'"
       }
     }'
```

---

### 📝 Exercício 5.2: Criar uma Tabela com Esquema Definido

**Objetivo:** Criar a tabela `pedidos` com campos tipados (INTEGER, STRING, FLOAT, TIMESTAMP).

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/bigquery/v2/projects/$GCP_PROJECT_ID/datasets/vendas_analytics/tables" \
     -H "Content-Type: application/json" \
     -d '{
       "tableReference": {
         "datasetId": "vendas_analytics",
         "projectId": "'"$GCP_PROJECT_ID"'",
         "tableId": "pedidos"
       },
       "schema": {
         "fields": [
           {"name": "pedido_id", "type": "INTEGER", "mode": "REQUIRED"},
           {"name": "cliente", "type": "STRING", "mode": "NULLABLE"},
           {"name": "valor_total", "type": "FLOAT", "mode": "REQUIRED"},
           {"name": "data_pedido", "type": "TIMESTAMP", "mode": "REQUIRED"}
         ]
       }
     }'
```

---

### 📝 Exercício 5.3: Inserir Linhas via Streaming (`insertAll`)

**Objetivo:** Fazer ingestão de registros em tempo real diretamente na tabela do BigQuery.

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/bigquery/v2/projects/$GCP_PROJECT_ID/datasets/vendas_analytics/tables/pedidos/insertAll" \
     -H "Content-Type: application/json" \
     -d '{
       "rows": [
         {
           "json": {
             "pedido_id": 1,
             "cliente": "Lucas Pereira",
             "valor_total": 450.75,
             "data_pedido": "2026-08-27T12:00:00Z"
           }
         },
         {
           "json": {
             "pedido_id": 2,
             "cliente": "Mariana Ramos",
             "valor_total": 120.00,
             "data_pedido": "2026-08-27T12:05:00Z"
           }
         }
       ]
     }'
```

---

### 📝 Exercício 5.4: Executar Consultas SQL (Query Jobs)

**Objetivo:** Rodar uma consulta SQL analítica sobre a tabela de pedidos.

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/bigquery/v2/projects/$GCP_PROJECT_ID/queries" \
     -H "Content-Type: application/json" \
     -d '{
       "query": "SELECT cliente, SUM(valor_total) as total FROM `'"$GCP_PROJECT_ID"'.vendas_analytics.pedidos` GROUP BY cliente",
       "useLegacySql": false
     }'
```

---

### 📝 Exercício 5.5: Listar Tabelas e Deletar Dataset

**Objetivo:** Consultar o catálogo de tabelas e realizar limpeza.

**Passo a passo:**
```bash
curl -s "http://192.168.1.50:4588/bigquery/v2/projects/$GCP_PROJECT_ID/datasets/vendas_analytics/tables"
curl -X DELETE "http://192.168.1.50:4588/bigquery/v2/projects/$GCP_PROJECT_ID/datasets/vendas_analytics?deleteContents=true"
```

---

## 🚀 Exercícios de Nível Intermediário

---

### 📝 Exercício 5.6: Particionamento de Tabelas por Tempo (Time Partitioning)

**Objetivo:** Criar tabelas particionadas por dia ou hora para otimização de custo e performance de busca.

---

### 📝 Exercício 5.7: Tabelas Clusterizadas (Clustering Columns)

**Objetivo:** Clusterizar tabelas por campos de alta cardinalidade como `cliente` ou `categoria`.

---

### 📝 Exercício 5.8: Ingestão de Dados a partir do Cloud Storage (GCS Load Job)

**Objetivo:** Importar arquivos CSV/Parquet armazenados no GCS diretamente para o BigQuery.

---

### 📝 Exercício 5.9: Consultas via SDK Python (`google-cloud-bigquery`)

**Objetivo:** Integrar DataFrames Pandas e cliente Python ao emulador do BigQuery.

---

### 📝 Exercício 5.10: Exportação de Resultados para GCS (Extract Job)

**Objetivo:** Exportar os resultados de consultas para arquivos JSON/CSV em buckets de armazenamento.
