@echo off
set /p site=Please enter the path of a directory:
cd /d "%site%"

echo Current directory:
cd

echo Launch the ip---"127.0.0.1:8080"

start "" python -m http.server 8080 --bind 127.0.0.1

timeout /t 1 /nobreak >nul
start "" "http://127.0.0.1:8080/"
