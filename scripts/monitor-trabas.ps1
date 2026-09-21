<#
  monitor-trabas.ps1
  Mientras jugás, anota cada segundo cuánto se usan el procesador, la placa de video, la memoria,
  los discos y la red. Al terminar te dice QUÉ se saturó y CUÁNDO. SOLO LEE: no cambia nada.

  Uso:
    1. Abrilo y poné cuántos minutos querés medir.
    2. Entrá al juego y jugá normal. Si sentís una traba, acordate más o menos la hora.
    3. Para terminar antes: volvé a esta ventana y apretá Q.

  Parámetros opcionales:
    -Minutos N : duración (si no se pasa, pregunta; Enter = 20)
    -SinPausa  : no espera Enter al final
#>
param([double]$Minutos = 0, [switch]$SinPausa)

# Lee los contadores de Windows con sus nombres en inglés (funciona en Windows en cualquier idioma)
# y sin pasar por WMI, que es mucho más pesado.
if (-not ('PdhQuery' -as [type])) {
    Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;

public class PdhQuery : IDisposable
{
    [DllImport("pdh.dll", CharSet = CharSet.Unicode)]
    static extern uint PdhOpenQuery(string dataSource, IntPtr userData, out IntPtr query);
    [DllImport("pdh.dll", CharSet = CharSet.Unicode)]
    static extern uint PdhAddEnglishCounter(IntPtr query, string fullCounterPath, IntPtr userData, out IntPtr counter);
    [DllImport("pdh.dll")]
    static extern uint PdhCollectQueryData(IntPtr query);
    [DllImport("pdh.dll")]
    static extern uint PdhGetFormattedCounterValue(IntPtr counter, uint format, IntPtr type, out FmtValue value);
    [DllImport("pdh.dll", CharSet = CharSet.Unicode)]
    static extern uint PdhGetFormattedCounterArray(IntPtr counter, uint format, ref uint bufferSize, out uint itemCount, IntPtr itemBuffer);
    [DllImport("pdh.dll")]
    static extern uint PdhCloseQuery(IntPtr query);

    [StructLayout(LayoutKind.Sequential)]
    struct FmtValue { public uint CStatus; public double Value; }

    [StructLayout(LayoutKind.Sequential)]
    struct FmtItem { public IntPtr Name; public uint CStatus; public double Value; }

    const uint FmtDoubleNoCap = 0x00000200 | 0x00008000;
    const uint MoreData = 0x800007D2;

    IntPtr query;
    readonly Dictionary<string, IntPtr> counters = new Dictionary<string, IntPtr>();

    public PdhQuery()
    {
        uint r = PdhOpenQuery(null, IntPtr.Zero, out query);
        if (r != 0) throw new InvalidOperationException("PdhOpenQuery: 0x" + r.ToString("X8"));
    }

    public bool Add(string key, string englishPath)
    {
        IntPtr c;
        if (PdhAddEnglishCounter(query, englishPath, IntPtr.Zero, out c) != 0) return false;
        counters[key] = c;
        return true;
    }

    public void Collect() { PdhCollectQueryData(query); }

    public double One(string key)
    {
        IntPtr c;
        if (!counters.TryGetValue(key, out c)) return double.NaN;
        FmtValue v;
        if (PdhGetFormattedCounterValue(c, FmtDoubleNoCap, IntPtr.Zero, out v) != 0 || v.CStatus > 1) return double.NaN;
        return v.Value;
    }

    public Dictionary<string, double> Many(string key)
    {
        var result = new Dictionary<string, double>(StringComparer.OrdinalIgnoreCase);
        IntPtr c;
        if (!counters.TryGetValue(key, out c)) return result;
        for (int attempt = 0; attempt < 3; attempt++)
        {
            uint size = 0, count;
            if (PdhGetFormattedCounterArray(c, FmtDoubleNoCap, ref size, out count, IntPtr.Zero) != MoreData) return result;
            IntPtr buffer = Marshal.AllocHGlobal((int)size);
            try
            {
                uint r = PdhGetFormattedCounterArray(c, FmtDoubleNoCap, ref size, out count, buffer);
                if (r == MoreData) continue;
                if (r != 0) return result;
                int itemSize = Marshal.SizeOf(typeof(FmtItem));
                for (int i = 0; i < count; i++)
                {
                    var item = (FmtItem)Marshal.PtrToStructure(new IntPtr(buffer.ToInt64() + (long)i * itemSize), typeof(FmtItem));
                    if (item.CStatus > 1) continue;
                    string name = Marshal.PtrToStringUni(item.Name);
                    double previous;
                    result[name] = result.TryGetValue(name, out previous) ? previous + item.Value : item.Value;
                }
                return result;
            }
            finally { Marshal.FreeHGlobal(buffer); }
        }
        return result;
    }

    public void Dispose()
    {
        if (query != IntPtr.Zero) { PdhCloseQuery(query); query = IntPtr.Zero; }
    }
}
'@
}

