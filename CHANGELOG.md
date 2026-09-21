# Registro de cambios

## 0.1.0 — 2026-09-21

Primera versión pública.

- **Diagnóstico** de solo lectura: hardware, discos, carga actual, programas de
  inicio, qué ocupa C:, juegos de Steam y Riot con su tamaño y último uso, y la
  configuración que afecta el rendimiento.
- **Limpieza segura** con modo simulación: punto de restauración, temporales,
  Liberador de espacio con categorías seguras y `DISM /StartComponentCleanup`.
- **Monitor de trabas**: lee los contadores de rendimiento de Windows cada
  segundo y arma un resumen con qué se saturó, cuándo y quién lo usaba.
- **Guías**: general, gamer, PC vieja, trabajo y hardware. Mitos, herramientas
  externas y el primer caso real.

Ajustes que salieron de probarlo en el primer equipo, antes de publicar:

- El monitor lee los contadores con sus nombres en inglés vía PDH. Con
  `Get-Counter` fallaba en Windows en español, y por WMI tardaba 1,4 segundos
  por muestra.
- Un ping suelto sin respuesta ya no cuenta como corte de red: hacen falta 3
  segundos seguidos. Muchos servidores ignoran algunos pings.
- Se descarta el primer valor de un proceso recién abierto, que a veces daba
  miles de por ciento.
- El monitor anota qué programa lee o escribe más en cada pico de disco.
- Los informes llevan el nombre del equipo, para no mezclarlos al usar el kit
  desde un pendrive.
