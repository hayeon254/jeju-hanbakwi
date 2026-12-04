@echo off
rem 켜 둔 서버와 웹을 끕니다.
chcp 65001 >nul
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\local.ps1" stop
