@echo off
rem Libera espacio en C: sin tocar archivos personales. Pide administrador.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\limpieza-segura.ps1"
