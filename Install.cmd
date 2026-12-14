@echo off
rem Double-click to install Ebook Reader (with a desktop shortcut). Windows will ask for admin rights.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" -Desktop