# ---------- Utilidades ----------
function Valor($diccionario, [string]$clave) { if ($diccionario.ContainsKey($clave)) { $diccionario[$clave] } else { 0 } }
function Entero([double]$x) { if ([double]::IsNaN($x)) { -1 } else { [int][Math]::Round($x) } }
function MsPing($tarea) {
    if ($null -eq $tarea -or -not $tarea.IsCompleted) { return -1 }
    try { if ($tarea.Result.Status -eq 'Success') { return [int]$tarea.Result.RoundtripTime } } catch { }
    return -1
}

$raiz    = Split-Path $PSScriptRoot -Parent
$carpeta = Join-Path $raiz 'informes'
New-Item -ItemType Directory -Path $carpeta -Force | Out-Null
$sello          = '{0}_{1}' -f $env:COMPUTERNAME, (Get-Date -Format 'yyyy-MM-dd_HHmm')
$archivoCsv     = Join-Path $carpeta "monitor_$sello.csv"
$archivoResumen = Join-Path $carpeta "monitor_${sello}_resumen.txt"

Clear-Host
Write-Host '==== MONITOR DE TRABAS (solo lee, no cambia nada) ====' -ForegroundColor Green
if ($Minutos -le 0) {
    $respuesta = Read-Host '¿Cuántos minutos querés medir? (Enter = 20)'
    $Minutos = 20
    $leido = 0.0
    if ([double]::TryParse($respuesta, [ref]$leido) -and $leido -gt 0) { $Minutos = $leido }
}

# ---------- Datos fijos del equipo ----------
$hilos = [Environment]::ProcessorCount
$vramTotal = 0.0
Get-ChildItem 'HKLM:\SYSTEM\ControlSet001\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}' -ErrorAction SilentlyContinue |
    ForEach-Object {
        $m = (Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue).'HardwareInformation.qwMemorySize'
        if ($m -and [double]$m -gt $vramTotal) { $vramTotal = [double]$m }
    }
$router = (Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue | Sort-Object RouteMetric | Select-Object -First 1).NextHop

# ---------- Contadores ----------
$q = New-Object PdhQuery
$contadores = [ordered]@{
    cpu      = '\Processor(*)\% Processor Time'
    dpc      = '\Processor(_Total)\% DPC Time'
    rend     = '\Processor Information(_Total)\% Processor Performance'
    ram      = '\Memory\Available MBytes'
    paginas  = '\Memory\Page Reads/sec'
    discoAct = '\PhysicalDisk(*)\% Idle Time'
    discoLat = '\PhysicalDisk(*)\Avg. Disk sec/Transfer'
    gpu      = '\GPU Engine(*)\Utilization Percentage'
    vram     = '\GPU Adapter Memory(*)\Dedicated Usage'
    vramComp = '\GPU Adapter Memory(*)\Shared Usage'
    proc     = '\Process(*)\% Processor Time'
    procES   = '\Process(*)\IO Data Bytes/sec'
}
$faltan = @($contadores.Keys | Where-Object { -not $q.Add($_, $contadores[$_]) })
if ($faltan.Count) { Write-Host "Aviso: este Windows no tiene estos contadores: $($faltan -join ', ')" -ForegroundColor Yellow }

$q.Collect()
Start-Sleep -Milliseconds 1000
$q.Collect()
$discos = @($q.Many('discoAct').Keys | Where-Object { $_ -ne '_Total' } | Sort-Object)

Write-Host ('Placa de video: {0:N0} GB de VRAM  |  Procesador: {1} hilos  |  Router: {2}' -f ($vramTotal / 1GB), $hilos, $(if ($router) { $router } else { 'no encontrado' }))
Write-Host ("Midiendo {0} minutos. Ya podés abrir el juego y jugar normal." -f $Minutos) -ForegroundColor White
Write-Host 'Para terminar antes: volvé a esta ventana y apretá Q.' -ForegroundColor DarkGray
Write-Host ''

