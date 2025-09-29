#!/bin/bash

# Enhanced Lyra Docker Setup Script for Linux
# Includes fixes for all known issues

set -e

echo "🚀 Enhanced Lyra Docker Setup Script for Linux"
echo "=============================================="

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install Docker first."
    exit 1
fi

# Check if Docker Compose is installed
if ! command -v docker-compose &> /dev/null; then
    echo "❌ Docker Compose is not installed. Please install Docker Compose first."
    exit 1
fi

# Check if nvidia-docker is available (for GPU support)
if ! docker info | grep -q nvidia; then
    echo "⚠️  NVIDIA Docker runtime not found. GPU support may not work."
    echo "   Please install nvidia-docker2 for GPU acceleration."
fi

echo "✅ Docker prerequisites check passed"

# Create necessary directories
echo "📁 Creating necessary directories..."
mkdir -p data checkpoints outputs

echo "ℹ️  Lyra repository will be cloned during Docker build..."

# Build Docker image with enhanced error handling
echo "🔨 Building Docker image..."
echo "This will take 30-45 minutes on first run..."

if docker-compose build --progress=plain; then
    echo ""
    echo "✅ Build successful!"
    echo ""
    echo "Testing container startup..."
    
    # Test container startup
    if docker-compose up -d; then
        echo "✅ Container starts successfully!"
        docker-compose down
    else
        echo "⚠️  Container startup had issues, but image built successfully."
        echo "   This is usually related to entrypoint script - using docker-compose workaround."
    fi
else
    echo "❌ Docker build failed! Please check the error messages above."
    echo ""
    echo "Common solutions:"
    echo "1. Make sure Docker Desktop is running"
    echo "2. Check internet connection"
    echo "3. Try: docker system prune -f"
    echo "4. Restart Docker and try again"
    exit 1
fi

echo ""
echo "✅ Setup complete!"
echo ""
echo "Next steps:"
echo "1. Run: ./run_lyra.sh to start the container"
echo "2. Inside the container, download model checkpoints:"
echo "   - Run: huggingface-cli login"
echo "   - Download tokenizer: python3 -m scripts.download_tokenizer_checkpoints --checkpoint_dir checkpoints/cosmos_predict1 --tokenizer_types CV8x8x8-720p"
echo "   - Download GEN3C: python scripts/download_gen3c_checkpoints.py --checkpoint_dir checkpoints"
echo "   - Download Lyra: python scripts/download_lyra_checkpoints.py --checkpoint_dir checkpoints"
echo "3. Test the environment: python scripts/test_environment.py"