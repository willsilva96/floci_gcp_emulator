# Floci GCP - Docker Setup for Local Network Access

Este projeto fornece uma configuração pronta do **Docker** e **Docker Compose** para rodar o emulador **Floci GCP** (emulador de serviços do Google Cloud Platform de alta performance) com acesso liberado para a rede local (LAN).

---

## 📌 Referência do Projeto Original

Este repositório é baseado no projeto oficial **Floci**:
- 🌐 **Repositório GitHub:** [https://github.com/floci-io/floci](https://github.com/floci-io/floci)
- 📦 **Docker Hub:** `floci/floci-gcp:latest`

---

## 📚 Wiki de Aprendizado Prático

Este repositório possui uma **Wiki completa com exercícios práticos hands-on** focados no aprendizado e testes na rede local. Cada módulo contém 10 exercícios guiados com passo a passo executável:

- 📖 **Índice da Wiki:** [`wiki/README.md`](wiki/README.md)
- 🐳 **Módulo 0 - Infraestrutura:** [`wiki/00-infraestrutura.md`](wiki/00-infraestrutura.md)
- 🔑 **Módulo 0.5 - Autenticação & Configuração GCP:** [`wiki/00-autenticacao.md`](wiki/00-autenticacao.md)
- 🪣 **Módulo 1 - Cloud Storage (GCS):** [`wiki/01-storage.md`](wiki/01-storage.md)
- 📬 **Módulo 2 - Cloud Pub/Sub:** [`wiki/02-pubsub.md`](wiki/02-pubsub.md)
- 🗄️ **Módulo 3 - Cloud Firestore / Datastore:** [`wiki/03-firestore.md`](wiki/03-firestore.md)
- ⚡ **Módulo 4 - Cloud Functions:** [`wiki/04-functions.md`](wiki/04-functions.md)
- 📊 **Módulo 5 - BigQuery:** [`wiki/05-bigquery.md`](wiki/05-bigquery.md)
- 🔐 **Módulo 6 - Secret Manager:** [`wiki/06-secretmanager.md`](wiki/06-secretmanager.md)
- 🤖 **Módulo 7 - Vertex AI & Gemini:** [`wiki/07-vertexai.md`](wiki/07-vertexai.md)
- 📄 **Módulo 8 - Document AI (OCR & IDP):** [`wiki/08-documentai.md`](wiki/08-documentai.md)
- ⏱️ **Módulo 9 - Cloud Tasks & Cloud Scheduler:** [`wiki/09-cloudtasks.md`](wiki/09-cloudtasks.md)
- 🚀 **Módulo 10 - Cloud Run (Containers Serverless):** [`wiki/10-cloudrun.md`](wiki/10-cloudrun.md)

---

## 🚀 Funcionalidades da Configuração

- Exposição das portas padrão na interface `0.0.0.0` para permitir acesso de qualquer dispositivo na sua rede local.
- Mapeamento do socket do Docker (`/var/run/docker.sock`) para permitir que o Floci suba containers *sidecar* como o **Floci UI** (`floci/floci-ui`), execução de Cloud Functions isoladas e containers Cloud Run.
- Suporte a variáveis de ambiente via arquivo `.env`.
- Script de teste para validação de conectividade via rede local.
- Configuração simplificada com Docker Compose.

---

## 🛠️ Portas Padrão do Floci

| Emulador | Provedor | Porta Container | Porta Host |
| :--- | :--- | :--- | :--- |
| `floci/floci:latest` | AWS | `4566` | `4566` |
| `floci/floci-az:latest` | Azure | `4577` | `4577` |
| `floci/floci-gcp:latest` | GCP | `4588` | `4588` |
| `floci/floci-oci:latest` | OCI | `4599` | `4599` |

---

## 📋 Pré-requisitos

- **Docker** instalado ([Instalar Docker](https://docs.docker.com/get-docker/))
- **Docker Compose** (incluso nas versões recentes do Docker Desktop)
- Permissão de Firewall no Host para aceitar conexões nas portas desejadas da sua rede local (ex: porta `4588`).

---

## 🚦 Como Usar

### 1. Clonar ou baixar este projeto
Abra o terminal na pasta do projeto.

### 2. Configurar o arquivo `.env` (Opcional)
Se desejar alterar a porta exposta ou definir o IP/bind, ajuste o arquivo `.env`:

```env
FLOCI_BIND_IP=0.0.0.0
GCP_PORT=4588
```

### 3. Iniciar o Floci GCP via Docker Compose

```bash
docker compose up -d
```

Para verificar se o container está rodando:
```bash
docker compose ps
```

#### ⚠️ Erro `CPU ISA level is lower than required` (Servidores/CPUs antigos ou VMs restritas)
A imagem oficial (`floci/floci-gcp:latest`) usa um binário nativo compilado para níveis mais recentes de microarquitetura x86-64. Caso seu servidor apresente o erro `/app/application: CPU ISA level is lower than required`, utilize o modo **JVM** incluído neste repositório (`Dockerfile.jvm` + `docker-compose.jvm.yml`), que compila o projeto oficial em Java 25 e roda na JVM padrão compatível com qualquer CPU x86-64:

```bash
docker compose -f docker-compose.yml -f docker-compose.jvm.yml up -d --build
```

### 4. Acessando via Rede Local

Para acessar o emulador a partir de outra máquina ou dispositivo conectado na mesma rede Wi-Fi/LAN:

1. **Descubra o IP local da máquina host onde o Docker está rodando:**
   - **Windows:** `ipconfig` (procure por Endereço IPv4, ex: `192.168.1.50`)
   - **Linux/macOS:** `hostname -I` ou `ifconfig`

2. **Configure suas ferramentas ou SDKs para apontar para o IP local:**
   - **GCP Storage / Cloud SDK / cURL:**
     ```bash
     curl http://192.168.1.50:4588/storage/v1/b
     ```
   - **Verificação de integridade:**
     ```bash
     curl http://192.168.1.50:4588/_floci/health
     ```

---

## 🧪 Testando a Conexão Local

Execute o script de teste incluído no repositório (disponível para PowerShell e Bash):

- **PowerShell (Windows):**
  ```powershell
  .\test-connection.ps1 -HostIP "192.168.1.50"
  ```
- **Bash (Linux/macOS):**
  ```bash
  chmod +x test-connection.sh
  ./test-connection.sh 192.168.1.50
  ```

---

## 🛑 Como Parar o Container

Para encerrar a execução do serviço:
```bash
docker compose down
```
