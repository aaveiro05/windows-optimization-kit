# Gamer y tirones

Tener muchos FPS y que el juego se sienta trabado no es contradictorio. A 144
FPS cada cuadro tarda unos 7 ms. Si uno tarda 60, el promedio casi no cambia,
pero lo sentís como un tirón. Eso es el *stuttering*.

Por eso optimizar y sacar los tirones no son lo mismo. La limpieza deja la PC
en orden. Los tirones se encuentran midiendo en el momento en que pasan.

## El método

1. Abrí `4-MONITOR-TRABAS.cmd` antes de jugar y poné cuántos minutos medir
   (35 alcanza para una partida). Si sentís un tirón, acordate más o menos la
   hora.
2. Al terminar, leé el resumen: qué se saturó, cuándo, quién usaba el
   procesador y quién usaba el disco en los picos.
3. Cambiá **una sola cosa**.
4. Jugá otra partida parecida (mismo modo, mapa similar), con el monitor.
5. Compará. Si no mejoró, deshacé el cambio.

Para ver los tirones con los ojos, el overlay del driver muestra el tiempo por
cuadro: `Ctrl + Shift + O` en AMD, `Alt + R` en la app de NVIDIA. Si el gráfico
tiene picos, eso es lo que sentís.

El monitor usa alrededor del 1 % del procesador. No es gratis, pero es mucho
menos de lo que busca.

## Cómo leer el resumen

| Lo que marca | Qué significa | Qué probar |
|---|---|---|
| Procesador saturado | El procesador no da abasto y el juego espera. | Cerrar lo que corre de fondo, poner tope de FPS. |
| Placa de video al máximo | Es normal sin tope de FPS. Limita cuántos FPS tenés, pero sola no suele trabar. | Bajar calidad solo si los FPS no alcanzan. |
| Memoria de video llena | La placa se queda sin VRAM y tiene que traer texturas desde la RAM. Es la causa clásica de tirones. | Bajar la calidad de **texturas** antes que cualquier otra cosa. |
| Poca RAM libre, Windows leyendo memoria del disco | Falta memoria y Windows usa el disco como reemplazo. | Cerrar programas. Si pasa con todo cerrado, hace falta más RAM. |
| Disco al límite | Si el juego está en ese disco, traba al cargar zonas o mapas. | Ver quién usaba el disco en los picos; liberar espacio; juego en SSD. |
| Drivers acaparando el procesador | Algún driver interrumpe demasiado. | LatencyMon, para ver cuál (ver [herramientas](../docs/herramientas.md)). |
| Procesador frenado con carga | Bajó su velocidad justo cuando más se lo necesitaba. Casi siempre es temperatura. | Ver [hardware](hardware.md). |
| Red con cortes o picos | Eso se siente como lag. No es un problema de rendimiento de la PC. | Revisar cable, router o conexión. |

## Causas frecuentes, de la más a la menos probable

### 1. Programas de fondo compitiendo con el juego

Es lo que más se repite, sobre todo en procesadores de 4 o 6 hilos. En el
[primer caso](../docs/caso-real-01.md), mientras el juego usaba el 23 % del
procesador, la ventana del launcher usaba el 22 %, el cliente del juego otro 9 %
y una app de coaching un 5 %. Todo lo de fondo junto pesaba más que el juego.

- Cerrá la ventana de los launchers antes de entrar a la partida.
- Cerrá el navegador: en ese mismo equipo, durante una pantalla de carga, llegó
  a usar la mitad del procesador.
- Si el juego tiene la opción, cerrá su cliente durante la partida (en League
  of Legends: Configuración → Cliente → "Cerrar el cliente durante la
  partida").
- Desactivá el overlay de Discord si no lo usás.

### 2. Sin tope de FPS

Con monitores de 144, 165 o 180 Hz, el juego sin tope empuja al procesador al
máximo para sacar cuadros que no puede sostener, y los tiempos por cuadro
quedan irregulares. Un tope un poco por debajo de lo que sostenés casi siempre
se siente más fluido que FPS altos y desparejos.

Si el monitor tiene FreeSync o G-Sync, activalo en el driver y en el monitor, y
poné el tope unos 3 FPS por debajo de la frecuencia del monitor.

Revisá también que el monitor esté andando a su frecuencia real (ver
[hardware](hardware.md)): muchos de 144 Hz vienen configurados en 60.

### 3. Memoria de video

Con placas de 4 GB, las texturas en alto llenan la VRAM en muchos juegos
actuales. El monitor muestra el pico de uso. Si llega al tope, bajá texturas.

### 4. Mouse con frecuencia de sondeo alta

Los mouse de 2000, 4000 u 8000 Hz le mandan al procesador esa cantidad de
avisos por segundo. En procesadores de 6 hilos eso alcanza para generar
tirones. A 1000 Hz la diferencia no se nota en la mano. Se cambia desde el
programa del mouse.

### 5. Grabación y overlays

La grabación continua ("repetición instantánea" en AMD y NVIDIA, "Grabar lo
que pasó" en la Xbox Game Bar) graba todo el tiempo aunque no guardes nada.
Dejá una sola, o ninguna si no la usás.

### 6. Disco

Un juego en disco rígido traba al cargar zonas. Un SSD casi lleno también, en
picos cortos. En el primer caso hubo 7 picos de hasta 165 ms con el navegador
abierto y ninguno por encima de 28 ms con el navegador cerrado.

### 7. Shaders

Después de actualizar el driver o el juego, las primeras partidas traban
mientras se compilan los shaders. Se va solo. Borrar la caché de shaders "para
optimizar" logra justo lo contrario.

### 8. Drivers y temperatura

Si el monitor marca drivers o procesador frenado, el problema está ahí y no en
la configuración del juego. LatencyMon para drivers, HWiNFO para temperaturas.

## Ajustes de Windows

- **Modo de juego:** activado (Configuración → Juegos). Viene así de fábrica.
- **Optimizaciones para juegos en ventana:** activadas (Configuración →
  Sistema → Pantalla → Gráficos).
- **Programación de GPU acelerada por hardware:** solo aparece si la placa lo
  soporta. Probá con y sin, midiendo.
- **Energía:** en una PC de escritorio, modo "Mejor rendimiento". En una
  notebook, lo mismo pero enchufada.
- **Integridad de memoria** (Seguridad de Windows → Seguridad del dispositivo →
  Aislamiento del núcleo). Microsoft reconoce que puede bajar el rendimiento en
  algunos equipos. Las pruebas publicadas hablan de un 3 a 6 % en hardware
  moderno y hasta un 15 % en procesadores viejos, según el juego. Desde octubre
  de 2026 Windows la activa solo en los equipos compatibles, salvo que la hayas
  apagado antes. Mi recomendación es dejarla: protege contra drivers
  maliciosos. Si la apagás para probar, medí, y decidí con el número.

## Lo que no hace falta

- **"Game boosters" y optimizadores para gamers.** Cierran programas que podés
  cerrar vos, y algunos instalan publicidad.
- **Ajustes de red** (optimizadores de TCP, desactivar Nagle). Windows ya ajusta
  la red solo. Si la red es el problema, el monitor lo muestra.
- **Borrar Prefetch o la caché de shaders**, o desactivar el archivo de
  paginación. Ver [mitos](../docs/mitos.md).
