# Script PowerShell para extraer la base de datos de UanFilms
# UanFilms App - Database Backup Tool

Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "  EXTRAER BASE DE DATOS - UanFilms" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""

# Verificar que ADB esté disponible
Write-Host "Verificando ADB..." -ForegroundColor Yellow
$adbPath = Get-Command adb -ErrorAction SilentlyContinue

if (-not $adbPath) {
    Write-Host "[ERROR] ADB no encontrado." -ForegroundColor Red
    Write-Host ""
    Write-Host "Soluciones:" -ForegroundColor Yellow
    Write-Host "1. Asegurate de que Android Studio este instalado" -ForegroundColor White
    Write-Host "2. Agrega ADB al PATH del sistema" -ForegroundColor White
    Write-Host "   Ruta tipica: C:\Users\TU_USUARIO\AppData\Local\Android\Sdk\platform-tools" -ForegroundColor Gray
    Write-Host ""
    pause
    exit 1
}

Write-Host "[OK] ADB encontrado: $($adbPath.Source)" -ForegroundColor Green
Write-Host ""

# Verificar dispositivos conectados
Write-Host "Verificando dispositivos conectados..." -ForegroundColor Yellow
$devicesOutput = adb devices 2>&1 | Out-String

if ($devicesOutput -match "device$") {
    $deviceLines = $devicesOutput -split "`n" | Where-Object { $_ -match "device$" }
    Write-Host "[OK] Dispositivo(s) conectado(s):" -ForegroundColor Green
    foreach ($line in $deviceLines) {
        Write-Host "  - $line" -ForegroundColor Cyan
    }
} else {
    Write-Host "[ERROR] No hay dispositivos conectados" -ForegroundColor Red
    Write-Host ""
    Write-Host "Soluciones:" -ForegroundColor Yellow
    Write-Host "1. Conecta un dispositivo Android via USB" -ForegroundColor White
    Write-Host "2. Inicia un emulador desde Android Studio" -ForegroundColor White
    Write-Host "3. Habilita 'Depuracion USB' en tu dispositivo" -ForegroundColor White
    Write-Host ""
    Write-Host "Para verificar: adb devices" -ForegroundColor Gray
    Write-Host ""
    pause
    exit 1
}

Write-Host ""

# Verificar que la app esté instalada
Write-Host "Verificando que la app este instalada..." -ForegroundColor Yellow
$packages = adb shell pm list packages | Out-String

if ($packages -match "com.example.uanfilmsf") {
    Write-Host "[OK] App UanFilms encontrada" -ForegroundColor Green
} else {
    Write-Host "[ADVERTENCIA] La app no parece estar instalada" -ForegroundColor Yellow
    Write-Host "Intentando extraer de todos modos..." -ForegroundColor Gray
}

Write-Host ""

# Crear carpeta de backups si no existe
$backupDir = "backups"
if (-not (Test-Path $backupDir)) {
    New-Item -ItemType Directory -Path $backupDir | Out-Null
    Write-Host "[OK] Carpeta 'backups' creada" -ForegroundColor Green
}

# Extraer base de datos
Write-Host "Extrayendo base de datos..." -ForegroundColor Yellow
Write-Host ""

$timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
$outputFile = Join-Path $backupDir "uanfilms_$timestamp.db"

# Intentar extraer
$pullResult = adb pull /data/data/com.example.uanfilmsf/databases/uanfilms.db $outputFile 2>&1

