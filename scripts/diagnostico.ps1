<#
  diagnostico.ps1
  Foto del estado de la PC. SOLO LEE: no cambia, no borra y no instala nada.
  El informe queda guardado en la carpeta "informes" para comparar antes/después.

  Parámetros opcionales:
    -SinElevar : no pide permiso de administrador (el informe sale con menos datos)
    -SinPausa  : no espera Enter al final
#>
param([switch]$SinElevar, [switch]$SinPausa)

# ---------- Permisos ----------
$esAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $esAdmin -and -not $SinElevar) {
    try {
        $argumentos = "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
        if ($SinPausa) { $argumentos += ' -SinPausa' }
        Start-Process powershell.exe -Verb RunAs -ArgumentList $argumentos -ErrorAction Stop
        exit
    } catch {
        Write-Host 'No se dio permiso de administrador: sigo igual, con menos datos.' -ForegroundColor Yellow
    }
}

$ErrorActionPreference = 'SilentlyContinue'
$raiz    = Split-Path $PSScriptRoot -Parent
$carpeta = Join-Path $raiz 'informes'
New-Item -ItemType Directory -Path $carpeta -Force | Out-Null
# El nombre del equipo va en el archivo para no mezclar informes al usar el kit desde un pendrive
$archivo = Join-Path $carpeta ('diagnostico_{0}_{1}.txt' -f $env:COMPUTERNAME, (Get-Date -Format 'yyyy-MM-dd_HHmm'))
$informe = New-Object System.Collections.Generic.List[string]
$avisos  = New-Object System.Collections.Generic.List[string]

# ---------- Utilidades ----------
function Linea([string]$texto = '', [string]$color = 'Gray') { $informe.Add($texto); Write-Host $texto -ForegroundColor $color }
function Titulo([string]$texto) { Linea ''; Linea ("== $texto " + ('=' * [Math]::Max(0, 60 - $texto.Length))) 'Cyan' }
function Aviso([string]$texto) { $avisos.Add($texto); Linea "  ! $texto" 'Yellow' }
function GB([double]$bytes) { '{0:N1} GB' -f ($bytes / 1GB) }

function Medir([string]$ruta) {
    Write-Progress -Activity 'Midiendo carpetas' -Status $ruta
    $suma = (Get-ChildItem -LiteralPath $ruta -Recurse -Force -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum
    if ($suma) { [double]$suma } else { 0 }
}

function TopCarpetas([string]$ruta, [int]$cuantas, [double]$minimoGB) {
    # Ignora accesos directos de sistema (junctions) para no medir dos veces lo mismo
    Get-ChildItem -LiteralPath $ruta -Directory -Force -ErrorAction SilentlyContinue |
        Where-Object { -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) } |
        ForEach-Object { [pscustomobject]@{ Bytes = (Medir $_.FullName); Nombre = $_.Name } } |
        Where-Object { $_.Bytes -ge $minimoGB * 1GB } |
        Sort-Object Bytes -Descending | Select-Object -First $cuantas |
        ForEach-Object { Linea ('  {0,9}  {1}' -f (GB $_.Bytes), $_.Nombre) }
}

# ---------- 1. Equipo ----------
$os  = Get-CimInstance Win32_OperatingSystem
$cs  = Get-CimInstance Win32_ComputerSystem
$ver = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
$encendida = (Get-Date) - $os.LastBootUpTime

Linea "DIAGNÓSTICO DE PC - $(Get-Date -Format 'dd/MM/yyyy HH:mm')" 'Green'
Linea "Equipo: $env:COMPUTERNAME  |  Usuario: $env:USERNAME  |  Administrador: $(if ($esAdmin) { 'sí' } else { 'no' })"
Linea "Windows: $($os.Caption) $($ver.DisplayVersion) (compilación $($ver.CurrentBuild).$($ver.UBR))"
Linea ('Encendida desde hace: {0:N1} días' -f $encendida.TotalDays)
if ($encendida.TotalDays -gt 7) { Aviso 'Hace más de 7 días que no se reinicia.' }

# ---------- 2. Hardware ----------
Titulo 'HARDWARE'
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
Linea "Procesador: $($cpu.Name.Trim())  ($($cpu.NumberOfCores) núcleos / $($cpu.NumberOfLogicalProcessors) hilos)"

