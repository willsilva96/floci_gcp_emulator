#!/usr/bin/env bash

HOST_IP="${1:-localhost}"
PORT="${2:-4588}"

echo -e "\033[0;36m==========================================\033[0m"
echo -e "\033[0;36m Testando Conectividade Floci GCP Emulador\033[0m"
echo -e "\033[0;36m Target: http://${HOST_IP}:${PORT}\033[0m"
echo -e "\033[0;36m==========================================\033[0m"

RESPONSE=$(curl -s --max-time 5 "http://${HOST_IP}:${PORT}/_floci/health")

if [ $? -eq 0 ]; then
    echo -e "\033[0;32m[SUCCESS] Conexão bem sucedida com Floci GCP em ${HOST_IP}:${PORT}!\033[0m"
    echo -e "\033[0;33mResposta:\033[0m"
    echo "$RESPONSE"
else
    echo -e "\033[0;31m[ERROR] Não foi possível conectar a http://${HOST_IP}:${PORT}\033[0m"
    echo -e "\033[0;33mDica: Verifique se o container está rodando (docker compose ps) e se o firewall permite tráfego na porta ${PORT}.\033[0m"
fi
