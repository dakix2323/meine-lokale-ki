@echo off
setlocal EnableExtensions

cd /d "%~dp0"

where ollama.exe >nul 2>&1

if errorlevel 1 (
    powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -Command ^
    "[System.Windows.Forms.MessageBox]::Show('Ollama wurde nicht gefunden.','Meine lokale KI')"
    exit /b 1
)

tasklist /FI "IMAGENAME eq ollama.exe" | find /I "ollama.exe" >nul

if errorlevel 1 (
    start "" /min ollama serve
    timeout /t 3 /nobreak >nul
)

powershell.exe ^
    -NoLogo ^
    -NoProfile ^
    -ExecutionPolicy Bypass ^
    -STA ^
    -File "%~dp0ai_gui.ps1"

endlocal
exit /b 0