@echo off
setlocal enabledelayedexpansion

echo.
echo =========================================
echo   Denoise Video - One-Click Installer
echo =========================================
echo.

set step=1
set total=4

:: --- Step 1: Check for winget ---
echo.
echo [%step%/%total%] Checking for winget (Windows package manager)...
echo -----------------------------------------
set /a step+=1

where winget >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: winget not found.
    echo winget comes with Windows 10/11. Please install "App Installer" from the Microsoft Store.
    echo https://aka.ms/getwinget
    pause
    exit /b 1
)
echo OK: winget is available.

:: --- Step 2: ffmpeg ---
echo.
echo [%step%/%total%] Installing ffmpeg (audio/video toolkit)...
echo -----------------------------------------
set /a step+=1

where ffmpeg >nul 2>&1
if %errorlevel% equ 0 (
    echo OK: ffmpeg already installed.
) else (
    echo Installing ffmpeg...
    winget install --id Gyan.FFmpeg -e --accept-source-agreements --accept-package-agreements
    echo OK: ffmpeg installed. You may need to restart this window.
)

:: --- Step 3: uv + DeepFilterNet ---
echo.
echo [%step%/%total%] Installing DeepFilterNet3 (AI noise removal)...
echo -----------------------------------------
set /a step+=1

where uv >nul 2>&1
if %errorlevel% equ 0 (
    echo OK: uv already installed.
) else (
    echo Installing uv (Python tool manager)...
    powershell -ExecutionPolicy ByPass -NoProfile -Command "irm https://astral.sh/uv/install.ps1 | iex"
    set "PATH=%USERPROFILE%\.local\bin;%PATH%"
    echo OK: uv installed.
)

where deepFilter >nul 2>&1
if %errorlevel% equ 0 (
    echo OK: DeepFilterNet already installed.
) else (
    echo Installing DeepFilterNet3 (this may take a few minutes)...
    uv tool install deepfilternet --python 3.11 --with "torch==2.1.2" --with "torchaudio==2.1.2" --with soundfile
    echo OK: DeepFilterNet3 installed.
)

:: --- Step 4: Install the script ---
echo.
echo [%step%/%total%] Installing the denoise-video command...
echo -----------------------------------------
set /a step+=1

set "INSTALL_DIR=%USERPROFILE%\.local\bin"
if not exist "%INSTALL_DIR%" mkdir "%INSTALL_DIR%"

copy /Y "%~dp0denoise-video" "%INSTALL_DIR%\denoise-video" >nul
copy /Y "%~dp0denoise-video.bat" "%INSTALL_DIR%\denoise-video.bat" >nul 2>&1

:: Add to user PATH if not already there
echo %PATH% | findstr /I /C:"%INSTALL_DIR%" >nul 2>&1
if %errorlevel% neq 0 (
    echo Adding %INSTALL_DIR% to your PATH...
    setx PATH "%INSTALL_DIR%;%PATH%" >nul 2>&1
    echo Done. You will need to restart this window for the PATH change to take effect.
)

echo OK: denoise-video installed to %INSTALL_DIR%

echo.
echo =========================================
echo   All done! Setup complete.
echo =========================================
echo.
echo HOW TO USE:
echo.
echo   1. Open Command Prompt or PowerShell
echo   2. Type:  denoise-video C:\Users\you\Downloads\recording.mp4
echo.
echo   Tip: You can drag a file from Explorer into the
echo   terminal window to paste its path automatically.
echo.
echo   Your cleaned video will appear in a "cleaned" folder
echo   next to the original.
echo.
echo If "denoise-video" is not found, close and reopen your terminal.
echo.
pause
