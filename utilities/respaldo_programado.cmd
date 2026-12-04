@echo off
setlocal

set "PROYECTO=C:\laragon\www\PuntoPapel_Parte5"
set "PATH=C:\laragon\bin\mysql\mysql-8.4.3-winx64\bin;%PATH%"

if not exist "%PROYECTO%\backups" mkdir "%PROYECTO%\backups"

echo Inicio: %date% %time% >> "%PROYECTO%\backups\respaldo_programado.log"

"C:\laragon\bin\git\bin\bash.exe" "%PROYECTO%\sql\06_backup.sh" >> "%PROYECTO%\backups\respaldo_programado.log" 2>&1

set "RESULTADO=%ERRORLEVEL%"
echo Fin: %date% %time% Codigo: %RESULTADO% >> "%PROYECTO%\backups\respaldo_programado.log"

exit /b %RESULTADO%