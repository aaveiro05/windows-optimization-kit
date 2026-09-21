# Mitos

Lo que circula en videos y foros para "acelerar Windows", y lo que pasa en
realidad. Algunos no hacen nada. Otros hacen algo, pero cuestan más de lo que
dan.

**Formato:** lo que se dice → lo que pasa → qué hacer en cambio.

---

### "Limpiá el registro"

**Lo que pasa:** Microsoft no da soporte a los limpiadores de registro y avisa
que pueden dejar el sistema tan inestable que haya que reinstalarlo. Borran
entradas que parecen huérfanas pero que otros programas comparten. La ganancia
de velocidad no existe: el registro no se lee entero en cada operación.

**En cambio:** desinstalá desde Configuración lo que no usás. Eso limpia lo que
haga falta.

---

### "Liberá RAM con este programa"

**Lo que pasa:** Windows usa la RAM libre como caché a propósito, y la suelta
sola cuando un programa la pide. Un liberador de RAM fuerza esos datos al disco,
y cuando se vuelven a necesitar hay que leerlos de ahí: es más lento que no
haber hecho nada.

**En cambio:** si de verdad falta memoria, el monitor lo muestra. Cerrá
programas o sumá RAM.

---

### "Desactivá el archivo de paginación"

**Lo que pasa:** no mejora nada medible. Cuando la memoria se llena, los
programas se cierran sin aviso en vez de ir un poco más lentos.

**En cambio:** dejalo administrado por Windows.

---

### "Borrá la carpeta Prefetch" / "Borrá la caché de shaders"

**Lo que pasa:** las dos existen para que los programas y los juegos abran más
rápido. Borrarlas hace que la próxima vez tarden más, y en los juegos aparecen
tirones mientras los shaders se vuelven a compilar.

**En cambio:** nada. Se mantienen solas.

---

### "En msconfig, poné todos los núcleos al arrancar"

**Lo que pasa:** esa opción no suma núcleos. Es un límite para diagnosticar
problemas, y por defecto Windows ya usa todos.

**En cambio:** nada. Si alguien la tocó, destildala.

---

### "Desactivá estos 30 servicios"

**Lo que pasa:** cada servicio desactivado ahorra muy poco, y alguno termina
siendo el que usaba la impresora, el Bluetooth o las actualizaciones. El
problema aparece semanas después y nadie lo relaciona.

**En cambio:** programas de inicio (ver la [guía general](../guias/general.md)).
Ahí sí se gana, y se revierte con un clic.

---

### "Instalá esta versión liviana de Windows"

Tiny11, AtlasOS, ReviOS y similares.

**Lo que pasa:** son livianas porque quitan componentes, y entre lo que quitan o
frenan están las actualizaciones de seguridad y parte de las protecciones.
Microsoft no les da soporte.

**En cambio:** Windows original más esta guía. Si la PC no da para Windows
original, ver [PC vieja](../guias/pc-vieja.md).

---

### "Este optimizador te acelera la PC con un clic"

**Lo que pasa:** los optimizadores pagos y los "game boosters" cierran procesos
que podés cerrar vos, limpian lo mismo que el Liberador de espacio de Windows, y
muchos suman publicidad o se instalan con otros programas.

**En cambio:** el Liberador de espacio, que viene con Windows (lo usa la
limpieza segura del kit).

---

### "Apagá Windows Defender, consume mucho"

**Lo que pasa:** consume algo durante los análisis, y se puede programar. Una
PC sin antivirus es una PC que en algún momento va a andar mucho peor que lenta.

**En cambio:** un solo antivirus, y programá el análisis para cuando no usás la
PC.

---

### "Usá el plan de energía Máximo rendimiento"

**Lo que pasa:** en una PC de escritorio la diferencia contra "Alto
rendimiento" es mínima. En una notebook sube la temperatura y baja la batería.

**En cambio:** modo "Mejor rendimiento" en Configuración → Sistema → Energía.

---

### "Apagá la integridad de memoria, es lo primero que hay que hacer"

**Lo que pasa:** puede costar rendimiento: entre un 3 y un 6 % en hardware
moderno, más en procesadores viejos, según el juego. A cambio, bloquea drivers
maliciosos. Es una decisión con costo en los dos sentidos.

**En cambio:** dejala activada. Si la apagás para probar, medí antes y después
(ver la [guía gamer](../guias/gamer.md)).

---

### "Pasá un optimizador de TCP para bajar el ping"

**Lo que pasa:** Windows ajusta la red solo desde hace años. El ping depende de
la distancia al servidor, de la conexión y del Wi-Fi, no de un valor escondido
en el registro.

**En cambio:** cable en vez de Wi-Fi, si se puede. El monitor muestra si la
red es el problema.

---

### "Corré DISM con /ResetBase para liberar más espacio"

**Lo que pasa:** libera algo más, pero es irreversible: después no se puede
desinstalar ninguna actualización instalada. Si una actualización trae un
problema, no hay vuelta atrás.

**En cambio:** `DISM /StartComponentCleanup`, que es lo que usa la limpieza
segura. Libera casi lo mismo y no cierra puertas.

---

**Fuentes:** la
[política de Microsoft sobre limpiadores de registro](https://support.microsoft.com/en-us/topic/microsoft-support-policy-for-the-use-of-registry-cleaning-utilities-0485f4df-9520-3691-2461-7b0fd54e8b3a),
sus [opciones para optimizar juegos en Windows 11](https://support.microsoft.com/en-us/windows/options-to-optimize-gaming-performance-in-windows-11-a255f612-2949-4373-a566-ff6f3f474613)
y la prueba de cada punto en el [primer caso](caso-real-01.md).
