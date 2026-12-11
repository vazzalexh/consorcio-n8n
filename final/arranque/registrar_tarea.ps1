# Preparado, no ejecutado. Ejecutar solo en el tramo D.
$ErrorActionPreference = 'Stop'
$supervisor = Join-Path $PSScriptRoot 'supervisar_consorcio.ps1'
$existente=Get-ScheduledTask -TaskName 'ConsorcioIA - Supervisor' -ErrorAction SilentlyContinue
if($existente -and (@($existente.Actions).Count -ne 1 -or @($existente.Actions)[0].Arguments -notlike '*supervisar_consorcio.ps1*')) {throw 'La tarea existente no coincide con la tarea propia; no se modifica.'}
$accion = New-ScheduledTaskAction -Execute "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$supervisor`" -UnaVez"
$disparador = New-ScheduledTaskTrigger -AtLogOn -User "$env:USERDOMAIN\$env:USERNAME"
$periodico = New-ScheduledTaskTrigger -Once -At ((Get-Date).AddMinutes(2)) -RepetitionInterval (New-TimeSpan -Minutes 1)
$ajustes = New-ScheduledTaskSettingsSet -MultipleInstances IgnoreNew -RestartCount 3 -RestartInterval (New-TimeSpan -Minutes 1) -ExecutionTimeLimit (New-TimeSpan -Seconds 0) -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
Register-ScheduledTask -TaskName 'ConsorcioIA - Supervisor' -Action $accion -Trigger @($disparador,$periodico) -Settings $ajustes -Description 'Controla filtro, ngrok y n8n al iniciar sesión y cada minuto.' -Force
