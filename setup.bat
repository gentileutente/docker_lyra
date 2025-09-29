@echo off
REM Lyra Docke# Create necessary directories
echo 📁 Creating necessary directories...
if not exist "data" mkdir data
if not exist "checkpoints" mkdir checkpoints
if not exist "outputs" mkdir outputs

echo ℹ️  Lyra repository will be cloned during Docker build... for Windows
REM This script helps you set up and run Lyra in Docker on Windows

echo 🚀 Lyra Docker Setup Script for Windows
echo ==========================================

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
if not exist "lyra-repo" mkdir lyra-repo
if not exist "data" mkdir data
if not exist "checkpoints" mkdir checkpoints
if not exist "outputs" mkdir outputs

REM Check if Lyra repository exists
if not exist "lyra-repo\.git" (
    echo 📥 Cloning Lyra repository...
    git clone https://github.com/nv-tlabs/lyra.git lyra-repo
) else (
    echo ✅ Lyra repository already exists
)

REM Build Docker image
echo 🔨 Building Docker image...
docker-compose build
if errorlevel 1 (
    echo ❌ Docker build failed! Please check the error messages above.
    echo Common issues:
    echo - Make sure Docker Desktop is running
    echo - Check your internet connection for downloading base images
    echo - Ensure you have sufficient disk space
    pause
    exit /b 1
)

echo ✅ Setup complete!
echo.
echo Next steps:
echo 1. Run: run_lyra.bat to start the container
echo 2. Inside the container, download model checkpoints:
echo    - Run: huggingface-cli login
echo    - Download tokenizer: python3 -m scripts.download_tokenizer_checkpoints --checkpoint_dir checkpoints/cosmos_predict1 --tokenizer_types CV8x8x8-720p
echo    - Download GEN3C: CUDA_HOME=$CONDA_PREFIX PYTHONPATH=$(pwd) python scripts/download_gen3c_checkpoints.py --checkpoint_dir checkpoints
echo    - Download Lyra: CUDA_HOME=$CONDA_PREFIX PYTHONPATH=$(pwd) python scripts/download_lyra_checkpoints.py --checkpoint_dir checkpoints
echo 3. Test the environment: CUDA_HOME=$CONDA_PREFIX PYTHONPATH=$(pwd) python scripts/test_environment.py

pause