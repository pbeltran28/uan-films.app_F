@echo off
REM Script para extraer la base de datos de UanFilms
REM UanFilms App - Database Backup Tool

echo =========================================
echo   EXTRAER BASE DE DATOS - UanFilms
echo =========================================
echo.

REM Verificar ADB
where adb >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] ADB no encontrado
    echo.
    echo Asegurate de que Android Studio este instalado
    echo.
    pause
    exit /b 1
)

echo [OK] ADB encontrado
echo.

REM Verificar dispositivos
echo Verificando dispositivos conectados...
adb devices | findstr "device" >nul
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] No hay dispositivos conectados
    echo.
    echo Soluciones:
    echo 1. Conecta un dispositivo Android
    echo 2. Inicia un emulador
    echo.
    pause
    exit /b 1
)

echo [OK] Dispositivo conectado
echo.

REM Crear carpeta de backups
if not exist "backups" mkdir backups

REM Extraer base de datos
echo Extrayendo base de datos...
echo.

set timestamp=%date:~-4%%date:~3,2%%date:~0,2%_%time:~0,2%%time:~3,2%%time:~6,2%
set timestamp=%timestamp: =0%
set outputFile=backups\uanfilms_%timestamp%.db

adb pull /data/data/com.example.uanfilmsf/databases/uanfilms.db %outputFile%

if %ERRORLEVEL% EQ 0 (
    echo.
    echo =========================================
    echo   EXITO - Base de datos extraida!
    echo =========================================
    echo.
    echo Archivo guardado: %outputFile%
    echo.
    echo Como ver la base de datos:
    echo.
    echo 1. DB Browser for SQLite
    echo    https://sqlitebrowser.org/
    echo.
    echo 2. SQLiteStudio
    echo    https://sqlitestudio.pl/
    echo.
    echo 3. Online
    echo    https://sqliteonline.com/
    echo.
) else (
    echo.
    echo [ERROR] No se pudo extraer la base de datos
    echo.
    echo Posibles causas:
    echo 1. La app no esta instalada
    echo 2. La base de datos no existe aun
    echo 3. Problemas de permisos
    echo.
)

echo =========================================
echo.
pause

