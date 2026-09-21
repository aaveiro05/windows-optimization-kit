# PC vieja

Una PC de ocho o diez años no vuelve a ser nueva. Lo que sí se puede lograr es
que deje de ser un problema para lo que se usa hoy: navegador, documentos,
videollamadas. Esta guía va en orden de impacto.

## Primero: dónde está el cuello de botella

El diagnóstico lo dice en la sección de hardware y discos.

| Lo que ves | Qué pesa | Qué hacer |
|---|---|---|
| Windows en disco rígido (HDD) | Es el cuello de botella en casi todas las PC viejas. | Pasar a SSD. Es la mejora más grande que se puede hacer, por lejos. |
| 4 GB de RAM | Windows 10 y 11 arrancan usando casi todo. | Llegar a 8 GB como mínimo, en dos módulos iguales. |
| Un solo módulo de RAM | La memoria trabaja a la mitad de su ancho de banda. Con gráficos integrados se pierde entre un 10 y un 20 %. | Sumar un segundo módulo igual. |
| Procesador de dos núcleos | Es un límite real que ninguna configuración compensa. | Software liviano, o un sistema más liviano (ver abajo). |

Si hay que elegir una sola compra, es el SSD. Uno SATA de 240 o 480 GB es de las
piezas más baratas de una PC, y el cambio se nota desde el arranque. Para
pasarse, conviene una instalación limpia de Windows en el SSD nuevo antes que
clonar el disco viejo con todo lo que tiene acumulado.

## Sin gastar

1. **La [rutina general](general.md).** Primero, siempre.
2. **Programas de inicio.** En una PC vieja cada programa que arranca solo se
   nota en los minutos que tarda en estar usable.
3. **Efectos visuales.** `Win + R` → `sysdm.cpl` → Opciones avanzadas →
   Rendimiento → Configuración → "Ajustar para obtener el mejor rendimiento".
   Después volvé a tildar "Suavizar bordes para las fuentes de pantalla": sin
   eso el texto se ve mal y no se gana casi nada.
4. **Transparencias.** Configuración → Personalización → Colores → Efectos de
   transparencia: desactivado.
5. **Navegador.** Es lo que más memoria usa en una PC de uso diario. Pocas
   pestañas, pocas extensiones y la suspensión de pestañas activada ("Pestañas
   en suspensión" en Edge, "Ahorro de memoria" en Chrome).
6. **Aplicaciones que vienen instaladas.** Desinstalalas desde Configuración.
   Para ir más a fondo está Win11Debloat (ver
   [herramientas](../docs/herramientas.md)), con cuidado y mirando cada opción.
7. **Reinstalar.** En una PC con años de uso, una instalación limpia suele hacer
   más que todo lo anterior junto.

## Windows 10 sin soporte

El soporte de Windows 10 terminó el 14 de octubre de 2025. Las actualizaciones
de seguridad extendidas para usuarios de hogar cubren hasta octubre de 2026.
Después de eso, usar Windows 10 conectado a internet es un riesgo que crece mes
a mes.

- **Si la PC es compatible con Windows 11**, actualizá. La app "Comprobación de
  estado del PC" de Microsoft te dice si lo es.
- **Si no lo es**, la alternativa honesta es otro sistema:
  - **Linux Mint**, en la edición Xfce para equipos más justos. Tiene un
    escritorio parecido al de Windows, es gratis, liviano y se mantiene
    actualizado.
  - **ChromeOS Flex**, si todo lo que se hace pasa por el navegador.

Los dos se pueden probar desde un pendrive, sin instalar nada, antes de
decidir.

## Lo que no conviene

- **Windows modificados** (Tiny11, AtlasOS, ReviOS y similares). Andan más
  livianos porque quitan componentes, y entre lo que quitan o frenan están las
  actualizaciones de seguridad.
- **Limpiadores de registro y liberadores de RAM.** Ver
  [mitos](../docs/mitos.md).
- **Comprar una placa de video para una PC sin SSD.** Primero el disco.
