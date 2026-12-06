@echo off
rem Double-click to run Series S 1080p + DLSS without Frame Generation (tuned for 8 GB VRAM).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Play-1080p.ps1"
if errorlevel 1 pause
