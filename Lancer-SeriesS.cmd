@echo off
rem Vice-Tay en Series S : precharge les shaders et les pipelines, puis lance le jeu.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Lancer-SeriesS.ps1" %*
if errorlevel 1 pause
