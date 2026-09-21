# Hardware

Qué revisar y ajustar del hardware sin comprar nada, y qué conviene comprar
primero cuando no alcanza.

## Medir antes

- **Temperaturas.** HWiNFO, en modo sensores, mientras la PC trabaja en serio
  (un juego o diez minutos de carga pesada). Un procesador de escritorio
  sostenido arriba de 90 °C, o una placa de video arriba de 85 °C, necesita
  limpieza. En notebooks los números son más altos, pero la señal es la misma:
  el monitor del kit marca "procesador frenado con carga".
- **Salud de los discos.** El diagnóstico la muestra; CrystalDiskInfo da más
  detalle. Si dice "Precaución", copia de seguridad ya.
- **Memoria.** El diagnóstico muestra cuántos módulos hay y en qué ranuras. La
  velocidad real está en Administrador de tareas → Rendimiento → Memoria →
  Velocidad.

## Sin gastar

### Polvo

Es la causa de hardware más común de una PC que se volvió lenta con los años:
con los disipadores tapados, el procesador baja su velocidad para no
recalentarse.

En una PC de escritorio: desenchufada, aire comprimido desde adentro hacia
afuera, y los ventiladores sostenidos con un dedo para que no giren (el aire los
hace girar más rápido de lo que soportan). No te olvides de los filtros.

En una notebook, soplá por las rejillas. Abrirla puede anular la garantía y
tiene más riesgo: si no lo hiciste nunca, que lo haga un técnico.

### Pasta térmica

Se seca con los años. Si después de limpiar el polvo las temperaturas siguen
altas, es lo siguiente. En una PC de escritorio es un trabajo de media hora;
buscá una guía de tu modelo exacto de disipador antes de empezar.

### Memoria a su velocidad

Muchas PC tienen la RAM andando por debajo de lo que puede: el módulo dice 3200
MHz y funciona a 2133 o 2400. Se corrige activando el perfil **XMP** (Intel) o
**EXPO** (AMD) en la BIOS. Es un ajuste previsto por el fabricante; si el
equipo se vuelve inestable, se desactiva.

Ojo: algunos procesadores y placas tienen su propio límite. En el
[primer caso](../docs/caso-real-01.md), un i5-9400F, 2666 MHz ya era el máximo
que admite.

### Doble canal

Con dos módulos en las ranuras correctas, la memoria trabaja en doble canal y
duplica su ancho de banda. En placas de cuatro ranuras suelen ser la segunda y
la cuarta (A2 y B2), pero confirmalo en el manual. Con un solo módulo los
gráficos integrados pierden entre un 10 y un 20 %.

### Monitor a su frecuencia real

Muchos monitores de 144 Hz o más andan a 60 porque nadie cambió la
configuración. Revisalo en Configuración → Sistema → Pantalla → Pantalla
avanzada → Frecuencia de actualización.

Dos errores frecuentes en PC de escritorio: el cable conectado a la salida de
la placa madre en vez de a la placa de video, y un cable HDMI viejo que no
soporta la frecuencia del monitor.

### Discos

- **SSD:** dejá al menos un 15 % libre. Windows se ocupa de mantenerlo
  (TRIM). Para confirmar que está activo: `fsutil behavior query
  DisableDeleteNotify` en una terminal; si da `0`, lo está. Nunca lo
  desfragmentes con programas de terceros.
- **Disco rígido:** la optimización semanal de Windows alcanza (`Win + R` →
  `dfrgui`).

### Energía

En una PC de escritorio, modo de energía "Mejor rendimiento". En una notebook,
enchufada cuando se le exige, y con el cargador original: uno de menor potencia
limita el rendimiento aunque la batería marque 100 %.

## Si hay que comprar: el orden que más rinde

1. **SSD**, si Windows está en un disco rígido. Es el salto más grande por
   peso invertido.
2. **RAM**: 8 GB como mínimo, 16 GB para juegos, siempre en pares.
3. **Un SSD más grande**, si el de 240 GB vive lleno.
4. **Placa de video**, solo si el procesador no es el límite. Si el monitor del
   kit muestra el procesador saturado y la placa de video a la mitad, una placa
   nueva no va a cambiar nada.
5. **Procesador y placa madre.** A esa altura conviene evaluar una PC nueva.

## Lo que no hay que tocar

- **Overclock.** Subir frecuencias y voltajes a mano no entra en "sin riesgo".
- **Modo SATA en la BIOS** con Windows ya instalado. Cambiarlo puede hacer que
  Windows no vuelva a arrancar.
- **Actualizar la BIOS "por las dudas".** Solo si corrige un problema que
  tenés, o si lo pide una pieza nueva. Un corte de luz en el medio puede dejar
  la placa inutilizable.
