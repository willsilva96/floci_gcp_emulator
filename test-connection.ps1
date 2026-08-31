param (
    [string]$HostIP = "localhost",
    [int]$Port = 4588
)

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host " Testando Conectividade Floci GCP Emulador" -ForegroundColor Cyan
Write-Host " Target: http://${HostIP}:${Port}" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

try {
    $url = "http://${HostIP}:${Port}/_floci/health"
    $response = Invoke-RestMethod -Uri $url -Method Get -TimeoutSec 5 -ErrorAction Stop
    Write-Host "[SUCCESS] Conexão bem sucedida com Floci GCP em ${HostIP}:${Port}!" -ForegroundColor Green
    Write-Host "Resposta:" -ForegroundColor Yellow
    $response | ConvertTo-Json -Depth 3
} catch {
    Write-Host "[ERROR] Não foi possível conectar a http://${HostIP}:${Port}" -ForegroundColor Red
    Write-Host "Detalhes do erro: $_" -ForegroundColor Red
    Write-Host "Dica: Verifique se o container está rodando (docker compose ps) e se o firewall permite tráfego na porta ${Port}." -ForegroundColor Yellow
}
