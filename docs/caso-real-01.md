# Caso 1: desktop gamer de 2019

El equipo donde se armó y se probó el kit. Todos los números salen de los
informes del kit. Los informes no están en el repositorio porque tienen el
nombre del equipo, los programas instalados y la IP del router.

## El equipo

| | |
|---|---|
| Procesador | Intel Core i5-9400F (6 núcleos, 6 hilos) |
| Memoria | 32 GB DDR4-2666 en doble canal |
| Video | Radeon RX 570, 4 GB |
| Discos | SSD WD Green de 240 GB (sin memoria DRAM propia) y disco rígido de 1 TB |
| Monitor | 1080p a 180 Hz |
| Sistema | Windows 11 Pro 25H2 |

## El problema

Tirones en los juegos (League of Legends y Counter-Strike 2) y el disco C:
siempre lleno.

## Lo que mostró el diagnóstico

- **C: al 95 %:** 10,2 GB libres de 222. Counter-Strike 2 ocupaba 67 GB,
  League of Legends 37, Windows 38, la caché de Spotify 10 y la papelera 4,5.
- **El inicio ya estaba bastante limpio:** 6 de 11 programas ya estaban
  desactivados.
- **Memoria y placa de video, sanas.** La RAM ya estaba en doble canal y a la
  máxima velocidad que admite el procesador.

## Lo que se hizo, en orden

**1. Limpieza segura: +8,0 GB.** El Liberador de espacio aportó 7,7, casi todo
por actualizaciones viejas de Windows. Los temporales, 0,24. DISM, nada: el
Liberador ya había hecho esa limpieza.

**2. A mano: caché de Spotify y papelera.** C: quedó con 31,4 GB libres (86 %).

**3. Medir una partida.** En una muestra de 30 segundos el procesador estaba
entre 70 y 82 %. El juego usaba el 23 %. La ventana abierta del launcher (Riot
Client) usaba el 22 %, el cliente del juego el 9 % y una app de coaching el 5 %.
Lo que corría de fondo pesaba más que el juego.

**4. Cerrar la ventana del launcher.** Una partida completa de 29 minutos: el
procesador en 47 % de mediana y por debajo de 65 % el 95 % del tiempo. Quedaron
dos cosas:

- 4 segundos de procesador saturado durante la pantalla de carga, con el
  navegador usando la mitad del procesador.
- 7 picos de un segundo en los que el SSD tardó entre 35 y 165 ms en
  responder, cuando lo normal en ese disco es 0 a 1 ms.

**5. Jugar con el navegador cerrado.** Otra partida, de 24 minutos: procesador
en 44 % de mediana, ningún pico del SSD por encima de 28 ms. Lo único que
saturó el procesador fueron 2 segundos del anticheat (Riot Vanguard), que no se
puede quitar.

## Resultado

| | Antes | Después |
|---|---|---|
| Espacio libre en C: | 10,2 GB | 31,4 GB |
| Procesador en partida | 70–82 % (muestra de 30 s) | 44 % de mediana (24 min) |
| Picos del SSD en partida | hasta 165 ms | máximo 28 ms |
| Sensación | tirones | "todo bien" |

## Lo que dejó este caso

- **La limpieza liberó espacio, pero no sacó los tirones.** Los sacó medir y
  encontrar qué competía con el juego.
- **La ventana de un launcher puede consumir tanto procesador como el juego.**
  Con 6 hilos y sin hyperthreading, eso se siente.
- **DISM después del Liberador de espacio no aporta nada.** La limpieza de
  actualizaciones ya lo cubre. Queda anotado para simplificar la limpieza.
- **Los picos del SSD desaparecieron con el navegador cerrado.** Es una
  coincidencia en dos sesiones, no una prueba. Por eso el monitor ahora también
  anota qué programa usa el disco en cada pico.
- **Un SSD sin DRAM y casi lleno es la próxima mejora de hardware** si los
  picos vuelven: uno de 500 GB o 1 TB.

## Pendiente

Medir Counter-Strike 2, que le exige más al procesador y puede llenar los 4 GB
de la placa de video.
