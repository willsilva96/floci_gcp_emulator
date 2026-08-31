# Módulo 6: Google Secret Manager

O **Google Secret Manager** é um sistema de armazenamento seguro e centralizado para chaves de API, senhas de banco de dados, certificados e outros dados confidenciais na nuvem GCP.

---

## 🟢 Exercícios de Nível Básico

---

### 📝 Exercício 6.1: Criar um Segredo (CreateSecret)

**Objetivo:** Registrar a chave de identificação `db_password` no projeto.

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/secrets?secretId=db_password" \
     -H "Content-Type: application/json" \
     -d '{
       "replication": {
         "automatic": {}
       }
     }'
```

---

### 📝 Exercício 6.2: Adicionar uma Versão ao Segredo (AddSecretVersion)

**Objetivo:** Gravar o valor real da senha criptografada em Base64 como versão 1.

**Passo a passo:**
1. Codifique o segredo:
   - Linux/Mac: `SEC_B64=$(echo -n "SuperSenhaSegura2026!" | base64)`
   - Windows PowerShell: `$SEC_B64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes("SuperSenhaSegura2026!"))`
2. Envie para a API:
   ```bash
   curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/secrets/db_password:addVersion" \
        -H "Content-Type: application/json" \
        -d "{\"payload\": {\"data\": \"$SEC_B64\"}}"
   ```

---

### 📝 Exercício 6.3: Acessar o Valor do Segredo (AccessSecretVersion)

**Objetivo:** Recuperar o payload da versão mais recente (`latest`).

**Passo a passo:**
```bash
curl -s "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/secrets/db_password/versions/latest:access"
```
*(Decodifique o campo `payload.data` em base64 para visualizar o valor em texto plano).*

---

### 📝 Exercício 6.4: Listar Versões de um Segredo

**Objetivo:** Consultar o histórico de versões ativas e destruídas.

**Passo a passo:**
```bash
curl -s "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/secrets/db_password/versions"
```

---

### 📝 Exercício 6.5: Destruir uma Versão e Deletar o Segredo

**Objetivo:** Invalidar uma versão específica ou remover o segredo por completo.

**Passo a passo:**
```bash
curl -X POST "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/secrets/db_password/versions/1:destroy"
curl -X DELETE "http://192.168.1.50:4588/v1/projects/$GCP_PROJECT_ID/secrets/db_password"
```

---

## 🚀 Exercícios de Nível Intermediário

---

### 📝 Exercício 6.6: Rotação Automática de Chaves e Metadados de Expiração

**Objetivo:** Configurar períodos de rotação (`rotationPeriod`) e datas de expiração (`expireTime`) para conformidade de segurança.

---

### 📝 Exercício 6.7: Controle de Acesso IAM por Segredo (SetIamPolicy)

**Objetivo:** Definir permissões granulares (`roles/secretmanager.secretAccessor`) para contas de serviço específicas.

---

### 📝 Exercício 6.8: Consumo de Segredos em Cloud Functions via SDK

**Objetivo:** Injetar segredos dinamicamente no início da execução de microsserviços sem expor em variáveis de ambiente planas.

---

### 📝 Exercício 6.9: Integração com Python SDK (`google-cloud-secret-manager`)

**Objetivo:** Utilizar a biblioteca oficial para ler segredos com fallback automático.

---

### 📝 Exercício 6.10: Auditoria e Desativação Temporária de Versões

**Objetivo:** Desativar (`disable`) uma versão comprometida sem excluí-la definitivamente do histórico.