$filas           = New-Object System.Collections.Generic.List[object]
$cpuAcumulada    = @{}
$cpuEnSaturacion = @{}
$segundosSaturados = 0
$esEnPicoDisco   = @{}
$segundosPicoDisco = 0
$yo              = Get-Process -Id $PID
$cpuPropiaInicio = $yo.TotalProcessorTime
$reloj           = [Diagnostics.Stopwatch]::StartNew()
$fin             = (Get-Date).AddMinutes($Minutos)
$pingRouter      = New-Object System.Net.NetworkInformation.Ping
$pingInternet    = New-Object System.Net.NetworkInformation.Ping
$tareaRouter     = $null
$tareaInternet   = $null

# ---------- Medición ----------
try {
    while ((Get-Date) -lt $fin) {
        if ($router -and ($null -eq $tareaRouter -or $tareaRouter.IsCompleted)) { $tareaRouter = $pingRouter.SendPingAsync($router, 900) }
        if ($null -eq $tareaInternet -or $tareaInternet.IsCompleted) { $tareaInternet = $pingInternet.SendPingAsync('1.1.1.1', 900) }

        Start-Sleep -Milliseconds 1000
        $q.Collect()

        $cpu = $q.Many('cpu')
        $cpuTotal = Valor $cpu '_Total'
        $nucleoMax = 0
        foreach ($par in $cpu.GetEnumerator()) { if ($par.Key -ne '_Total' -and $par.Value -gt $nucleoMax) { $nucleoMax = $par.Value } }

        $gpu3d = 0
        foreach ($par in $q.Many('gpu').GetEnumerator()) { if ($par.Key -like '*engtype_3D') { $gpu3d += $par.Value } }
        $vramUso = 0;  foreach ($v in $q.Many('vram').Values)     { if ($v -gt $vramUso)  { $vramUso = $v } }
        $vramComp = 0; foreach ($v in $q.Many('vramComp').Values) { if ($v -gt $vramComp) { $vramComp = $v } }

        # CPU por programa (sumando todos sus procesos), en % del procesador entero
        $porPrograma = @{}
        foreach ($par in $q.Many('proc').GetEnumerator()) {
            $nombre = $par.Key -replace '#\d+$', ''
            if ($nombre -eq '_Total' -or $nombre -eq 'Idle') { continue }
            # Un proceso recién abierto puede dar un primer valor absurdo (miles de %): se descarta
            if ($par.Value -gt 100 * $hilos) { continue }
            $porPrograma[$nombre] = (Valor $porPrograma $nombre) + $par.Value / $hilos
        }

        # Lectura/escritura por programa (disco y red), en MB/s
        $esPorPrograma = @{}
        foreach ($par in $q.Many('procES').GetEnumerator()) {
            $nombre = $par.Key -replace '#\d+$', ''
            if ($nombre -eq '_Total' -or $nombre -eq 'Idle' -or $par.Value -gt 2GB) { continue }
            $esPorPrograma[$nombre] = (Valor $esPorPrograma $nombre) + $par.Value / 1MB
        }
        $topES = ''; $topESValor = 0
        foreach ($par in $esPorPrograma.GetEnumerator()) { if ($par.Value -gt $topESValor) { $topESValor = $par.Value; $topES = $par.Key } }
        $top = ''; $topValor = 0
        foreach ($par in $porPrograma.GetEnumerator()) {
            $cpuAcumulada[$par.Key] = (Valor $cpuAcumulada $par.Key) + $par.Value
            if ($par.Value -gt $topValor) { $topValor = $par.Value; $top = $par.Key }
        }
        if ($cpuTotal -ge 90) {
            $segundosSaturados++
            foreach ($par in $porPrograma.GetEnumerator()) { $cpuEnSaturacion[$par.Key] = (Valor $cpuEnSaturacion $par.Key) + $par.Value }
        }

        $fila = [ordered]@{
            Hora              = (Get-Date).ToString('HH:mm:ss')
            CPU               = Entero $cpuTotal
            NucleoMax         = Entero $nucleoMax
            CPURendimiento    = Entero $q.One('rend')
            DPC               = Entero $q.One('dpc')
            GPU               = Entero ([Math]::Min(100, $gpu3d))
            VRAM_MB           = Entero ($vramUso / 1MB)
            VRAMCompartida_MB = Entero ($vramComp / 1MB)
            RAMLibre_MB       = Entero $q.One('ram')
            LecturasPagina    = Entero $q.One('paginas')
            ProgramaTop       = $top
            ProgramaTopCPU    = Entero $topValor
            ProgramaTopES     = $topES
            ProgramaTopES_MBs = Entero $topESValor
            PingRouter_ms     = MsPing $tareaRouter
            PingInternet_ms   = MsPing $tareaInternet
        }
        $discoAct = $q.Many('discoAct'); $discoLat = $q.Many('discoLat')
        $picoDisco = $false
        foreach ($d in $discos) {
            $etiqueta = ($d -replace '^\d+\s*', '') -replace '[:\s]', ''
            if (-not $etiqueta) { $etiqueta = $d }
            $activo = Entero ([Math]::Max(0, 100 - (Valor $discoAct $d)))
            $ms     = Entero ((Valor $discoLat $d) * 1000)
            $fila["Disco$($etiqueta)_activo"] = $activo
            $fila["Disco$($etiqueta)_ms"]     = $ms
            if ($activo -ge 90 -or $ms -ge 50) { $picoDisco = $true }
        }
        if ($picoDisco) {
            $segundosPicoDisco++
            foreach ($par in $esPorPrograma.GetEnumerator()) { $esEnPicoDisco[$par.Key] = (Valor $esEnPicoDisco $par.Key) + $par.Value }
        }
        $filas.Add([pscustomobject]$fila)

        if ($filas.Count % 5 -eq 0) {
            Write-Host ('{0}  CPU {1,3}%  GPU {2,3}%  VRAM {3:N1}/{4:N0} GB  RAM libre {5:N1} GB  ping {6}/{7} ms  más CPU: {8} {9}%  [quedan {10} s]' -f
                $fila.Hora, $fila.CPU, $fila.GPU, ($vramUso / 1GB), ($vramTotal / 1GB), ($fila.RAMLibre_MB / 1024),
                $fila.PingRouter_ms, $fila.PingInternet_ms, $top, $fila.ProgramaTopCPU, [int]($fin - (Get-Date)).TotalSeconds)
        }

        try {
            if ([Console]::KeyAvailable -and [Console]::ReadKey($true).Key -eq 'Q') { Write-Host 'Cortado con Q.'; break }
        } catch { }
    }
}
finally {
    $reloj.Stop()
    $q.Dispose()
    $n = $filas.Count
    if ($n -gt 0) {
        $filas | Export-Csv -Path $archivoCsv -NoTypeInformation -Encoding UTF8 -UseCulture
        $resumen = New-Object System.Collections.Generic.List[string]
        function Escribir([string]$texto = '', [string]$color = 'Gray') { $resumen.Add($texto); Write-Host $texto -ForegroundColor $color }

        function Episodios([scriptblock]$condicion) {
            $lista = New-Object System.Collections.Generic.List[string]
            $inicio = $null; $duracion = 0
            foreach ($f in $filas) {
                if (& $condicion $f) { if (-not $inicio) { $inicio = $f.Hora }; $duracion++ }
                elseif ($inicio) { $lista.Add("$inicio ($duracion s)"); $inicio = $null; $duracion = 0 }
            }
            if ($inicio) { $lista.Add("$inicio ($duracion s)") }
            return ,$lista
        }

        function Chequeo([string]$titulo, [scriptblock]$condicion, [string]$peor, [string]$queHacer, [switch]$Informativo) {
            $segundos = @($filas | Where-Object { & $condicion $_ }).Count
            $porcentaje = $segundos / $n
            $color = if ($porcentaje -ge 0.05 -and -not $Informativo) { 'Yellow' } elseif ($segundos -gt 0) { 'White' } else { 'DarkGray' }
            Escribir ('{0,-44} {1,6:P1} del tiempo   (peor: {2})' -f $titulo, $porcentaje, $peor) $color
            if ($segundos -gt 0) {
                $momentos = Episodios $condicion
                $texto = ($momentos | Select-Object -First 6) -join ', '
                if ($momentos.Count -gt 6) { $texto += " y $($momentos.Count - 6) más" }
                Escribir "      cuándo: $texto" 'DarkGray'
                if ($porcentaje -ge 0.02) { Escribir "      -> $queHacer" }
            }
            [pscustomobject]@{ Titulo = $titulo; Porcentaje = $porcentaje; Informativo = [bool]$Informativo }
        }

        function Maximo([string]$columna) { ($filas | Where-Object { $_.$columna -ge 0 } | Measure-Object $columna -Maximum).Maximum }

        Escribir ''
        Escribir ("==== RESUMEN: {0} segundos medidos ====" -f $n) 'Green'
        Escribir ''
        $resultados = @()
        $resultados += Chequeo 'Procesador saturado (uso total >= 90 %)' { param($f) $f.CPU -ge 90 } "$(Maximo 'CPU') %" `
            'El procesador no da abasto: cerrá programas de fondo y probá un tope de FPS. Abajo está quién lo usa.'
        $resultados += Chequeo 'Placa de video al máximo (>= 97 %)' { param($f) $f.GPU -ge 97 } "$(Maximo 'GPU') %" `
            'Es normal sin tope de FPS: limita los FPS pero por sí sola no suele trabar.' -Informativo
        if ($vramTotal -gt 0) {
            $limiteVram = [int]($vramTotal / 1MB * 0.95)
            $resultados += Chequeo 'Memoria de video llena (>= 95 % de VRAM)' { param($f) $f.VRAM_MB -ge $limiteVram } `
                ('{0:N1} de {1:N0} GB, compartida hasta {2:N1} GB' -f ((Maximo 'VRAM_MB') / 1024), ($vramTotal / 1GB), ((Maximo 'VRAMCompartida_MB') / 1024)) `
                'Causa típica de tirones: bajá la calidad de TEXTURAS en el juego.'
        }
        $resultados += Chequeo 'Poca RAM libre (< 1,5 GB)' { param($f) $f.RAMLibre_MB -ge 0 -and $f.RAMLibre_MB -lt 1536 } `
            ('mínimo {0:N1} GB libres' -f (($filas | Where-Object RAMLibre_MB -ge 0 | Measure-Object RAMLibre_MB -Minimum).Minimum / 1024)) `
            'Falta memoria: cerrá programas abiertos (navegador, Discord, etc.).'
        $resultados += Chequeo 'Windows leyendo memoria del disco (> 300/s)' { param($f) $f.LecturasPagina -gt 300 } "$(Maximo 'LecturasPagina')/s" `
            'Windows está sacando datos del archivo de paginación: suele ir junto con poca RAM libre.'
        foreach ($d in $discos) {
            $etiqueta = ($d -replace '^\d+\s*', '') -replace '[:\s]', ''
            if (-not $etiqueta) { $etiqueta = $d }
            $colAct = "Disco$($etiqueta)_activo"; $colMs = "Disco$($etiqueta)_ms"
            $resultados += Chequeo "Disco $etiqueta al límite (>= 90 % o >= 50 ms)" ([scriptblock]::Create("param(`$f) `$f.'$colAct' -ge 90 -or `$f.'$colMs' -ge 50")) `
                "$(Maximo $colAct) % / $(Maximo $colMs) ms" `
                "Si el juego está en el disco $etiqueta, esto provoca tirones al cargar mapas o zonas."
        }
        $resultados += Chequeo 'Drivers acaparando el procesador (DPC >= 5 %)' { param($f) $f.DPC -ge 5 } "$(Maximo 'DPC') %" `
            'Algún driver interrumpe demasiado: probá LatencyMon para ver cuál.'
        $resultados += Chequeo 'Procesador frenado con carga (posible calor)' { param($f) $f.CPU -ge 70 -and $f.CPURendimiento -ge 0 -and $f.CPURendimiento -lt 80 } `
            ('rendimiento mínimo {0} %' -f ($filas | Where-Object CPURendimiento -ge 0 | Measure-Object CPURendimiento -Minimum).Minimum) `
            'El procesador bajó su velocidad justo cuando más se lo necesitaba: revisá temperaturas con HWiNFO.'
        # Red: un ping suelto sin respuesta no es un corte (muchos servidores ignoran algunos pings).
        # Cuenta como corte recién con 3 segundos seguidos sin respuesta.
        foreach ($col in 'PingRouter_ms', 'PingInternet_ms') {
            $marca = "Corte_$col"
            for ($i = 0; $i -lt $n; $i++) { $filas[$i] | Add-Member -NotePropertyName $marca -NotePropertyValue $false -Force }
            $i = 0
            while ($i -lt $n) {
                if ($filas[$i].$col -lt 0) {
                    $j = $i; while ($j -lt $n -and $filas[$j].$col -lt 0) { $j++ }
                    if ($j - $i -ge 3) { for ($k = $i; $k -lt $j; $k++) { $filas[$k].$marca = $true } }
                    $i = $j
                } else { $i++ }
            }
        }
        $sueltosRouter   = @($filas | Where-Object { $_.PingRouter_ms -lt 0 -and -not $_.Corte_PingRouter_ms }).Count
        $sueltosInternet = @($filas | Where-Object { $_.PingInternet_ms -lt 0 -and -not $_.Corte_PingInternet_ms }).Count
        if (@($filas | Where-Object PingRouter_ms -ge 0).Count -gt 0) {
            $resultados += Chequeo 'Red local: cortes o demora (> 20 ms)' { param($f) $f.Corte_PingRouter_ms -or $f.PingRouter_ms -gt 20 } `
                "$(Maximo 'PingRouter_ms') ms, $sueltosRouter pings sueltos sin respuesta" `
                'El problema está entre la PC y el router (cable, placa de red o router).'
        } else { Escribir 'Red local: el router no responde ping (pasa con algunos routers), no se pudo medir.' 'DarkGray' }
        if (@($filas | Where-Object PingInternet_ms -ge 0).Count -gt 0) {
            $resultados += Chequeo 'Internet: cortes o picos (> 150 ms)' { param($f) $f.Corte_PingInternet_ms -or $f.PingInternet_ms -gt 150 } `
                "$(Maximo 'PingInternet_ms') ms, $sueltosInternet pings sueltos sin respuesta (normal)" `
                'Eso se siente como LAG en juegos online: es la conexión, no el rendimiento de la PC.' -Informativo
        }

        Escribir ''
        Escribir 'Quién usó más procesador (promedio de toda la medición, en % del total):' 'Cyan'
        $cpuAcumulada.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 8 |
            ForEach-Object { Escribir ('  {0,5:N1} %  {1}' -f ($_.Value / $n), $_.Key) }
        if ($segundosSaturados -gt 0) {
            Escribir 'Y en los momentos con el procesador saturado:' 'Cyan'
            $cpuEnSaturacion.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 6 |
                ForEach-Object { Escribir ('  {0,5:N1} %  {1}' -f ($_.Value / $segundosSaturados), $_.Key) }
        }
        if ($segundosPicoDisco -gt 0) {
            Escribir "Quién leía/escribía más en los $segundosPicoDisco segundos con el disco al límite (MB/s promedio, disco y red):" 'Cyan'
            $esEnPicoDisco.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 6 |
                ForEach-Object { Escribir ('  {0,6:N1} MB/s  {1}' -f ($_.Value / $segundosPicoDisco), $_.Key) }
        }

        Escribir ''
        $problemas = @($resultados | Where-Object { -not $_.Informativo -and $_.Porcentaje -ge 0.02 } | Sort-Object Porcentaje -Descending)
        if ($problemas.Count -eq 0) {
            Escribir 'VEREDICTO: nada se saturó de forma notable.' 'Green'
            Escribir 'Si igual sentiste trabas, los sospechosos que este monitor no ve son: compilación de shaders del juego,'
            Escribir 'drivers (LatencyMon), temperatura (HWiNFO) o tiempos de cuadro irregulares (overlay de AMD).'
        } else {
            Escribir ('VEREDICTO: lo que más se saturó fue "{0}" ({1:P1} del tiempo).' -f $problemas[0].Titulo, $problemas[0].Porcentaje) 'Yellow'
        }
        $yo.Refresh()
        $usoPropio = ($yo.TotalProcessorTime - $cpuPropiaInicio).TotalSeconds / [Math]::Max(1, $reloj.Elapsed.TotalSeconds) / $hilos
        Escribir ('(El propio monitor usó {0:P1} del procesador.)' -f $usoPropio) 'DarkGray'

        $resumen | Out-File -FilePath $archivoResumen -Encoding utf8
        Write-Host ''
        Write-Host "Datos segundo a segundo: $archivoCsv" -ForegroundColor Green
        Write-Host "Resumen: $archivoResumen" -ForegroundColor Green
    } else {
        Write-Host 'No se llegó a medir nada.' -ForegroundColor Yellow
    }
    if (-not $SinPausa) { Read-Host 'Enter para cerrar' | Out-Null }
}
