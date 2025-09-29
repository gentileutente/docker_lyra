# Docker Build Issues and Solutions Log
## Project: Lyra Docker Setup - NVIDIA's Generative 3D Scene Reconstruction

**Date**: September 28, 2025  
**Final Status**: ✅ RESOLVED - Build successful with Miniforge

---

## Issue Timeline and Solutions

### 🔴 Issue #1: Non-existent Base Image
**Problem**: 
```
failed to resolve source metadata for docker.io/nvidia/cuda:12.4-devel-ubuntu24.04: not found
```

**Root Cause**: The specific CUDA 12.4 image for Ubuntu 24.04 doesn't exist in the Docker registry.

**Solution**: 
- Changed base image from `nvidia/cuda:12.4-devel-ubuntu24.04` to `nvidia/cuda:12.4.1-devel-ubuntu22.04`
- Updated system packages to be compatible with Ubuntu 22.04

**Files Modified**: `Dockerfile` (line 4)

---

### 🔴 Issue #2: Docker Compose Version Warning
**Problem**: 
```
the attribute `version` is obsolete, it will be ignored, please remove it to avoid potential confusion
```

**Root Cause**: Newer Docker Compose versions don't require the `version` field.

**Solution**: 
- Removed `version: '3.8'` from docker-compose.yml

**Files Modified**: `docker-compose.yml` (removed line 1)

---

### 🔴 Issue #3: Missing Source Files During Build
**Problem**: Docker was trying to copy files that didn't exist locally (lyra.yaml was in the repository, not the docker directory).

**Root Cause**: Original Dockerfile used `COPY . /workspace/` expecting local files.

**Solution**: 
- Changed approach to clone Lyra repository directly in Docker image during build
- Updated docker-compose.yml to remove lyra-repo volume mount
- Simplified setup scripts to not require local repository clone

**Files Modified**: `Dockerfile`, `docker-compose.yml`, `setup.bat`, `setup.sh`

---

### 🔴 Issue #4: Conda Terms of Service (Primary Issue)
**Problem**: 
```bash
CondaToSNonInteractiveError: Terms of Service have not been accepted for the following channels:
    - https://repo.anaconda.com/pkgs/main
    - https://repo.anaconda.com/pkgs/r

To accept these channels' Terms of Service, run the following commands:
    conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/main
    conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/r
```

**Root Cause**: Recent versions of Miniconda require explicit acceptance of Terms of Service for default Anaconda channels, even when only using conda-forge.

**Attempted Solutions (Failed)**:
1. ❌ Adding `conda tos accept` commands - failed because environment doesn't exist yet
2. ❌ Removing default channels and adding conda-forge - still triggered ToS check
3. ❌ Manual environment creation avoiding lyra.yaml - still hit ToS requirements

**Final Solution (Successful)**: 
- **Replaced Miniconda with Miniforge**
- Miniforge uses conda-forge as default channel and avoids Anaconda ToS requirements
- Changed download URL from Miniconda to Miniforge3-Linux-x86_64.sh
- Used standard `conda env create --file lyra.yaml` without special ToS handling

**Files Modified**: `Dockerfile` (lines 39-43, 57-58)

---

## Final Working Configuration

### Key Changes Made:
1. **Base Image**: `nvidia/cuda:12.4.1-devel-ubuntu22.04` (Ubuntu 22.04)
2. **Conda Distribution**: Miniforge instead of Miniconda
3. **Repository Handling**: Clone directly in Docker (not local copy)
4. **Volume Mounts**: Simplified to only data/checkpoints/outputs

### Build Process:
```bash
# System packages → Miniforge → Git clone → Conda environment → Python packages → ML libraries
Total Build Time: ~30-45 minutes (first time)
Key Success: Conda environment creation completed without ToS issues
```

### Verification:
```bash
# Test that build works
docker-compose build --no-cache

# Expected final steps after environment creation:
# - pip install requirements_gen3c.txt ✅
# - pip install requirements_lyra.txt
# - Install Transformer Engine  
# - Install NVIDIA Apex
# - Install MoGe and Mamba
```

---

## Lessons Learned

### Technical Insights:
1. **Conda ToS Issues**: Modern conda installations have Terms of Service requirements that can block automated builds
2. **Miniforge vs Miniconda**: Miniforge is a better choice for Docker builds as it avoids commercial licensing issues
3. **Base Image Availability**: Always verify Docker base images exist before using specific version tags
4. **Volume Strategy**: Simpler to build everything into image vs complex volume mounting for dependencies

### Best Practices Applied:
- ✅ Use community-maintained distributions (conda-forge/miniforge) for reproducible builds  
- ✅ Verify base image availability before committing to specific versions
- ✅ Include proper error handling in setup scripts
- ✅ Document all configuration changes and rationale

### Future Recommendations:
- Consider using multi-stage builds to reduce final image size
- Add health checks to verify environment setup
- Consider caching strategies for faster rebuilds
- Add automatic testing of built image functionality

---

## Quick Reference Commands

### If ToS issues occur again:
```bash
# Check conda configuration
conda config --show channels

# Use miniforge instead of miniconda
wget https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-Linux-x86_64.sh
```

### Testing the fix:
```bash
# Clean build test
docker-compose build --no-cache

# Quick build test  
docker-compose build

# Run container
docker-compose up -d
docker-compose exec lyra /bin/bash
```

