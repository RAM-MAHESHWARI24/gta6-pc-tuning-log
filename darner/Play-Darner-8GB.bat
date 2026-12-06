@echo off
rem One-click Darner launcher tuned for 8 GB NVIDIA RTX laptops (e.g., RTX 3070 Laptop):
rem Series S + DLSS Performance + 2x Frame Gen + 60 fps cap + 70% VRAM budget + M&K + fast boot.
setlocal
set "ROOT=%~dp0"
if "%ROOT:~-1%"=="\" set "ROOT=%ROOT:~0,-1%"

rem Set your own game folder containing game_scarlett_master.exe:
if not defined DARNER_GAME_DIR set "DARNER_GAME_DIR=D:\Games\Grand Theft Auto VI\Game"
set "DARNER_STREAMLINE_DIR=%ROOT%\nvidia-sdk\Streamline\bin\x64"
set "DARNER_FIDELITYFX_DIR=%ROOT%\target\release\fidelityfx"

powershell -NoProfile -ExecutionPolicy Bypass -File "%ROOT%\scripts\play-rig.ps1" -Exe "%DARNER_GAME_DIR%\game_scarlett_master.exe" -Darner "%ROOT%\target\release\darner.exe" -SeriesS -Dlss performance -FrameGen 2 -Fps 60 -Set "DARNER_TEXTURE_ROOM_PERCENT=70,DARNER_MNK=1,DARNER_MOUSE_CAPTURE=1,DARNER_SKIP_START=1,DARNER_SKIP_BINK=1" %*
echo.
pause
