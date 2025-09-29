# Lyra Docker Setup

This Docker setup provides a containerized environment for running NVIDIA's Lyra - Generative 3D Scene Reconstruction via Video Diffusion Model Self-Distillation.

## Prerequisites

### System Requirements
- Linux host system (recommended) or Windows with WSL2
- NVIDIA GPU with CUDA support (H100/A100 recommended, minimum ~43GB VRAM)
- Docker and Docker Compose installed
- NVIDIA Container Toolkit (nvidia-docker2) for GPU support

### Model Access Requirements
**⚠️ CRITICAL: You must obtain these BEFORE starting the setup:**

1. **Hugging Face Account & Token:**
   - Create account at https://huggingface.co/
   - Generate access token at https://huggingface.co/settings/tokens
   - Token must have "Read" permissions

2. **NVIDIA Model Access (Gated Repositories):**
   - Request access to these NVIDIA repositories (approval required):
     - https://huggingface.co/nvidia/Cosmos-Tokenize1-CV8x8x8-720p
     - https://huggingface.co/nvidia/GEN3C-Cosmos-7B
     - https://huggingface.co/nvidia/Lyra
   - **Timeline:** Approval can take hours to days
   - **Note:** Docker setup will work without these, but model downloads will fail

**💡 Tip:** Request NVIDIA access first, then proceed with Docker setup while waiting for approval.

### Installation of Prerequisites

#### Ubuntu/Debian
```bash
# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER

# Install Docker Compose
sudo apt-get install docker-compose-plugin

# Install NVIDIA Container Toolkit
distribution=$(. /etc/os-release;echo $ID$VERSION_ID)
curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey | sudo gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg
curl -s -L https://nvidia.github.io/libnvidia-container/$distribution/libnvidia-container.list | \
    sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' | \
    sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list
sudo apt-get update && sudo apt-get install -y nvidia-container-toolkit
sudo systemctl restart docker
```

#### Windows with WSL2
1. Install Docker Desktop with WSL2 backend
2. Install NVIDIA drivers for WSL2
3. Enable GPU support in Docker Desktop settings

## Quick Start

1. **Clone this repository and set up:**
   ```bash
   git clone <this-repo-url>
   cd docker_lyra
   chmod +x *.sh
   ./setup.sh
   ```

2. **Run the container:**
   ```bash
   ./run_lyra.sh
   ```

3. **Enter the container:**
   ```bash
   docker-compose exec lyra /bin/bash
   ```

4. **Download model checkpoints (inside container):**
   ```bash
   # Login to Hugging Face (you need a HF token with read access)
   huggingface-cli login
   
   # ⚠️ IMPORTANT: Request access to NVIDIA gated repositories first!
   # Visit these URLs and click "Request Access":
   # - https://huggingface.co/nvidia/Cosmos-Tokenize1-CV8x8x8-720p
   # - https://huggingface.co/nvidia/GEN3C-Cosmos-7B  
   # - https://huggingface.co/nvidia/Lyra
   # Wait for NVIDIA approval before proceeding with downloads
   
   # Download required model checkpoints (after getting access)
   python3 -m scripts.download_tokenizer_checkpoints --checkpoint_dir checkpoints/cosmos_predict1 --tokenizer_types CV8x8x8-720p
   CUDA_HOME=$CONDA_PREFIX PYTHONPATH=$(pwd) python scripts/download_gen3c_checkpoints.py --checkpoint_dir checkpoints
   CUDA_HOME=$CONDA_PREFIX PYTHONPATH=$(pwd) python scripts/download_lyra_checkpoints.py --checkpoint_dir checkpoints
   ```

5. **Test the environment:**
   ```bash
   CUDA_HOME=$CONDA_PREFIX PYTHONPATH=$(pwd) python scripts/test_environment.py
   ```

## Directory Structure

```
docker_lyra/
├── Dockerfile              # Main Docker configuration
├── docker-compose.yml     # Docker Compose configuration
├── setup.sh              # Setup script
├── run_lyra.sh           # Run script
├── README.md             # This file
├── data/                 # Mount point for datasets
├── checkpoints/          # Mount point for model checkpoints
└── outputs/              # Mount point for generated outputs
```

**Note**: The Lyra repository is cloned directly into the Docker image during build, so you don't need to clone it manually.

## Usage Examples

### Single Image to 3D Generation
```bash
# Inside the container
cd /workspace

# Download demo data
huggingface-cli download nvidia/Lyra-Testing-Example --repo-type dataset --local-dir assets/demo

# Generate 3D from single image
accelerate launch sample.py --config configs/demo/lyra_static.yaml
```

### Video to Dynamic 3D Generation
```bash
# Inside the container
cd /workspace

# For dynamic scene generation (requires ViPE preprocessing)
accelerate launch sample.py --config configs/demo/lyra_dynamic.yaml
```

## GPU Memory Optimization

If you have limited GPU memory, you can use model offloading by adding these flags to your commands:

```bash
--offload_diffusion_transformer \
--offload_tokenizer \
--offload_text_encoder_model \
--offload_prompt_upsampler \
--offload_guardrail_models \
--disable_guardrail \
--disable_prompt_encoder
```

This reduces memory usage to approximately 43GB.

## Troubleshooting

### Common Issues

1. **GPU not detected:**
   - Ensure nvidia-docker2 is installed and Docker daemon restarted
   - Check: `docker run --rm --gpus all nvidia/cuda:12.4-base nvidia-smi`

2. **Out of memory errors:**
   - Use the GPU memory optimization flags mentioned above
   - Reduce batch sizes in configuration files

3. **Permission errors:**
   - Ensure your user is in the docker group: `sudo usermod -aG docker $USER`
   - Log out and back in after adding to docker group

4. **Conda environment issues:**
   - The container automatically activates the lyra environment
   - If issues persist, manually activate: `conda activate lyra`

5. **Model download failures (GatedRepoError):**
   - **Issue**: `403 Client Error` or `Access to model [...] is restricted`
   - **Solution**: Request access to NVIDIA's gated repositories:
     - Visit https://huggingface.co/nvidia/Cosmos-Tokenize1-CV8x8x8-720p
     - Click "Request Access" and wait for approval
     - Repeat for other required models (GEN3C, Lyra)
   - **Timeline**: Approval can take hours to days

6. **Container won't start (entrypoint errors):**
   - **Issue**: `exec /entrypoint.sh: no such file or directory`
   - **Solution**: Use the docker-compose.yml workaround (already implemented)
   - **Check**: `docker-compose ps` to verify container is running

### Getting Help

- Check the official Lyra repository: https://github.com/nv-tlabs/lyra
- Review the installation guide: https://github.com/nv-tlabs/lyra/blob/main/INSTALL.md
- Check Docker logs: `docker-compose logs lyra`

## Container Management

### Useful Commands

```bash
# Start container
docker-compose up -d

# Stop container
docker-compose down

# Enter running container
docker-compose exec lyra /bin/bash

# View logs
docker-compose logs -f lyra

# Rebuild image (after changes)
docker-compose build --no-cache

# Remove everything and start fresh
docker-compose down -v
docker rmi lyra:latest
./setup.sh
```

## License

This Docker setup follows the same license terms as the original Lyra project:
- Lyra source code: Apache 2 License
- Lyra models: NVIDIA Open Model License

Please review the license terms of all dependencies before use.