@echo off
rem Basurín - versión de consola (la de la entrega original)
chcp 65001 >nul
cd /d "%~dp0"
set "SWIPL=C:\Program Files\swipl\bin\swipl.exe"
where swipl >nul 2>nul && set "SWIPL=swipl"
"%SWIPL%" -g basurin_cli -t halt prolog\main.pl
pause
