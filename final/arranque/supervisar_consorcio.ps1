# Preparado para PowerShell 5.1. No registrar ni ejecutar hasta el tramo D.
param([switch]$UnaVez)
$ErrorActionPreference = 'Stop'
$proyecto = Join-Path $env:USERPROFILE 'ConsorcioIA'
$node = Join-Path $env:ProgramFiles 'nodejs\node.exe'
$n8n = Join-Path $env:APPDATA 'npm\node_modules\n8n\bin\n8n'
$filtro = Join-Path $PSScriptRoot 'n8n_webhook_proxy.cjs'
$logs = Join-Path $proyecto 'arranque_logs'
$dominio = 'https://TU-DOMINIO/'
$env:WEBHOOK_URL = $dominio
$env:N8N_EDITOR_BASE_URL = 'http://localhost:5678/'
$env:N8N_PROXY_HOPS = '1'
$env:N8N_DEFAULT_BINARY_DATA_MODE = 'default'
$env:CREDENTIALS_OVERWRITE_DATA = '{"gmailOAuth2":{"scope":"https://www.googleapis.com/auth/gmail.readonly https://www.googleapis.com/auth/gmail.compose"}}'
New-Item -ItemType Directory -Force -Path $logs | Out-Null
function Escucha([int]$puerto) { [bool](Get-NetTCPConnection -State Listen -LocalPort $puerto -ErrorAction SilentlyContinue) }
function Anotar([string]$mensaje) { Add-Content -LiteralPath (Join-Path $logs 'supervisor.log') -Value ((Get-Date -Format s) + ' ' + $mensaje) }
trap { try { Anotar ('Supervisor detenido por error: ' + $_.Exception.Message) } catch {}; exit 1 }
function Iniciar([string]$nombre, [string]$exe, [string[]]$argumentos) {
  Anotar "Iniciando $nombre"
  Start-Process -FilePath $exe -ArgumentList $argumentos -WindowStyle Hidden -PassThru `
    -RedirectStandardOutput (Join-Path $logs ($nombre + '.log')) `
    -RedirectStandardError (Join-Path $logs ($nombre + '_err.log'))
}
function EsperarPuerto([int]$puerto, [int]$segundos) {
  for ($i=0; $i -lt $segundos; $i++) { if (Escucha $puerto) { return $true }; Start-Sleep -Seconds 1 }
  return $false
}
function ExisteServicio([string]$servicio) {
  $lista=Get-CimInstance Win32_Process -ErrorAction Stop
  if ($servicio -eq 'filtro') { return [bool]($lista | Where-Object { $_.Name -ieq 'node.exe' -and $_.CommandLine -like ('*'+$filtro+'*') }) }
  if ($servicio -eq 'n8n') { return [bool]($lista | Where-Object { $_.Name -ieq 'node.exe' -and $_.CommandLine -like ('*'+$n8n+'*') -and $_.CommandLine -match '\bstart\b' }) }
  return [bool]($lista | Where-Object { $_.Name -ieq 'ngrok.exe' })
}
$ngrok = (Get-Command ngrok.exe -ErrorAction Stop).Source
$procesos = @{}
Anotar 'Supervisor iniciado; vigilancia activa.'
while ($true) {
  foreach ($servicio in @('filtro','ngrok','n8n')) {
    $puerto = @{filtro=18765; ngrok=4040; n8n=5678}[$servicio]
    if (Escucha $puerto) { continue }
    try {
      # No duplicar un proceso vivo que todavía no escucha o está trabado.
      if (ExisteServicio $servicio) { Anotar "$servicio sigue vivo sin escuchar en $puerto; no se inicia otra copia"; continue }
      if ($servicio -eq 'filtro') { $procesos[$servicio] = Iniciar 'filtro' $node @('"' + $filtro + '"') }
      elseif ($servicio -eq 'ngrok') {
        if (-not (Escucha 18765)) { continue }
        $procesos[$servicio] = Iniciar 'ngrok' $ngrok @('http','18765','--url',$dominio.TrimEnd('/'))
      } else {
        if (-not (Escucha 18765) -or -not (Escucha 4040)) { continue }
        $procesos[$servicio] = Iniciar 'n8n' $node @(('"' + $n8n + '"'),'start')
      }
      $espera = if ($servicio -eq 'n8n') { 90 } else { 20 }
      if (-not (EsperarPuerto $puerto $espera)) { Anotar "$servicio no escuchó en $puerto; se volverá a controlar" }
    } catch { Anotar ("Fallo iniciando $servicio : " + $_.Exception.Message) }
  }
  if ($UnaVez) { Anotar 'Control periódico completado.'; break }
  Start-Sleep -Seconds 15
}