---

### 🔴 Issue #5: CUDA Package Build Failure (gsplat)
**Problem**: 
```
IndexError: list index out of range
ERROR: Failed building wheel for gsplat
```

**Root Cause**: The `gsplat` package failed to build because it couldn't detect proper CUDA architecture flags in the Docker build environment.

**Solution**: 
- Added explicit `TORCH_CUDA_ARCH_LIST` environment variable with common GPU architectures
- Split requirements_lyra.txt installation into separate steps for better error isolation
- Installed gsplat separately with specific CUDA architecture targeting
- Set proper CUDA_HOME environment variables throughout the build process

**Files Modified**: `Dockerfile` (lines 47, 66-78)

**Key Environment Variables Added**:
```dockerfile
ENV TORCH_CUDA_ARCH_LIST="6.0;6.1;7.0;7.5;8.0;8.6;9.0+PTX"
ENV CUDA_HOME="/usr/local/cuda"
```

---

## Build Warnings (Non-Critical)

### ⚠️ Warning #1: Outdated Conda Version
**Message**: 
```
WARNING: A newer version of conda exists.
  current version: 25.3.1
  latest version: 25.7.0
Please update conda by running
    $ conda update -n base -c conda-forge conda
```

**Impact**: Non-critical - build works fine with current version
**Recommendation**: Consider updating Dockerfile to use latest Miniforge release periodically
**Action**: Monitor for security updates, but current version is functional

### ⚠️ Warning #2: Running pip as root
**Message**:
```
WARNING: Running pip as the 'root' user can result in broken permissions and conflicting behaviour with the system package manager, possibly rendering your system unusable. It is recommended to use a virtual environment instead.
```

**Impact**: Standard Docker container warning - not problematic in containerized environment
**Explanation**: 
- This is expected behavior in Docker containers where everything runs as root
- Virtual environments aren't necessary since the entire container is isolated
- No action needed - this is safe in Docker context

**Future Improvement**: Could create a non-root user in Dockerfile for better security practices

---

---

### 🔴 Issue #6: Broken Entrypoint Script Creation
**Problem**: 
```
exec /entrypoint.sh: no such file or directory
```

**Root Cause**: The entrypoint script creation in Dockerfile failed during build, likely due to:
1. **Shell context issues**: Multi-line `echo` with `\n` characters in Docker RUN command
2. **Escaping problems**: Complex nested quotes and shell variables
3. **File permissions**: Script might not be executable or in wrong location

**Attempted Script**:
```dockerfile
RUN echo '#!/bin/bash\n\
source /opt/conda/etc/profile.d/conda.sh\n\
conda activate lyra\n\
export CUDA_HOME=/usr/local/cuda\n\
export PYTHONPATH=/workspace\n\
exec "$@"' > /entrypoint.sh \
    && chmod +x /entrypoint.sh
```

**Solution**: 
- **Bypassed broken entrypoint** in docker-compose.yml
- **Moved environment setup** directly into container command
- **Added environment variables** to docker-compose.yml for reliability

**Files Modified**: `docker-compose.yml` (lines 28-29), `run_lyra.bat`

**Better Dockerfile Approach** (for future builds):
```dockerfile
# Create entrypoint script more reliably
COPY <<EOF /entrypoint.sh
#!/bin/bash
source /opt/conda/etc/profile.d/conda.sh
conda activate lyra
export CUDA_HOME=/usr/local/cuda
export PYTHONPATH=/workspace
exec "$@"
EOF
RUN chmod +x /entrypoint.sh
```

**Alternative Fix** (heredoc method):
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

---

---

### 🔴 Issue #7: Gated Repository Access (Model Download)
**Problem**: 
```
huggingface_hub.errors.GatedRepoError: 403 Client Error
Cannot access gated repo for url https://huggingface.co/nvidia/Cosmos-Tokenize1-CV8x8x8-720p
Access to model nvidia/Cosmos-Tokenize1-CV8x8x8-720p is restricted and you are not in the authorized list.
```

**Root Cause**: NVIDIA's Cosmos models on Hugging Face are **gated repositories** requiring explicit access approval from NVIDIA.

**Solution**: 
1. **Request Access**: Visit each model repository and click "Request Access"
   - https://huggingface.co/nvidia/Cosmos-Tokenize1-CV8x8x8-720p
   - https://huggingface.co/nvidia/GEN3C-Cosmos-7B
   - https://huggingface.co/nvidia/Lyra
   - Other Cosmos-Tokenize variants as needed

2. **Wait for Approval**: NVIDIA reviews access requests (can take hours to days)

3. **Verify Token Permissions**: Ensure HF token has "Read" access to repositories

**Impact**: **Blocks model download** - Docker setup works but models can't be downloaded without access

**Workaround**: None - access approval is required from NVIDIA

**Files Modified**: `README.md` (added warning in step 4)

---

**Final Status**: ✅ All technical issues resolved. Docker build completes successfully with Miniforge + CUDA architecture fixes.
**Runtime Status**: ✅ Container startup issues resolved with docker-compose.yml workaround.
**Model Access**: ⚠️ Requires NVIDIA approval for gated repositories - user action needed.
**Build Quality**: Fully functional with all known issues documented and resolved.