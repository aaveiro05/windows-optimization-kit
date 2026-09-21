<#
  limpieza-segura.ps1
  Libera espacio en C: SIN tocar tus archivos, tus juegos ni tus programas.

  Pasos:
    1. Punto de restauración (buen hábito antes de tocar el sistema)
    2. Archivos temporales con más de 1 día (tuyos y de Windows)
    3. Liberador de espacio de Windows, SOLO con categorías seguras
    4. Componentes viejos de Windows (DISM /StartComponentCleanup, sin /ResetBase)

  La papelera NO se vacía acá: son archivos tuyos y conviene revisarlos a mano.

  Parámetros opcionales:
    -Simular  : muestra qué haría, SIN cambiar nada (no pide administrador)
    -SinPausa : no espera Enter al final
#>
param([switch]$Simular, [switch]$SinPausa)

# ---------- Permisos ----------
$esAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $esAdmin -and -not $Simular) {
    try {
        $argumentos = "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
        if ($SinPausa) { $argumentos += ' -SinPausa' }
        Start-Process powershell.exe -Verb RunAs -ArgumentList $argumentos -ErrorAction Stop
    } catch {
        Write-Host 'Hace falta aceptar el permiso de administrador para limpiar. No se cambió nada.' -ForegroundColor Red
        Read-Host 'Enter para cerrar' | Out-Null
    }
    exit
}

$raiz    = Split-Path $PSScriptRoot -Parent
$carpeta = Join-Path $raiz 'informes'
New-Item -ItemType Directory -Path $carpeta -Force | Out-Null
$modo    = if ($Simular) { 'simulacion' } else { 'limpieza' }
Start-Transcript -Path (Join-Path $carpeta ('{0}_{1}_{2}.log' -f $modo, $env:COMPUTERNAME, (Get-Date -Format 'yyyy-MM-dd_HHmm'))) | Out-Null

# ---------- Utilidades ----------
function GB([double]$bytes) { '{0:N2} GB' -f ($bytes / 1GB) }
function Paso([string]$texto) { Write-Host ''; Write-Host "--- $texto" -ForegroundColor Cyan }
function Info([string]$texto) { Write-Host "    $texto" }
function Preguntar([string]$texto) { (Read-Host "    $texto (S/N)") -match '^\s*[sS]' }
function LibreC { [double](Get-Volume -DriveLetter C).SizeRemaining }
function Terminar {
    Stop-Transcript | Out-Null
    if (-not $SinPausa) { Read-Host 'Enter para cerrar' | Out-Null }
    exit
}

function Limpiar-Viejos([string]$ruta) {
    # Borra archivos con más de 1 día. Los que están en uso dan error y se saltean solos.
    if (-not (Test-Path -LiteralPath $ruta)) { return 0 }
    $limite = (Get-Date).AddDays(-1)
    $total = 0
    Get-ChildItem -LiteralPath $ruta -Recurse -Force -File -ErrorAction SilentlyContinue |
        Where-Object { $_.LastWriteTime -lt $limite } |
        ForEach-Object {
            if ($Simular) { $total += $_.Length }
            else {
                try { Remove-Item -LiteralPath $_.FullName -Force -ErrorAction Stop; $total += $_.Length } catch { }
            }
        }
    return $total
}

# ---------- Inicio ----------
Clear-Host
Write-Host "==== LIMPIEZA SEGURA $(if ($Simular) { '(SIMULACIÓN: no cambia nada)' }) ====" -ForegroundColor Green
$libreInicial = LibreC
Info "Espacio libre en C: ahora mismo: $(GB $libreInicial)"
if (-not $Simular) {
    Info 'No toca Documentos, Descargas, Escritorio, juegos, programas ni configuraciones.'
    Info 'Conviene cerrar juegos y navegadores antes (lo que esté en uso se saltea).'
    if (-not (Preguntar '¿Empezamos?')) { Info 'Cancelado. No se cambió nada.'; Terminar }
}

