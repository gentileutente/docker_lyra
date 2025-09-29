@echo off
REM Script to run Lyra Docker container on Windows

echo 🚀 Starting Lyra Docker container...

REM Check if the image exists
docker images lyra:latest >nul 2>&1
if errorlevel 1 (
    echo ❌ Lyra Docker image not found. Please run setup.bat first.
    pause
    exit /b 1
)

REM Start the container with GPU support
docker-compose up -d

echo ✅ Lyra container is now running!
echo.
echo To enter the container, run:
echo   docker-compose exec lyra /bin/bash
echo.
echo Or automatically enter now? (Y/N)
choice /c YN /n /m "Enter container now? [Y/N]: "
if errorlevel 2 goto :skip_enter
if errorlevel 1 goto :enter_container

:enter_container
echo.
echo Entering Lyra container...
docker-compose exec lyra /bin/bash
goto :end

:skip_enter
echo.
echo To stop the container later, run:
echo   docker-compose down
echo.
echo Container logs:
echo   docker-compose logs -f lyra

:end
pause