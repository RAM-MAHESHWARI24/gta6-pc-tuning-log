@echo off
rem Double-click to run Series S 1080p + DLSS + AMD FSR 3.1 2x Frame Generation (tuned for 8 GB VRAM).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Play-1080p.ps1" -FrameGen
if errorlevel 1 pause
