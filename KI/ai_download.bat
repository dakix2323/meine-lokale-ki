@echo off
setlocal EnableExtensions

title Meine lokale KI - Ersteinrichtung

cd /d "%~dp0"

echo.
echo ==========================================
echo       Meine lokale KI - Einrichtung
echo ==========================================
echo.

where powershell.exe >nul 2>&1

if errorlevel 1 (
    echo PowerShell wurde auf diesem PC nicht gefunden.
    pause
    exit /b 1
)

where ollama.exe >nul 2>&1

if errorlevel 1 (
    echo Ollama wurde nicht gefunden.
    echo.
    echo Bitte installiere Ollama auf diesem PC.
    echo Danach startest du diese Datei erneut.
    echo.
    pause
    exit /b 1
)

echo Ollama wurde gefunden.
echo.

echo Starte Ollama im Hintergrund...
start "" /min ollama serve

timeout /t 3 /nobreak >nul

echo.
echo Pruefe das Modell llama3.2...
echo.

ollama list | findstr /i "llama3.2" >nul

if errorlevel 1 (
    echo.
    echo Das Modell llama3.2 wird jetzt heruntergeladen.
    echo Das kann je nach Internetverbindung dauern.
    echo.

    ollama pull llama3.2

    if errorlevel 1 (
        echo.
        echo Das Modell konnte nicht heruntergeladen werden.
        pause
        exit /b 1
    )
)
else (
    echo Das Modell llama3.2 ist bereits installiert.
)

if not exist "%~dp0version.txt" (
    echo 0.1 > "%~dp0version.txt"
)

echo.
echo Einrichtung abgeschlossen.
echo Die KI wird jetzt gestartet.
echo.

timeout /t 2 /nobreak >nul

call "%~dp0ai.bat"

endlocal
