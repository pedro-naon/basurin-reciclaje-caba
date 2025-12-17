@echo off
rem Basurín - inicia el servidor web y abre el navegador en http://localhost:3050
chcp 65001 >nul
cd /d "%~dp0"
set "SWIPL=C:\Program Files\swipl\bin\swipl.exe"
where swipl >nul 2>nul && set "SWIPL=swipl"
if /i not "%SWIPL%"=="swipl" if not exist "%SWIPL%" (
  echo No se encontro SWI-Prolog. Descargalo de https://www.swi-prolog.org/download/stable
  pause
  exit /b 1
)
"%SWIPL%" -g iniciar_web prolog\main.pl
pause