$modulos = @(Get-CimInstance Win32_PhysicalMemory)
Linea ('Memoria RAM: {0} en {1} módulo(s)' -f (GB $cs.TotalPhysicalMemory), $modulos.Count)
foreach ($m in $modulos) { Linea ('  {0} a {1} MHz  ({2})' -f (GB $m.Capacity), $m.ConfiguredClockSpeed, $m.DeviceLocator) }
if ($modulos.Count -eq 1) { Aviso 'Un solo módulo de RAM (single channel): con gráficos integrados se pierde bastante rendimiento.' }
if ($cs.TotalPhysicalMemory -lt 7.5GB) { Aviso 'Menos de 8 GB de RAM: Windows 11 queda muy justo.' }

foreach ($g in Get-CimInstance Win32_VideoController) {
    $fechaDriver = if ($g.DriverDate) { $g.DriverDate.ToString('dd/MM/yyyy') } else { '?' }
    Linea "Video: $($g.Name)  (driver $($g.DriverVersion), del $fechaDriver)"
}

# ---------- 3. Discos ----------
Titulo 'DISCOS'
$discoDeC = (Get-Partition -DriveLetter C | Get-Disk).Number
foreach ($d in Get-PhysicalDisk) {
    $tipo = switch ($d.MediaType) { 'SSD' { 'SSD' } 'HDD' { 'disco rígido (HDD)' } default { "tipo no informado" } }
    $marca = if ([string]$d.DeviceId -eq [string]$discoDeC) { '  <- acá está Windows' } else { '' }
    Linea ('{0}  |  {1}  |  {2}  |  salud: {3}{4}' -f $d.FriendlyName, $tipo, (GB $d.Size), $d.HealthStatus, $marca)
    if ($d.HealthStatus -ne 'Healthy') { Aviso "El disco $($d.FriendlyName) no reporta buena salud: hacé una copia de seguridad YA." }
    if ($marca -and $d.MediaType -eq 'HDD') { Aviso 'Windows está en un disco rígido: pasar a SSD es la mejora más grande posible.' }
}
foreach ($v in Get-Volume | Where-Object { $_.DriveLetter -and $_.DriveType -eq 'Fixed' -and $_.Size -gt 0 } | Sort-Object DriveLetter) {
    $uso = 1 - ($v.SizeRemaining / $v.Size)
    Linea ('Unidad {0}: {1,-10} libre {2} de {3}  ({4:P0} usado)' -f $v.DriveLetter, $v.FileSystemLabel, (GB $v.SizeRemaining), (GB $v.Size), $uso)
    if ($v.DriveLetter -eq 'C' -and $uso -gt 0.85) {
        Aviso ('C: está al {0:P0}. Un SSD arriba de ~85-90 % se pone más lento y Windows puede fallar al actualizarse.' -f $uso)
    }
}

# ---------- 4. Carga actual ----------
Titulo 'CARGA EN ESTE MOMENTO'
Linea '(depende de lo que esté abierto: para comparar, medí siempre en condiciones parecidas)' 'DarkGray'
$ramUsada = 1 - ($os.FreePhysicalMemory * 1KB / $cs.TotalPhysicalMemory)
Linea ('RAM en uso: {0:P0}   |   Procesos: {1}   |   Servicios corriendo: {2}' -f $ramUsada, @(Get-Process).Count, @(Get-Service | Where-Object Status -eq 'Running').Count)
Linea 'Programas que más RAM usan (sumando todos sus procesos):'
Get-Process | Group-Object ProcessName | ForEach-Object {
    [pscustomobject]@{ Nombre = $_.Name; Cantidad = $_.Count; Bytes = ($_.Group | Measure-Object WorkingSet64 -Sum).Sum }
} | Sort-Object Bytes -Descending | Select-Object -First 10 | ForEach-Object {
    Linea ('  {0,8:N0} MB  {1} ({2} proc.)' -f ($_.Bytes / 1MB), $_.Nombre, $_.Cantidad)
}

# ---------- 5. Inicio ----------
Titulo 'PROGRAMAS QUE ARRANCAN CON WINDOWS'
# Windows guarda si cada entrada está activa en "StartupApproved": primer byte par = activa, impar = desactivada
$aprobados = @{}
foreach ($k in 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run',
               'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run32',
               'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\StartupFolder',
               'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run',
               'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run32',
               'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\StartupFolder') {
    $clave = Get-Item $k
    if ($clave) {
        foreach ($n in $clave.Property) {
            $valor = $clave.GetValue($n)
            if ($valor -is [byte[]]) { $aprobados[$n] = ($valor[0] % 2 -eq 0) }
        }
    }
}
$sid = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
$entradas = Get-CimInstance Win32_StartupCommand |
    Where-Object { $_.Location -notmatch '^HKU\\' -or $_.Location -like "HKU\$sid\*" } |
    Sort-Object Name -Unique