# ---------- 1. Punto de restauración ----------
Paso '1/4  Punto de restauración'
if ($Simular) {
    Info 'Crearía un punto de restauración antes de tocar nada.'
} else {
    try {
        Checkpoint-Computer -Description 'Antes de limpieza segura' -RestorePointType MODIFY_SETTINGS `
            -ErrorAction Stop -WarningAction SilentlyContinue -WarningVariable avisoPunto
        if ($avisoPunto) { Info 'Ya hay uno de las últimas 24 h (Windows no deja crear más de uno por día): queda ese.' }
        else { Info 'Punto de restauración creado.' }
    } catch {
        Info 'No se pudo crear: la Protección del sistema parece estar desactivada en C:.'
        if (Preguntar '¿Activarla en C: y reintentar?') {
            try {
                Enable-ComputerRestore -Drive 'C:\' -ErrorAction Stop
                Checkpoint-Computer -Description 'Antes de limpieza segura' -RestorePointType MODIFY_SETTINGS -ErrorAction Stop
                Info 'Protección activada y punto creado.'
            } catch {
                Info "Tampoco se pudo ($($_.Exception.Message)). Sigo: los pasos que vienen no lo necesitan."
            }
        }
    }
}

# ---------- 2. Temporales ----------
Paso '2/4  Archivos temporales con más de 1 día'
$tempUsuario = Limpiar-Viejos $env:TEMP
$tempWindows = Limpiar-Viejos (Join-Path $env:windir 'Temp')
$verbo = if ($Simular) { 'Se borrarían' } else { 'Borrado' }
Info "$verbo de tus temporales: $(GB $tempUsuario)"
Info "$verbo de los temporales de Windows: $(GB $tempWindows)$(if ($Simular -and -not $esAdmin) { ' (sin admin no se ven todos)' })"

# ---------- 3. Liberador de espacio ----------
Paso '3/4  Liberador de espacio de Windows (solo categorías seguras)'
$seguras = @(
    'Active Setup Temp Folders', 'Delivery Optimization Files', 'Diagnostic Data Viewer database files',
    'Downloaded Program Files', 'Internet Cache Files', 'Old ChkDsk Files', 'Setup Log Files',
    'System error memory dump files', 'System error minidump files', 'Temporary Files',
    'Temporary Setup Files', 'Thumbnail Cache', 'Update Cleanup', 'Upgrade Discarded Files',
    'Windows Error Reporting Files', 'Windows Reset Log Files', 'Windows Upgrade Log Files'
)
# Quedan AFUERA a propósito:
#   Recycle Bin, DownloadsFolder ....... son archivos tuyos
#   Previous Installations ............. Windows.old: permite volver a la versión anterior
#   Windows ESD installation files ..... los usa "Restablecer este PC"
#   Device Driver Packages ............. drivers viejos, sirven para volver atrás un driver
#   D3D Shader Cache ................... se regenera, pero los juegos dan tirones la primera vez
#   User file versions, Language Pack .. historial de archivos e idiomas instalados
$base = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches'
$presentes = @($seguras | Where-Object { Test-Path (Join-Path $base $_) })
if ($Simular) {
    Info "Correría el Liberador de espacio con estas $($presentes.Count) categorías:"
    Info ($presentes -join ', ')
} else {
    foreach ($c in $presentes) { Set-ItemProperty -Path (Join-Path $base $c) -Name 'StateFlags0077' -Value 2 -Type DWord }
    Info 'Corriendo... aparece una ventanita. "Limpieza de actualizaciones de Windows" puede tardar varios minutos.'
    $antes = LibreC
    Start-Process cleanmgr.exe -ArgumentList '/sagerun:77' -Wait
    while (Get-Process cleanmgr -ErrorAction SilentlyContinue) { Start-Sleep -Seconds 2 }
    # Deja el registro como estaba
    foreach ($c in $presentes) { Remove-ItemProperty -Path (Join-Path $base $c) -Name 'StateFlags0077' -ErrorAction SilentlyContinue }
    Info "Liberado: $(GB ((LibreC) - $antes))"
}

# ---------- 4. DISM ----------
Paso '4/4  Componentes viejos de Windows (DISM)'
if ($Simular) {
    Info 'Analizaría el almacén de componentes y borraría versiones reemplazadas por actualizaciones.'
    Info 'Es lo mismo que Windows hace solo cada tanto. NO usa /ResetBase (ese no tiene vuelta atrás).'
} else {
    Info 'Analizando (1 a 3 minutos)...'
    Dism.exe /Online /Cleanup-Image /AnalyzeComponentStore
    Info 'Limpiando (puede tardar de 5 a 15 minutos; no cierres la ventana aunque parezca trabada)...'
    $antes = LibreC
    Dism.exe /Online /Cleanup-Image /StartComponentCleanup
    Info "Liberado: $(GB ((LibreC) - $antes))"
}

# ---------- Resultado ----------
Write-Host ''
Write-Host '==== RESULTADO ====' -ForegroundColor Green
if ($Simular) {
    Info "Solo en temporales se liberarían: $(GB ($tempUsuario + $tempWindows))"
    Info 'A eso se suma lo del Liberador y DISM (se ve recién en la limpieza real).'
} else {
    $libreFinal = LibreC
    Info "Libre antes:  $(GB $libreInicial)"
    Info "Libre ahora:  $(GB $libreFinal)"
    Info "Ganaste:      $(GB ($libreFinal - $libreInicial))"
}
Terminar
