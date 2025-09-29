@echo off
REM Test build script with better error reporting

echo 🧪 Testing Docker build with CUDA architecture fixes...

REM Clean up any previous failed builds
docker-compose down 2>nul
docker rmi lyra:latest 2>nul

echo.
echo Starting build (this will take 20-30 minutes)...
echo Key fix: Added explicit CUDA architecture flags for gsplat compilation
echo.

REM Build with progress output
docker-compose build --no-cache --progress=plain

if errorlevel 1 (
    echo.
    echo ❌ Build failed again!
    echo.
    echo If gsplat is still failing, the issue might be:
    echo 1. GPU architecture detection in Docker build environment
    echo 2. CUDA toolkit version compatibility
    echo.
    echo Try checking the logs above for specific error details.
    pause
    exit /b 1
) else (
    echo.
    echo ✅ Build successful! 
    echo The CUDA architecture fix worked.
    echo.
    echo You can now run: run_lyra.bat
)

pause