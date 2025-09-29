@echo off
REM Enhanced Lyra Docker Setup Script for Windows
REM Includes fixes for all known issues

echo 🚀 Enhanced Lyra Docker Setup Script for Windows
echo ==================================================

REM Check if Docker is installed
docker --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker is not installed. Please install Docker Desktop first.
    pause
    exit /b 1
)

REM Check if Docker Compose is installed
docker-compose --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker Compose is not installed. Please install Docker Desktop with Compose support.
    pause
    exit /b 1
)

echo ✅ Docker prerequisites check passed

REM Create necessary directories
echo 📁 Creating necessary directories...
if not exist "data" mkdir data
if not exist "checkpoints" mkdir checkpoints
if not exist "outputs" mkdir outputs

echo ℹ️  Lyra repository will be cloned during Docker build...

REM Build Docker image with enhanced error handling
echo 🔨 Building Docker image...
echo This will take 30-45 minutes on first run...

docker-compose build --progress=plain
if errorlevel 1 (
    echo.
    echo ❌ Docker build failed! Please check the error messages above.
    echo.
    echo Common solutions:
    echo 1. Make sure Docker Desktop is running
    echo 2. Check internet connection
    echo 3. Try: docker system prune -f
    echo 4. Restart Docker Desktop and try again
    pause
    exit /b 1
) else (
    echo.
    echo ✅ Build successful!
    echo.
    echo Testing container startup...
    
    REM Test container startup
    docker-compose up -d >nul 2>&1
    if errorlevel 1 (
        echo ⚠️  Container startup had issues, but image built successfully.
        echo    This is usually related to entrypoint script - using docker-compose workaround.
    ) else (
        echo ✅ Container starts successfully!
        docker-compose down >nul 2>&1
    )
)

echo.
echo ✅ Setup complete!
echo.
echo Next steps:
echo 1. Run: run_lyra.bat to start the container
echo 2. Inside the container, download model checkpoints:
echo    - Run: huggingface-cli login
echo    - Download tokenizer: python3 -m scripts.download_tokenizer_checkpoints --checkpoint_dir checkpoints/cosmos_predict1 --tokenizer_types CV8x8x8-720p
echo    - Download GEN3C: python scripts/download_gen3c_checkpoints.py --checkpoint_dir checkpoints
echo    - Download Lyra: python scripts/download_lyra_checkpoints.py --checkpoint_dir checkpoints
echo 3. Test the environment: python scripts/test_environment.py

pause