# Trabajo y oficina

En una PC de la que depende el trabajo de alguien, el orden de prioridades
cambia: primero que nada se rompa, después que ande más rápido. Una
optimización que deja los archivos sin sincronizar o la VPN sin andar el lunes
a la mañana es peor que una PC lenta.

## Antes de empezar

- **Copia de seguridad verificada.** No alcanza con que exista: abrí un archivo
  de la copia y fijate que se lea.
- **Preguntá qué se usa.** Programas de gestión, VPN, certificados y firmas
  digitales, módulos de seguridad del home banking, impresoras, escáneres y
  carpetas compartidas. Todo eso tiene piezas que arrancan con Windows y que
  parecen prescindibles hasta que faltan.
- **¿Es un equipo administrado?** Si en Configuración → Cuentas → Acceso a
  trabajo o escuela hay una cuenta de empresa, el equipo tiene políticas de
  alguien más. No apliques ajustes: hablá con quien lo administra.
- **BitLocker.** Si el disco está cifrado (Configuración → Privacidad y
  seguridad → Cifrado del dispositivo), tené a mano la clave de recuperación
  antes de tocar la BIOS. Un cambio de firmware puede hacer que Windows la pida
  al arrancar, y sin la clave no hay forma de entrar. Si la cuenta es de
  Microsoft, la clave está en aka.ms/myrecoverykey.

## Lo que sí conviene

- La [rutina general](general.md): diagnóstico y limpieza segura.
- Programas de inicio, desactivando solo lo que se puede abrir a mano.
- Espacio libre y Sensor de almacenamiento.
- Actualizaciones al día. En un equipo de trabajo la seguridad va antes que
  cualquier punto de rendimiento.
- Navegador ordenado: un perfil por cuenta y pocas extensiones.

## Lo que no hay que tocar

- **La sincronización de archivos** (OneDrive, Google Drive, Dropbox). Si se
  desactiva al inicio, los archivos dejan de subirse y nadie se entera hasta
  que hacen falta. En el [primer caso](../docs/caso-real-01.md) OneDrive estaba
  desactivado al inicio y las carpetas de trabajo vivían ahí.
- **El antivirus**, sea Defender o uno corporativo.
- **Los datos de Outlook y Teams.** Borrar sus cachés a mano puede obligar a
  descargar de nuevo años de correo.
- **Los "debloaters".** Quitan aplicaciones como Teams u Outlook, que en una
  oficina suelen ser justamente las que se usan.
- **Servicios de Windows y ajustes de privacidad** en equipos administrados.
  Las políticas los vuelven a poner, o algo deja de funcionar sin explicación.

## Cuando el problema no es la PC

- Si solo anda lento un sistema web, el problema suele estar en el servidor o
  en la red.
- Si solo tardan los archivos de una carpeta compartida, es la red o el equipo
  que la comparte.
- Si el monitor marca cortes en la red local, revisá el cable y el router antes
  que la PC.
