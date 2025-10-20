@echo off
setlocal EnableDelayedExpansion
title ScreenShareTool - pngu
chcp 65001 >nul
mode con:cols=80 lines=28 >nul

rem --- Abilita Virtual Terminal (ANSI colors) per la sessione utente ---
reg query "HKCU\Console" /v VirtualTerminalLevel >nul 2>&1 || reg add "HKCU\Console" /v VirtualTerminalLevel /t REG_DWORD /d 1 /f >nul 2>&1

:START
@echo off
color f0
cls
echo.
echo.
echo.
echo.
echo.
echo.
echo.
echo.
echo.
timeout /t 0 >nul
echo                    █                       
timeout /t 0 >nul
echo                   █▀                       * Controlla servizi
timeout /t 0 >nul
echo                 ▄██                        * Impostazioni sicurezza
timeout /t 0 >nul
echo                ██████                      * Scarica utility
timeout /t 0 >nul
echo                   ██▀                      
timeout /t 0 >nul
echo                  █▀                        * Esci
timeout /t 0 >nul
echo                 █▀                        
echo.
choice /c 1234 /n /m "Seleziona un'opzione: " >nul
if errorlevel 4 goto EXIT
if errorlevel 3 goto DOWNLOADS
if errorlevel 2 goto OPEN_SECURITY
if errorlevel 1 goto CHECK_SERVICES
goto START

:CHECK_SERVICES
@echo off
cls
echo ===============================
echo   Controllo stato dei servizi...
echo ===============================
echo.
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$services = 'PcaSvc','CDPSvc','DPS','SSDPSRV','UmRdpService','DiagTrack','SysMain','EventLog','RemoteRegistry','Appinfo','BFE';" ^
  "foreach ($s in $services) {" ^
  "  $svc = Get-Service -Name $s -ErrorAction SilentlyContinue;" ^
  "  if ($svc) {" ^
  "    if ($svc.Status -eq 'Stopped') { Write-Host $svc.Name ': ' $svc.Status -ForegroundColor Red }" ^
  "    else { Write-Host $svc.Name ': ' $svc.Status -ForegroundColor Black }" ^
  "  }" ^
  "};" ^
  "$bam = Get-Service -Name BAM -ErrorAction SilentlyContinue;" ^
  "if ($bam) {" ^
  "  if ($bam.Status -eq 'Stopped') { Write-Host 'BAM status: ' $bam.Status -ForegroundColor Red }" ^
  "  else { Write-Host 'BAM status: ' $bam.Status -ForegroundColor Black }" ^
  "};" ^
  "Write-Host ''; Write-Host 'OS InstallDate: ' (Get-CimInstance Win32_OperatingSystem).InstallDate;" ^
  "Write-Host 'LastBootUpTime: ' (Get-CimInstance Win32_OperatingSystem).LastBootUpTime;"
echo.
pause
goto START

:OPEN_SECURITY
@echo off
cls
echo ===============================
echo   Apertura impostazioni di sicurezza...
echo ===============================
echo.
start "" "ms-settings:windowsdefender" 2>nul
timeout /t 1 >nul
goto START

:DOWNLOADS
@echo off
cls
echo ===============================
echo   Scaricamento di tutte le app...
echo ===============================
echo.

set "DestFolder=%USERPROFILE%\Desktop\ScreenShare"
if not exist "%DestFolder%" mkdir "%DestFolder%"

call :PSDownload "https://www.voidtools.com/Everything-1.4.1.1026.x86-Setup.exe" "%DestFolder%\Everything.exe"
call :PSDownload "https://github.com/spokwn/JournalTrace/releases/download/1.2/JournalTrace.exe" "%DestFolder%\JournalTrace.exe"
call :PSDownload "https://github.com/winsiderss/si-builds/releases/download/3.2.25289.2438/systeminformer-build-canary-setup.exe" "%DestFolder%\SystemInformer.exe"
call :PSDownload "https://www.nirsoft.net/utils/previousfilesrecovery.zip" "%DestFolder%\PreviousFilesRecovery.zip"

echo.
echo Download completati
echo Cartella: %DestFolder%
echo.
pause
goto START

:PSDownload
@echo off
set "url=%~1"
set "out=%~2"
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "try { Invoke-WebRequest -Uri '%url%' -OutFile '%out%' -UseBasicParsing -ErrorAction Stop; Write-Host 'Saved: %out%'; exit 0 }" ^
  "catch { Write-Host 'Download failed: %url%'; exit 1 }" >nul 2>&1

if exist "%out%" ( 
  echo %~nx2 scaricato con successo.
) else (
  echo Errore nel download di %url%.
)
goto :eof

:EXIT
@echo off
echo Uscita...
popd 2>nul
exit /b 0
