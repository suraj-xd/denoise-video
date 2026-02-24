@echo off
setlocal enabledelayedexpansion

if "%~1"=="" (
    echo Usage: denoise-video ^<video-file^> [video-file ...]
    echo   Removes background noise (fan, hiss, etc.^) from video audio using DeepFilterNet3 AI.
    echo   Cleaned files are saved in a "cleaned" subfolder next to the originals.
    exit /b 1
)

where ffmpeg >nul 2>&1 || (echo Error: ffmpeg not found. Run setup.bat to install. & exit /b 1)
where deepFilter >nul 2>&1 || (echo Error: deepFilter not found. Run setup.bat to install. & exit /b 1)

:loop
if "%~1"=="" goto done

set "input=%~1"
if not exist "%input%" (
    echo Skipping: %input% (not found^)
    shift
    goto loop
)

set "dir=%~dp1"
set "base=%~nx1"
set "outdir=%dir%cleaned"
if not exist "%outdir%" mkdir "%outdir%"

set "tmpwav=%TEMP%\denoise_%RANDOM%.wav"

echo Processing: %base%

ffmpeg -i "%input%" -vn -ar 48000 -ac 1 -acodec pcm_s16le "%tmpwav%" -y 2>nul

deepFilter "%tmpwav%" -o "%TEMP%\" 2>&1 | findstr /I "Enhanced Error"

set "cleaned=%tmpwav:~0,-4%_DeepFilterNet3.wav"
if not exist "%cleaned%" (
    echo Error: DeepFilterNet failed for %base%
    shift
    goto loop
)

ffmpeg -i "%input%" -i "%cleaned%" -c:v copy -map 0:v:0 -map 1:a:0 -c:a aac -b:a 192k -shortest "%outdir%\%base%" -y 2>nul

del /f /q "%tmpwav%" 2>nul
del /f /q "%cleaned%" 2>nul

echo Done: %outdir%\%base%

shift
goto loop

:done
echo All files processed.
