@echo off
cd /d "%~dp0"
python watch.py >> watch.log 2>&1
