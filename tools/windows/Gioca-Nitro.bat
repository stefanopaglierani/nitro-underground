@echo off
title Nitro-Racers
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0gioca-nitro.ps1"
if errorlevel 1 (
  echo.
  echo Something went wrong: copy the message above and send it to Claude.
  pause
) else (
  timeout /t 5
)
