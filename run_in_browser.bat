@echo off
chcp 65001 >nul
title IJAR+ | Browser Launcher
cd /d "%~dp0"

echo ==================================================
echo   IJAR+ | Running App in Browser
echo ==================================================
echo.

REM 1. If a pre-built web version exists, serve it directly using Python (no Flutter needed)
if exist "build\web\index.html" (
    where python >nul 2>nul
    if %errorlevel% equ 0 (
        echo [OK] Found pre-built web version in build\web
        echo [INFO] Starting local server on http://localhost:8080 ...
        echo [INFO] Keep this window open while using the app. Press Ctrl+C to stop.
        start "" "http://localhost:8080"
        python -m http.server 8080 --directory "build\web"
        goto :eof
    )
    where py >nul 2>nul
    if %errorlevel% equ 0 (
        echo [OK] Found pre-built web version in build\web
        echo [INFO] Starting local server on http://localhost:8080 ...
        echo [INFO] Keep this window open while using the app. Press Ctrl+C to stop.
        start "" "http://localhost:8080"
        py -m http.server 8080 --directory "build\web"
        goto :eof
    )
)

REM 2. Otherwise, run directly with Flutter (Chrome first, then Edge)
where flutter >nul 2>nul
if %errorlevel% equ 0 (
    echo [INFO] Flutter detected. Preparing packages...
    if not exist ".dart_tool\package_config.json" (
        call flutter pub get
    )
    echo [INFO] Launching IJAR+ in Chrome...
    call flutter run -d chrome
    if %errorlevel% neq 0 (
        echo [INFO] Chrome failed or unavailable. Trying Microsoft Edge...
        call flutter run -d edge
    )
    pause
    goto :eof
)

echo [ERROR] Could not launch IJAR+ in the browser.
echo Make sure either:
echo   1. This folder contains build\web\index.html and Python is installed, OR
echo   2. Flutter SDK is installed and added to PATH.
echo.
pause
