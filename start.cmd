@echo off
rem 서버(8000)와 웹(3000)을 켭니다. 두 번 눌러도 됩니다.
chcp 65001 >nul
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\local.ps1" start
