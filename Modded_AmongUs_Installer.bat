@echo off
setlocal ENABLEDELAYEDEXPANSION
title TOH Mod Installer (Epic/Steam Unified)

echo Which version do you want to install?
echo 1. Epic
echo 2. Steam
set /p CHOICE="Enter 1 or 2: "

if "%CHOICE%"=="1" (
    set "ZIP_URL=https://github.com/EnhancedNetwork/TownofHost-Enhanced/releases/download/v2.4.0b3/TOH-Enhanced-EpicMsStore-2.4.0Beta3.zip"
    set "DEFAULT_GAME_DIR=C:\Program Files\Epic Games\AmongUs"
) else if "%CHOICE%"=="2" (
    set "ZIP_URL=https://github.com/EnhancedNetwork/TownofHost-Enhanced/releases/download/v2.4.0b3/TOH-Enhanced-SteamItchio-2.4.0Beta3.zip"
    set "DEFAULT_GAME_DIR=C:\Program Files (x86)\Steam\steamapps\common\Among Us"
) else (
    echo [ERROR] Invalid choice
    pause
    exit /b
)

echo Default game path: %DEFAULT_GAME_DIR%
set /p USE_DEFAULT="Use default game path? (Y/N): "

if /I "%USE_DEFAULT%"=="Y" (
    set "GAME_DIR=%DEFAULT_GAME_DIR%"
) else (
    set /p GAME_DIR="Enter your Among Us folder path: "
)

if not exist "%GAME_DIR%" (
    echo [ERROR] Folder not found: %GAME_DIR%
    pause
    exit /b
)

echo %GAME_DIR% | clip

set "SCRIPT_DIR=%~dp0"
set "ZIP_PATH=%SCRIPT_DIR%TOH.zip"

echo Downloading ZIP...
bitsadmin /transfer downloadjob /download /priority normal "%ZIP_URL%" "%ZIP_PATH%"
if errorlevel 1 (
    echo [ERROR] Download failed
    pause
    exit /b
)

set "TEMP_EXTRACT=%SCRIPT_DIR%TOH_EXTRACTED"
if exist "%TEMP_EXTRACT%" rd /s /q "%TEMP_EXTRACT%"
mkdir "%TEMP_EXTRACT%"

echo Extracting ZIP...
tar -xf "%ZIP_PATH%" -C "%TEMP_EXTRACT%"
if errorlevel 1 (
    echo [ERROR] Extraction failed.
    pause
    exit /b
)

set "SOURCE_DIR="
for /d %%D in ("%TEMP_EXTRACT%\*") do (
    if exist "%%D\.doorstop_version" (
        set "SOURCE_DIR=%%D"
        goto foundsource
    )
)
:foundsource
if not defined SOURCE_DIR set "SOURCE_DIR=%TEMP_EXTRACT%"

echo Source folder: %SOURCE_DIR%
echo Destination folder: %GAME_DIR%
echo.

set "ITEMS=.doorstop_version changelog.txt doorstop_config.ini steam_appid.txt winhttp.dll dotnet BepInEx"

for %%I in (%ITEMS%) do (
    if exist "%SOURCE_DIR%\%%I" (
        echo Moving %%I ...
        if exist "%SOURCE_DIR%\%%I\" (
            xcopy "%SOURCE_DIR%\%%I" "%GAME_DIR%\%%I" /E /Y /I /H /R
            rd /s /q "%SOURCE_DIR%\%%I"
        ) else (
            move /Y "%SOURCE_DIR%\%%I" "%GAME_DIR%\" 
        )
    ) else (
        echo [!] %%I not found
    )
)

echo Cleaning up extracted folder and ZIP...
rd /s /q "%TEMP_EXTRACT%"
del /f /q "%ZIP_PATH%"

echo.
echo ✅ Done! All files and folders moved to Among Us folder.
pause
endlocal
exit /b