$activos = 0
foreach ($e in $entradas) {
    $estado = 'activo'
    foreach ($c in @($e.Name, "$($e.Name).lnk")) {
        if ($aprobados.ContainsKey($c)) { if (-not $aprobados[$c]) { $estado = 'desactivado' }; break }
    }
    if ($estado -eq 'activo') { $activos++ }
    Linea ('  [{0,-11}] {1}' -f $estado, $e.Name) $(if ($estado -eq 'activo') { 'White' } else { 'DarkGray' })
}
Linea "Activos: $activos  (se cambian en Configuración > Aplicaciones > Inicio)"

# ---------- 6. Espacio en C: ----------
Titulo 'QUÉ OCUPA LA UNIDAD C:'
Linea '(midiendo carpetas: puede tardar unos minutos)' 'DarkGray'
Linea 'Carpetas de C:\ de 1 GB o más (Windows aparece algo inflado: cuenta archivos compartidos):'
TopCarpetas 'C:\' 12 1
Linea 'Tu usuario - AppData\Local:'
TopCarpetas $env:LOCALAPPDATA 8 0.5
Linea 'Tu usuario - AppData\Roaming:'
TopCarpetas $env:APPDATA 5 0.5
Linea 'Datos de apps de la Tienda (AppData\Local\Packages):'
TopCarpetas (Join-Path $env:LOCALAPPDATA 'Packages') 5 0.5

Linea 'Archivos de sistema en la raíz:'
foreach ($f in 'pagefile.sys', 'hiberfil.sys', 'swapfile.sys') {
    $salida = cmd /c "dir /a /-c C:\$f 2>nul" | Out-String
    $m = [regex]::Match($salida, '(\d+)\s+' + [regex]::Escape($f))
    if ($m.Success) { Linea ('  {0,9}  {1}' -f (GB ([double]$m.Groups[1].Value)), $f) }
}

Linea 'Lo que se puede limpiar sin perder nada tuyo:'
Linea ('  {0,9}  Temporales de tu usuario' -f (GB (Medir $env:TEMP)))
Linea ('  {0,9}  Temporales de Windows' -f (GB (Medir (Join-Path $env:windir 'Temp'))))
Linea ('  {0,9}  Descargas de Windows Update' -f (GB (Medir (Join-Path $env:windir 'SoftwareDistribution\Download'))))
$papelera = (New-Object -ComObject Shell.Application).NameSpace(10)
$bytesPapelera = 0
foreach ($i in $papelera.Items()) { $bytesPapelera += [double]$i.ExtendedProperty('Size') }
Linea ('  {0,9}  Papelera ({1} elementos: revisala antes de vaciarla)' -f (GB $bytesPapelera), $papelera.Items().Count)

