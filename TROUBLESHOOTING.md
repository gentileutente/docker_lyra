# Docker Container Troubleshooting Guide
## Common Issues and Solutions for Lyra Docker Setup

### Issue: Container Won't Start (Entrypoint Error)

**Symptoms:**
```
exec /entrypoint.sh: no such file or directory
```

**Root Cause:**
The entrypoint script creation fails during Docker build due to shell escaping issues in complex multi-line RUN commands.

**Solutions (in order of preference):**

#### Option 1: Use Docker Compose Workaround (Current Implementation)
```yaml
# In docker-compose.yml
entrypoint: ""
command: ["/bin/bash", "-c", "source /opt/conda/etc/profile.d/conda.sh && conda activate lyra && exec /bin/bash"]
```

#### Option 2: Use Improved Dockerfile (Dockerfile.improved)
Uses heredoc syntax for more reliable script creation:
```dockerfile
RUN cat > /entrypoint.sh << 'EOF'
#!/bin/bash
source /opt/conda/etc/profile.d/conda.sh
conda activate lyra
export CUDA_HOME=/usr/local/cuda
export PYTHONPATH=/workspace
exec "$@"
EOF
RUN chmod +x /entrypoint.sh
```

#### Option 3: Copy Script from Host
Create entrypoint.sh on host and copy it:
```dockerfile
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
```

### Container Debugging Commands

```bash
# Check if container is running
docker-compose ps

# View container logs
docker-compose logs lyra

# Start container without entrypoint
docker run -it --rm lyra:latest /bin/bash

# Enter running container
docker-compose exec lyra /bin/bash

# Restart container
docker-compose down && docker-compose up -d

# Check what files exist in container
docker run --rm lyra:latest ls -la /
```

### Build Troubleshooting

```bash
# Clean build (removes cache)
docker-compose build --no-cache

# Build with detailed output
docker-compose build --progress=plain

# Clean Docker system
docker system prune -f
docker builder prune -f

# Remove old images
docker rmi lyra:latest
```

### Environment Verification

Once inside the container, verify setup:
```bash
# Check conda environment
conda info --envs

# Check if lyra environment is active
echo $CONDA_DEFAULT_ENV

# Verify CUDA setup
nvcc --version
nvidia-smi

# Test Python environment
python -c "import torch; print(f'PyTorch: {torch.__version__}, CUDA: {torch.cuda.is_available()}')"
```

### Performance Tips

1. **Use cached builds**: `docker-compose build` (without --no-cache)
2. **Keep Docker system clean**: Run `docker system prune` periodically
3. **Monitor disk space**: Docker images are large (~10GB+)
4. **Use .dockerignore**: Exclude unnecessary files from build context

### Platform-Specific Notes

**Windows:**
- Ensure WSL2 backend is enabled in Docker Desktop
- GPU support requires NVIDIA drivers for WSL2
- File paths use backslashes in batch scripts

**Linux:**
- Requires nvidia-docker2 for GPU support
- Make scripts executable: `chmod +x *.sh`
- May need sudo for Docker commands if user not in docker group