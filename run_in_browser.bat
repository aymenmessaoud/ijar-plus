@echo off
title IJAR Plus - Browser Preview
cd /d "%~dp0"

echo ==================================================
echo   IJAR+ - Running App in Browser (Phone/Tablet)
echo ==================================================
echo.

REM Ensure preview.html exists in build\web when using pre-built web files
if exist "build\web\index.html" (
    if not exist "build\web\preview.html" (
        if exist "web\preview.html" (
            copy /Y "web\preview.html" "build\web\preview.html" >nul
        )
    )

    set "PY_CMD="
    py --version >nul 2>nul
    if %errorlevel% equ 0 set "PY_CMD=py"
    if not defined PY_CMD (
        python --version >nul 2>nul
        if %errorlevel% equ 0 set "PY_CMD=python"
    )

    if defined PY_CMD (
        set "URL=http://localhost:8080/preview.html"
        if not exist "build\web\preview.html" set "URL=http://localhost:8080/index.html"

        echo [OK] Pre-built web version found in build\web
        echo [INFO] Starting local server on http://localhost:8080 ...
        echo [INFO] Keep this window open during the demo. Press Ctrl+C to stop.
        echo.

        REM Open browser after 2 seconds so the server is ready first
        start "" /min cmd /c "timeout /t 2 /nobreak >nul & start "" "%URL%""

        %PY_CMD% -m http.server 8080 --directory "build\web"
        goto :eof
    )
)

REM Fallback: run with Flutter directly if pre-built bundle or Python is missing
where flutter >nul 2>nul
if %errorlevel% equ 0 (
    echo [INFO] Launching IJAR+ via Flutter Web...
    if not exist ".dart_tool\package_config.json" (
        call flutter pub get
    )
    call flutter run -d chrome --web-browser-flag="--window-size=430,860"
    if %errorlevel% neq 0 (
        echo [INFO] Trying Microsoft Edge...
        call flutter run -d edge --web-browser-flag="--window-size=430,860"
    )
    pause
    goto :eof
)

echo [ERROR] Could not launch IJAR+ in the browser.
echo Make sure either:
echo   1. build\web\index.html exists and Python is installed, OR
echo   2. Flutter SDK is installed and added to PATH.
echo.
pause
