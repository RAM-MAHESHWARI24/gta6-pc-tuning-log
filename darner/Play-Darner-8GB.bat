@echo off
rem One-click Darner launcher tuned for 8 GB NVIDIA RTX laptops (Darner v2026.12.18.02+):
rem Series S + DLSS Performance + DLSS 2x Frame Gen (Streamline + MFGUnlocker) + 60 fps cap + M&K + fast boot.
setlocal
title Darner - 8 GB RTX (Series S, KBM)
set "ROOT=%~dp0"
if "%ROOT:~-1%"=="\" set "ROOT=%ROOT:~0,-1%"

rem Set your own game folder containing game_scarlett_master.exe:
if not defined DARNER_GAME_DIR set "DARNER_GAME_DIR=D:\Games\Grand Theft Auto VI\Game"
set "DARNER_STREAMLINE_DIR=%ROOT%\nvidia-sdk\Streamline\bin\x64"
set "DARNER_DLSS_PATH=%ROOT%\nvidia-sdk\Streamline\bin\x64"
set "DARNER_FSR_PATH=%ROOT%\target\release\fidelityfx"
set "DARNER_MFG_UNLOCKER=1"
set "DARNER_UPSCALER=dlss"
set "DARNER_UPSCALER_SCALE=performance"
set "DARNER_FRAME_GENERATION=2x"
set "DARNER_FRAME_RATE=60"
set "DARNER_TEXTURE_ROOM_PERCENT=70"
set "DARNER_DISPLAY_MODE=borderless"
set "DARNER_CONTROLS=mnk"
set "DARNER_PROMPTS=keys"
set "DARNER_MNK=1"
set "DARNER_MOUSE_CAPTURE=1"
set "DARNER_NATIVE_MOUSE=1"
set "DARNER_KEYBOARD_DRIVING=1"
set "DARNER_VEHICLE_AUTO_CENTER=0"
set "DARNER_SKIP_START=1"
set "DARNER_SKIP_BINK=1"

"%ROOT%\target\release\darner.exe" run "%DARNER_GAME_DIR%\game_scarlett_master.exe" --console series-s --execute %*
set "RC=%ERRORLEVEL%"
if "%RC%"=="0" exit /b 0
echo.
echo Darner exited with code %RC%.
pause
exit /b %RC%
