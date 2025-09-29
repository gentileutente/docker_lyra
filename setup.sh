#!/bin/bash

# Lyra Docker Setup Script
# This script helps you set up and run Lyra in Docker

set -e

echo "🚀 Lyra Docker Setup Script"
echo "============================"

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

# Build Docker image
echo "🔨 Building Docker image..."
docker-compose build

echo "✅ Setup complete!"
echo ""
echo "Next steps:"
echo "1. Run: ./run_lyra.sh to start the container"
echo "2. Inside the container, download model checkpoints:"
echo "   - Run: huggingface-cli login"
echo "   - Download tokenizer: python3 -m scripts.download_tokenizer_checkpoints --checkpoint_dir checkpoints/cosmos_predict1 --tokenizer_types CV8x8x8-720p"
echo "   - Download GEN3C: CUDA_HOME=\$CONDA_PREFIX PYTHONPATH=\$(pwd) python scripts/download_gen3c_checkpoints.py --checkpoint_dir checkpoints"
echo "   - Download Lyra: CUDA_HOME=\$CONDA_PREFIX PYTHONPATH=\$(pwd) python scripts/download_lyra_checkpoints.py --checkpoint_dir checkpoints"
echo "3. Test the environment: CUDA_HOME=\$CONDA_PREFIX PYTHONPATH=\$(pwd) python scripts/test_environment.py"