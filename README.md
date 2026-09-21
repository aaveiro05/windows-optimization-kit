# Kit de optimización para Windows

Cuatro ejecutables y una guía para dejar una PC con Windows en el mejor estado
posible sin romper nada: qué medir, qué limpiar, qué cambiar y, sobre todo, qué
no tocar.

Lo empecé con mi propia PC. Tenía el SSD al 95 % y tirones en los juegos que no
se iban con ningún truco de internet. Todo lo que está acá lo probé primero en
ese equipo, midiendo antes y después. Los números están en
[el caso real](docs/caso-real-01.md).

## Qué resuelve

Una PC lenta casi nunca tiene un solo problema, y casi nunca es el que uno cree.
Lo habitual es una mezcla: disco lleno, programas que arrancan solos, restos de
actualizaciones y algo en segundo plano que se come el procesador justo cuando
más se lo necesita.

El kit hace tres cosas:

- **Diagnostica** el equipo y deja un informe con lo que encontró.
- **Limpia** lo que se puede borrar sin perder nada tuyo.
- **Mide** qué se satura mientras usás la PC, para encontrar la causa de los
  tirones en vez de adivinarla.

Lo que no se puede automatizar sin riesgo (qué programa sobra, qué juego mover,
si conviene reinstalar) está explicado en las guías, paso a paso.

## Cómo se usa

1. Descargá el kit desde **Code → Download ZIP**.
2. Antes de descomprimir: clic derecho en el ZIP → **Propiedades** → tildá
   **Desbloquear** → Aceptar. Si te lo salteás, Windows va a pedir confirmación
   cada vez que abras un ejecutable.
3. Descomprimilo donde quieras. Funciona igual desde un pendrive.
4. Abrí los ejecutables en orden.

| Ejecutable | Qué hace | ¿Cambia algo? |
|---|---|---|
| `1-DIAGNOSTICO.cmd` | Revisa hardware, discos, programas de inicio, juegos instalados y configuración. Deja un informe. | No |
| `2-SIMULAR-LIMPIEZA.cmd` | Muestra qué borraría la limpieza. | No |
| `3-LIMPIEZA-SEGURA.cmd` | Crea un punto de restauración y borra temporales, restos de actualizaciones y componentes viejos de Windows. | Sí, con confirmación |
| `4-MONITOR-TRABAS.cmd` | Mientras jugás o trabajás, anota cada segundo qué recurso se satura y quién lo está usando. | No |

Los informes quedan en la carpeta `informes`, con el nombre del equipo y la
fecha. Después de cada cambio, volvé a correr el diagnóstico o el monitor y
compará.

## Reglas

No son preferencias. Cada una viene de algo que sale caro arreglar después.

- **Primero medir, después tocar.** Sin un número de antes, cualquier mejora es
  una sensación. Por eso el diagnóstico y el monitor van primero y no cambian
  nada.
- **Los archivos personales no se tocan.** La limpieza no entra a Documentos,
  Descargas, Escritorio ni a la papelera. Lo que es del usuario, lo borra el
  usuario.
- **Todo cambio tiene vuelta atrás.** Antes de limpiar se crea un punto de
  restauración, y no se usa nada irreversible como `DISM /ResetBase`.
- **Herramientas de Windows antes que programas de terceros.** El Liberador de
  espacio, DISM y los contadores de rendimiento vienen con el sistema. El kit no
  instala ni descarga nada.
- **Un cambio por vez.** Si cambiás tres cosas y mejora, no sabés cuál sirvió, y
  la próxima vez vas a repetir las tres.
- **El código se lee.** Son scripts de PowerShell comentados, sin nada compilado
  ni oculto. Si no entendés qué hace una línea, no la corras.

## Qué guía leer

- [General](guias/general.md): la rutina base, para cualquier PC.
- [Gamer y tirones](guias/gamer.md): cómo encontrar la causa del stuttering y
  qué ajustar.
- [PC vieja](guias/pc-vieja.md): qué se puede recuperar, qué no, y cuándo
  conviene cambiar de sistema.
- [Trabajo y oficina](guias/trabajo.md): lo que no hay que tocar en un equipo
  del que depende alguien.
- [Hardware](guias/hardware.md): temperatura, memoria, discos y qué conviene
  comprar primero cuando no alcanza.

Y dos de consulta: [mitos](docs/mitos.md), con lo que circula y no sirve o
rompe cosas, y [herramientas externas](docs/herramientas.md), para cuando sí
vale la pena instalar algo.

## Resultados en el primer equipo

Desktop de 2019: i5-9400F, 32 GB de RAM, Radeon RX 570 de 4 GB y un SSD de
240 GB.

| | Antes | Después |
|---|---|---|
| Espacio libre en C: | 10,2 GB (95 % lleno) | 31,4 GB (86 %) |
| Procesador durante una partida | 70–82 % (muestra de 30 s) | 44 % (mediana de 24 min) |
| Picos de demora del SSD en partida | hasta 165 ms | ninguno por encima de 28 ms |

La mejora grande en los juegos no vino de la limpieza. Vino de ver, con el
monitor, que la ventana abierta de un launcher usaba el 22 % del procesador
mientras se jugaba.

## Lo que este kit no hace

No hace magia. Si el problema es de hardware (Windows en un disco rígido, 4 GB
de RAM, un procesador de hace diez años), la guía te dice qué conviene cambiar,
pero ningún script lo compensa.

Tampoco aplica ajustes agresivos: no desactiva servicios en masa, no toca el
registro para "acelerar" nada, no apaga Windows Defender ni las
actualizaciones. Casi todo eso da poco o nada, y lo que sí da algo tiene un
costo que conviene decidir a conciencia. Está explicado en [mitos](docs/mitos.md).

## Requisitos

Windows 10 u 11. La limpieza necesita permiso de administrador; el diagnóstico
y el monitor funcionan sin él, con algo menos de información.

## Estado

Versión inicial, probada a fondo en un equipo. Lo que sigue:

- Sumar casos de otras PC: una vieja con disco rígido y una de oficina.
- Un ejecutable para revisar los programas de inicio, con consulta antes de
  desactivar cada uno.
- Que el diagnóstico compare solo contra el informe anterior.

Los cambios quedan anotados en el [registro de cambios](CHANGELOG.md).

## Licencia

MIT. Usalo, modificalo y compartilo. Si lo mejorás, me interesa saber cómo.

---

**In English.** A small toolkit to diagnose, clean and measure a Windows PC
without breaking anything: a read-only diagnostic, a dry run of the cleanup, a
safe cleanup (restore point first, personal files never touched) and a
lightweight monitor that logs, second by second, which resource saturates while
you play or work. Scripts and guides are in Spanish; the PowerShell code is
commented and easy to follow.
