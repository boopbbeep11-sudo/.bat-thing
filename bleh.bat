
@echo off
setlocal EnableExtensions
title SteamVR Render Model Changer
color 0B

set "M=C:\Program Files (x86)\Steam\steamapps\common\SteamVR\resources\rendermodels"
set "V=%M%\vr_controller_vive_1_5"
set "W=C:\Program Files (x86)\Steam\steamapps\common\Oasis Driver for Windows Mixed Reality\resources\rendermodels"
set "O=C:\Program Files (x86)\Steam\steamapps\common\SteamVR\drivers\oculus\resources\icons"
set "H=C:\Program Files (x86)\Steam\steamapps\common\SteamVR\drivers\htc\resources\icons"
set "B=%~dp0Backups"

:MENU
cls
echo ==========================================
echo       STEAMVR RENDER MODEL CHANGER
echo ==========================================
echo.
echo  1. Replace Rift with Vive
echo  2. Replace Quest 2 with Vive
echo  3. Replace Quest with Vive
echo  4. Replace Oculus Icons with Vive Pro
echo  5. Restore All Defaults
echo  6. Exit
echo  7. Replace Oculus Controllers with Reverb G2
echo.
set /p "C=Select an option: "

if "%C%"=="1" (
    set "L=oculus_rifts_controller_left"
    set "R=oculus_rifts_controller_right"
    set "SL=%V%"
    set "SR=%V%"
    goto INSTALL
)

if "%C%"=="2" (
    set "L=oculus_quest2_controller_left"
    set "R=oculus_quest2_controller_right"
    set "SL=%V%"
    set "SR=%V%"
    goto INSTALL
)

if "%C%"=="3" (
    set "L=oculus_quest_controller_left"
    set "R=oculus_quest_controller_right"
    set "SL=%V%"
    set "SR=%V%"
    goto INSTALL
)

if "%C%"=="4" goto ICONS
if "%C%"=="5" goto RESTORE
if "%C%"=="6" exit /b

if "%C%"=="7" (
    set "L=oculus_rifts_controller_left"
    set "R=oculus_rifts_controller_right"
    set "SL=%W%\controller_1642_1118_1"
    set "SR=%W%\controller_1642_1118_2"
    goto INSTALL
)

goto MENU

:INSTALL
if not exist "%SL%\" (
    echo.
    echo Left controller source folder not found!
    pause
    goto MENU
)

if not exist "%SR%\" (
    echo.
    echo Right controller source folder not found!
    pause
    goto MENU
)

if not exist "%M%\%L%\" (
    echo.
    echo Left Oculus controller folder not found!
    pause
    goto MENU
)

if not exist "%M%\%R%\" (
    echo.
    echo Right Oculus controller folder not found!
    pause
    goto MENU
)

echo.
choice /c YN /m "Replace both controller models?"

if errorlevel 2 goto MENU

if not exist "%B%\" mkdir "%B%"

if not exist "%B%\%L%\" (
    robocopy "%M%\%L%" "%B%\%L%" /E >nul
    if errorlevel 8 goto BACKUP_ERROR
)

if not exist "%B%\%R%\" (
    robocopy "%M%\%R%" "%B%\%R%" /E >nul
    if errorlevel 8 goto BACKUP_ERROR
)

rmdir /s /q "%M%\%L%"
rmdir /s /q "%M%\%R%"

robocopy "%SL%" "%M%\%L%" /E >nul
if errorlevel 8 goto COPY_ERROR

robocopy "%SR%" "%M%\%R%" /E >nul
if errorlevel 8 goto COPY_ERROR

for %%F in ("%M%\%L%\*.json") do (
    if exist "%%~fF" ren "%%~fF" "%L%.json"
)

for %%F in ("%M%\%R%\*.json") do (
    if exist "%%~fF" ren "%%~fF" "%R%.json"
)

echo.
echo Controllers installed!
echo Restart SteamVR to see the changes.
pause
goto MENU

:BACKUP_ERROR
echo.
echo Backup failed. Original folders have not been deleted.
pause
goto MENU

:COPY_ERROR
echo.
echo Copy failed. Use Restore All Defaults to recover your backups.
pause
goto MENU

:ICONS
if not exist "%O%\" goto MENU
if not exist "%H%\" goto MENU

choice /c YN /m "Replace Oculus headset and controller icons with Vive Pro icons?"

if errorlevel 2 goto MENU

powershell -NoProfile -ExecutionPolicy Bypass -Command "$src='%H%'; $dst='%O%'; $bak='%B%\oculus_icons'; $files=Get-ChildItem -LiteralPath $dst -File | Where-Object { $_.Extension -in '.png','.gif' -and $_.Name -match '(_headset_|_(left|right)_controller_)' }; if (!(Test-Path -LiteralPath $bak)) { New-Item -ItemType Directory -Path $bak -Force | Out-Null; $files | Copy-Item -Destination $bak }; $copied=0; $skipped=0; foreach ($f in $files) { if ($f.Name -match '^.*_headset_(.+)$') { $s=$Matches[1]; $s=$s -replace '^alert_searching','searching_alert'; $name='vivepro_status_'+$s } elseif ($f.Name -match '^.*_(left|right)_controller_(.+)$') { $name='controller_status_'+$Matches[2] } else { continue }; $p=Join-Path $src $name; if (Test-Path -LiteralPath $p) { Copy-Item -LiteralPath $p -Destination $f.FullName -Force; $copied++ } else { $skipped++ } }; Write-Host ''; Write-Host \"Replaced $copied icons. $skipped unmatched icons left unchanged.\""

echo.
echo Icon replacement finished.
pause
goto MENU

:RESTORE
choice /c YN /m "Restore all original controllers and icons?"

if errorlevel 2 goto MENU

for %%D in (
    oculus_rifts_controller_left
    oculus_rifts_controller_right
    oculus_quest2_controller_left
    oculus_quest2_controller_right
    oculus_quest_controller_left
    oculus_quest_controller_right
) do (
    if exist "%B%\%%D\" (
        rmdir /s /q "%M%\%%D"
        robocopy "%B%\%%D" "%M%\%%D" /E >nul
    )
)

if exist "%B%\oculus_icons\" (
    robocopy "%B%\oculus_icons" "%O%" /E >nul
)

echo.
echo Original controllers and icons restored!
echo Restart SteamVR to see the changes.
pause
goto MENU
