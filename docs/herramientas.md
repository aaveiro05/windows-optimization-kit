# Herramientas externas

El kit no instala nada. Estas son las herramientas que vale la pena sumar
cuando hace falta ir más allá, con la regla de siempre: se bajan **solo de la
página oficial**, nunca de portales de descargas, que suelen agregar
instaladores con publicidad.

## Para diagnosticar

| Herramienta | Para qué | Nota |
|---|---|---|
| [Autoruns](https://learn.microsoft.com/es-es/sysinternals/downloads/autoruns) | Ver todo lo que arranca con Windows, incluido lo que Configuración no muestra. | Es de Microsoft. Activá "Hide Microsoft Entries" y destildá en vez de borrar: destildar se revierte. |
| [HWiNFO](https://www.hwinfo.com/download/) | Temperaturas, velocidades y si el procesador baja su frecuencia. | Abrilo en modo "Sensors-only". |
| [LatencyMon](https://www.resplendence.com/latencymon) | Encontrar el driver que genera tirones o cortes de audio. | Usalo cuando el monitor del kit marca drivers. |
| [CrystalDiskInfo](https://crystalmark.info/en/software/crystaldiskinfo/) | Salud de los discos. | "Precaución" significa copia de seguridad ya. |
| [WinDirStat](https://windirstat.net/) | Ver qué ocupa el disco, carpeta por carpeta. | Código abierto. |

## Para limpiar más a fondo

| Herramienta | Para qué | Nota |
|---|---|---|
| [Win11Debloat](https://github.com/Raphire/Win11Debloat) | Quitar aplicaciones preinstaladas y sugerencias de Windows. | Código abierto y permite deshacer. Leé cada opción; no lo uses en equipos de trabajo. |
| [O&O ShutUp10++](https://www.oo-software.com/en/shutup10) | Ajustes de privacidad y telemetría. | Quedate con las opciones que marca como recomendadas. |
| [Bulk Crap Uninstaller](https://github.com/Klocman/Bulk-Crap-Uninstaller) | Desinstalar muchos programas juntos, con sus restos. | Código abierto. |
| Microsoft PC Manager | Limpieza y control del inicio, de Microsoft. | Está en Microsoft Store. Hace menos que el kit, pero es oficial. |

## Para PC que no arrancan o con virus que no se dejan borrar

| Herramienta | Para qué |
|---|---|
| [Ventoy](https://www.ventoy.net/) | Armar un pendrive que arranca varias imágenes de sistema. |
| [Hiren's BootCD PE](https://www.hirensbootcd.org/) | Entorno de rescate con herramientas de diagnóstico, copia y antivirus. |

## Para cambiar de sistema

| Herramienta | Para qué |
|---|---|
| [Linux Mint](https://linuxmint.com/) | Reemplazo de Windows para PC que no admiten Windows 11. La edición Xfce es la más liviana. |
| [ChromeOS Flex](https://chromeos.google/products/chromeos-flex/) | Convertir una PC vieja en algo parecido a una Chromebook, si todo pasa por el navegador. |

## Las que no recomiendo

- **Actualizadores de drivers de terceros.** Instalan versiones equivocadas o
  genéricas, y varios traen publicidad. Los drivers se bajan del fabricante.
- **Limpiadores de registro.** Ver [mitos](mitos.md).
- **Tron.** Fue muy popular para limpiar PC desde un pendrive, pero su última
  versión es de 2023 y corre durante horas cosas agresivas sin preguntar.
