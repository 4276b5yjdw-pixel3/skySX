@echo off
rem Vice-Tay en Series X : precharge les shaders et les pipelines, puis lance le jeu.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Lancer-SeriesS.ps1" -Console series-x %*
if errorlevel 1 pause
