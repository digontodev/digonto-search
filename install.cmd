@echo off
rem Digonto Search - Windows installer: double-click this file. To remove: install.cmd remove
powershell -NoProfile -ExecutionPolicy Bypass -Command "& ([scriptblock]::Create((Invoke-WebRequest -UseBasicParsing https://github.com/digontodev/digonto-search/releases/latest/download/install.ps1).Content)) %1"
echo.
pause
