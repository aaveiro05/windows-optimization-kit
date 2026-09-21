# Guía general

La rutina base. Sirve para cualquier PC con Windows 10 u 11 y conviene hacerla
antes de cualquier otra guía. Lleva entre media hora y una hora, casi todo
esperando.

## 1. Diagnóstico

Abrí `1-DIAGNOSTICO.cmd` y aceptá el permiso de administrador. Sin permiso
también funciona, pero no puede leer los tiempos de arranque ni los puntos de
restauración.

Al final aparece un resumen de avisos. Ese informe es tu "antes": guardalo.

Lo primero que hay que mirar:

- **Espacio libre en C:.** Un SSD arriba del 85–90 % se pone más lento: usa el
  espacio libre como memoria rápida de escritura, y cuando no lo tiene, cada
  escritura cuesta más. Además, Windows necesita lugar para actualizarse.
- **En qué disco está Windows.** Si el informe dice disco rígido (HDD), eso
  pesa más que todo el resto de esta guía junto. Pasá directo a
  [hardware](hardware.md).
- **Salud de los discos.** Si algún disco no dice `Healthy`, hacé una copia de
  seguridad antes que cualquier otra cosa.
- **Días encendida.** Más de una semana sin reiniciar acumula procesos
  colgados. "Apagar" con el inicio rápido activado no cuenta como reinicio.

## 2. Limpieza segura

Primero `2-SIMULAR-LIMPIEZA.cmd`, para ver qué va a hacer. Después
`3-LIMPIEZA-SEGURA.cmd`.

La limpieza crea un punto de restauración, borra temporales de más de un día,
corre el Liberador de espacio de Windows solo con categorías seguras y limpia
componentes viejos con DISM. Tarda entre 10 y 20 minutos. En el último paso la
ventana puede parecer trabada varios minutos: no la cierres.

En el primer equipo donde se probó liberó 7,7 GB, casi todo de actualizaciones
viejas de Windows.

## 3. Lo que se limpia a mano

La limpieza no toca nada que pueda ser tuyo. Esto queda para vos:

- **Papelera.** `Win + R` → `shell:RecycleBinFolder`. Revisala antes de
  vaciarla: lo que se vacía no vuelve.
- **Descargas.** Ordená la carpeta por tamaño. Suele haber instaladores viejos
  de varios GB.
- **Cachés de aplicaciones.** Spotify guarda entre 5 y 10 GB sin avisar
  (Configuración → Almacenamiento → Borrar caché). Los navegadores y Discord
  también acumulan, aunque menos.
- **Programas que no usás.** Configuración → Aplicaciones → Aplicaciones
  instaladas, ordenado por tamaño.
- **Juegos.** El diagnóstico muestra cuánto ocupa cada uno y cuándo se jugó por
  última vez.

## 4. Programas de inicio

`Win + R` → `ms-settings:startupapps`.

El criterio es simple: desactivá lo que podés abrir a mano cuando lo necesitás.
Launchers de juegos, chats y aplicaciones de periféricos suelen entrar acá (si
tu mouse o teclado guarda los perfiles en el propio dispositivo, el programa no
hace falta de fondo).

No desactives el antivirus, los drivers de audio o del touchpad, la
sincronización de archivos que usás (OneDrive, Google Drive) ni los anticheats
que te piden tus juegos.

Muchos programas se vuelven a activar solos. Además de desactivarlos en
Windows, sacá la opción "Iniciar con Windows" en su propia configuración. Para
ver todo lo que arranca, incluso lo escondido, está Autoruns (ver
[herramientas](../docs/herramientas.md)).

## 5. Actualizaciones

- **Windows Update**, incluidas las actualizaciones opcionales.
- **Driver de la placa de video**, desde la página del fabricante (AMD, NVIDIA
  o Intel), no desde programas "actualizadores de drivers".
- **Programas.** En una terminal, `winget upgrade` lista lo que tiene versión
  nueva y `winget upgrade --all` actualiza todo. Mirá la lista antes.

## 6. Seguridad

Con un antivirus alcanza. Dos a la vez no protegen más: se pelean por los
mismos archivos y hacen todo más lento.

Si sospechás de algo raro: Seguridad de Windows → Protección contra virus y
amenazas → Opciones de examen → **Examen de Microsoft Defender Antivirus (sin
conexión)**. Reinicia la PC y revisa antes de que Windows arranque.

## 7. Medir de nuevo

Reiniciá y corré otra vez el diagnóstico. Compará con el de antes: espacio,
programas activos al inicio, tiempo de arranque.

## Mantenimiento

- **Cada mes:** limpieza segura y una mirada a los programas de inicio.
- **Cada seis meses:** diagnóstico completo y limpieza de polvo (ver
  [hardware](hardware.md)).
- **Siempre:** el Sensor de almacenamiento activado (Configuración → Sistema →
  Almacenamiento).

## Si nada de esto alcanza

En una PC con años de programas instalados y desinstalados, reinstalar Windows
hace más que cualquier optimización. De menor a mayor:

1. **Corregir problemas con Windows Update** (Configuración → Sistema →
   Recuperación). Reinstala Windows y conserva archivos, programas y
   configuración.
2. **Restablecer este PC**, conservando los archivos.
3. **Instalación limpia**, con copia de seguridad previa.
