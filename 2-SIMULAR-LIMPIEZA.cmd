@echo off
rem Muestra que haria la limpieza, sin cambiar nada.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\limpieza-segura.ps1" -Simular