if ($LASTEXITCODE -eq 0 -and (Test-Path $outputFile)) {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "  EXITO - Base de datos extraida!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    
    # Información del archivo
    $fileInfo = Get-Item $outputFile
    $fileSizeKB = [math]::Round($fileInfo.Length / 1KB, 2)
    
    Write-Host "Archivo guardado como:" -ForegroundColor Cyan
    Write-Host "  $outputFile" -ForegroundColor White
    Write-Host ""
    Write-Host "Tamaño: $fileSizeKB KB" -ForegroundColor Gray
    Write-Host "Fecha: $($fileInfo.LastWriteTime)" -ForegroundColor Gray
    Write-Host ""
    
    # Consultar datos básicos
    Write-Host "Consultando informacion basica..." -ForegroundColor Yellow
    
    # Verificar si sqlite3 está disponible
    $sqlite3Path = Get-Command sqlite3 -ErrorAction SilentlyContinue
    
    if ($sqlite3Path) {
        Write-Host ""
        Write-Host "Estadisticas de la base de datos:" -ForegroundColor Cyan
        Write-Host ""
        
        # Contar usuarios
        $userCount = & sqlite3 $outputFile "SELECT COUNT(*) FROM users WHERE is_deleted = 0;" 2>$null
        if ($userCount) {
            Write-Host "  Usuarios registrados: $userCount" -ForegroundColor White
        }
        
        # Listar usuarios (sin contraseñas)
        $users = & sqlite3 $outputFile "SELECT id, email, full_name, auth_provider FROM users WHERE is_deleted = 0;" 2>$null
        if ($users) {
            Write-Host ""
            Write-Host "  Lista de usuarios:" -ForegroundColor White
            $users -split "`n" | ForEach-Object {
                if ($_ -match "(\d+)\|([^|]+)\|([^|]+)\|([^|]+)") {
                    $id = $matches[1]
                    $email = $matches[2]
                    $name = $matches[3]
                    $provider = $matches[4]
                    Write-Host "    [$id] $name ($email) - $provider" -ForegroundColor Gray
                }
            }
        }
    }
    
    Write-Host ""
    Write-Host "Como ver la base de datos:" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Opcion 1 - DB Browser for SQLite (Recomendado):" -ForegroundColor Cyan
    Write-Host "  1. Descarga desde: https://sqlitebrowser.org/" -ForegroundColor White
    Write-Host "  2. Abre el archivo: $outputFile" -ForegroundColor White
    Write-Host ""
    Write-Host "Opcion 2 - SQLiteStudio:" -ForegroundColor Cyan
    Write-Host "  1. Descarga desde: https://sqlitestudio.pl/" -ForegroundColor White
    Write-Host "  2. Abre el archivo: $outputFile" -ForegroundColor White
    Write-Host ""
    Write-Host "Opcion 3 - Online (sin instalar nada):" -ForegroundColor Cyan
    Write-Host "  1. Ve a: https://sqliteonline.com/" -ForegroundColor White
    Write-Host "  2. Sube el archivo: $outputFile" -ForegroundColor White
    Write-Host ""
    Write-Host "Opcion 4 - Linea de comandos (si tienes sqlite3):" -ForegroundColor Cyan
    Write-Host "  sqlite3 $outputFile" -ForegroundColor White
    Write-Host "  SELECT * FROM users;" -ForegroundColor Gray
    Write-Host ""
    
} else {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Red
    Write-Host "  ERROR al extraer la base de datos" -ForegroundColor Red
    Write-Host "========================================" -ForegroundColor Red
    Write-Host ""
    
    Write-Host "Posibles causas:" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "1. La app no esta instalada" -ForegroundColor White
    Write-Host "   Solucion: Ejecuta 'flutter run' para instalarla" -ForegroundColor Gray
    Write-Host ""
    Write-Host "2. La base de datos aun no existe" -ForegroundColor White
    Write-Host "   Solucion: Abre la app y registra al menos un usuario" -ForegroundColor Gray
    Write-Host ""
    Write-Host "3. Problemas de permisos (solo dispositivos reales)" -ForegroundColor White
    Write-Host "   Solucion: Usa un emulador en su lugar" -ForegroundColor Gray
    Write-Host ""
    Write-Host "4. El dispositivo no esta autorizado" -ForegroundColor White
    Write-Host "   Solucion: Verifica el mensaje de autorizacion en tu dispositivo" -ForegroundColor Gray
    Write-Host ""
    
    Write-Host "Detalles del error:" -ForegroundColor Yellow
    Write-Host $pullResult -ForegroundColor Gray
    Write-Host ""
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
pause

