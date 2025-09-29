@echo off
REM Quick test script to verify the Docker image can be built

echo 🧪 Testing Docker image build...

REM Clean up any previous attempts
docker-compose down 2>nul
docker rmi lyra:latest 2>nul

REM Try building the image
echo Building image (this may take several minutes)...
docker-compose build --no-cache

if errorlevel 1 (
    echo ❌ Build failed! 
    echo.
    echo Common solutions:
    echo 1. Make sure Docker Desktop is running
    echo 2. Check internet connection
    echo 3. Try running: docker system prune -f
    echo 4. Restart Docker Desktop and try again
    pause
    exit /b 1
) else (
    echo ✅ Build successful! 
    echo You can now run: run_lyra.bat
)

pause