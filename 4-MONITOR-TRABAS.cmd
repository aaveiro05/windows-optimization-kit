@echo off
rem Mide que se satura (CPU, placa de video, RAM, discos, red) mientras jugas. Solo lee.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\monitor-trabas.ps1"
