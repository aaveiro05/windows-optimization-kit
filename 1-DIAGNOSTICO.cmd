@echo off
rem Foto del estado de la PC. Solo lee, no cambia nada.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\diagnostico.ps1"