# ---------- 7. Juegos ----------
Titulo 'JUEGOS'
$juegos = @()
$steam = (Get-ItemProperty 'HKCU:\Software\Valve\Steam').SteamPath
if ($steam) {
    $steam = $steam -replace '/', '\'
    $bibliotecas = @($steam)
    $vdf = Join-Path $steam 'steamapps\libraryfolders.vdf'
    if (Test-Path -LiteralPath $vdf) {
        $bibliotecas += Select-String -LiteralPath $vdf -Pattern '"path"\s+"([^"]+)"' |
            ForEach-Object { $_.Matches[0].Groups[1].Value -replace '\\\\', '\' }
    }
    foreach ($b in ($bibliotecas | ForEach-Object { $_.TrimEnd('\') } | Sort-Object -Unique)) {
        foreach ($acf in Get-ChildItem (Join-Path $b 'steamapps\appmanifest_*.acf')) {
            $t = Get-Content -LiteralPath $acf.FullName -Raw
            $nombre = [regex]::Match($t, '"name"\s+"([^"]+)"').Groups[1].Value
            if ($nombre -match 'Redistributables') { continue }
            $segundos = [long][regex]::Match($t, '"LastPlayed"\s+"(\d+)"').Groups[1].Value
            $jugado = $null
            if ($segundos -gt 0) { $jugado = [DateTimeOffset]::FromUnixTimeSeconds($segundos).LocalDateTime }
            $juegos += [pscustomobject]@{
                Nombre = "$nombre (Steam)"
                Bytes  = [double][regex]::Match($t, '"SizeOnDisk"\s+"(\d+)"').Groups[1].Value
                Unidad = $b.Substring(0, 1).ToUpper()
                Jugado = $jugado
            }
        }
    }
}
Get-ChildItem -LiteralPath (Join-Path $env:ProgramData 'Riot Games\Metadata') -Recurse -Filter '*.product_settings.yaml' | ForEach-Object {
    $m = Select-String -LiteralPath $_.FullName -Pattern 'product_install_full_path:\s*"([^"]+)"'
    if ($m) {
        $ruta = $m.Matches[0].Groups[1].Value -replace '/', '\'
        if (Test-Path -LiteralPath $ruta) {
            $hoja = Split-Path $ruta -Leaf
            if ($hoja -in 'live', 'pbe') { $hoja = Split-Path (Split-Path $ruta -Parent) -Leaf }
            $juegos += [pscustomobject]@{ Nombre = "$hoja (Riot)"; Bytes = (Medir $ruta); Unidad = $ruta.Substring(0, 1).ToUpper(); Jugado = $null }
        }
    }
}
if ($juegos.Count -eq 0) { Linea '(no se encontraron juegos de Steam ni de Riot)' }
foreach ($j in $juegos | Sort-Object Bytes -Descending) {
    $cuando = if ($j.Jugado) { 'jugado hace {0} días' -f [int]((Get-Date) - $j.Jugado).TotalDays } else { 'sin dato de uso' }
    Linea ('  {0,9}  {1}:  {2,-38} {3}' -f (GB $j.Bytes), $j.Unidad, $j.Nombre, $cuando)
    if ($j.Unidad -eq 'C' -and $j.Jugado -and ((Get-Date) - $j.Jugado).TotalDays -gt 60 -and $j.Bytes -gt 5GB) {
        Aviso "$($j.Nombre) ocupa $(GB $j.Bytes) en C: y no se juega hace más de 60 días."
    }
}

# ---------- 8. Configuración ----------
Titulo 'CONFIGURACIÓN QUE AFECTA EL RENDIMIENTO'
$plan = (powercfg /getactivescheme | Out-String) -replace '(?s).*\((.+)\).*', '$1'
Linea "Plan de energía: $($plan.Trim())"
$dg = Get-CimInstance -Namespace root\Microsoft\Windows\DeviceGuard -ClassName Win32_DeviceGuard
$vbs = switch ($dg.VirtualizationBasedSecurityStatus) { 0 { 'desactivada' } 1 { 'habilitada, sin correr' } 2 { 'activa' } default { '?' } }
$hvci = if ($dg.SecurityServicesRunning -contains 2) { 'activa' } else { 'desactivada' }
Linea "Seguridad basada en virtualización (VBS): $vbs  |  Integridad de memoria: $hvci"
$hiber = cmd /c 'dir /a C:\hiberfil.sys 2>nul' | Select-String 'hiberfil'
Linea "Hibernación / inicio rápido: $(if ($hiber) { 'activado' } else { 'desactivado (no existe hiberfil.sys)' })"
$sensor = (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy').'01'
Linea "Sensor de almacenamiento: $(if ($sensor -eq 1) { 'activado' } else { 'desactivado' })"

if ($esAdmin) {
    $puntos = @(Get-ComputerRestorePoint)
    if ($puntos.Count -gt 0) {
        $ultimo = $puntos[-1].ConvertToDateTime($puntos[-1].CreationTime).ToString('dd/MM/yyyy')
        Linea "Puntos de restauración: $($puntos.Count) (último: $ultimo)"
    } else {
        Aviso 'No hay puntos de restauración: conviene crear uno antes de hacer ajustes.'
    }
    $arranques = Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-Diagnostics-Performance/Operational'; Id = 100 } -MaxEvents 5
    if ($arranques) {
        Linea 'Últimos arranques (tiempo total que mide Windows):'
        foreach ($ev in $arranques) {
            $ms = (([xml]$ev.ToXml()).Event.EventData.Data | Where-Object Name -eq 'BootTime').'#text'
            Linea ('  {0}:  {1:N1} segundos' -f $ev.TimeCreated.ToString('dd/MM/yyyy HH:mm'), ([double]$ms / 1000))
        }
    }
} else {
    Linea '(sin permiso de administrador no se ven los puntos de restauración ni los tiempos de arranque)' 'DarkGray'
}

# ---------- Resumen ----------
Titulo 'RESUMEN DE AVISOS'
if ($avisos.Count -eq 0) { Linea 'Sin avisos importantes.' 'Green' }
else { $n = 1; foreach ($a in $avisos) { Linea "  $n. $a" 'Yellow'; $n++ } }

Write-Progress -Activity 'Midiendo carpetas' -Completed
$informe | Out-File -FilePath $archivo -Encoding utf8
Write-Host ''
Write-Host "Informe guardado en: $archivo" -ForegroundColor Green
if (-not $SinPausa) { Read-Host 'Enter para cerrar' | Out-Null }
