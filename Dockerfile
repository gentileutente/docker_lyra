# Lyra Dockerfile - Generative 3D Scene Reconstruction
# Based on Ubuntu 22.04 with CUDA 12.4 support

FROM nvidia/cuda:12.4.1-devel-ubuntu22.04

# Set environment variables
ENV DEBIAN_FRONTEND=noninteractive
ENV PYTHONUNBUFFERED=1
ENV CUDA_HOME=/usr/local/cuda
ENV PATH=$CUDA_HOME/bin:$PATH
ENV LD_LIBRARY_PATH=$CUDA_HOME/lib64:$LD_LIBRARY_PATH

# Install system dependencies
RUN apt-get update && apt-get install -y \
    wget \
    curl \
    git \
    build-essential \
    cmake \
    ninja-build \
    gcc-12 \
    g++-12 \
    python3.10 \
    python3.10-dev \
    python3-pip \
    libgl1-mesa-glx \
    libglib2.0-0 \
    libsm6 \
    libxext6 \
    libxrender-dev \
    libgomp1 \
    software-properties-common \
    && rm -rf /var/lib/apt/lists/*

# Set gcc-12 as default
RUN update-alternatives --install /usr/bin/gcc gcc /usr/bin/gcc-12 100 \
    && update-alternatives --install /usr/bin/g++ g++ /usr/bin/g++-12 100

# Install Miniforge (avoids conda ToS issues)
RUN wget https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-Linux-x86_64.sh -O /tmp/miniforge.sh \
    && bash /tmp/miniforge.sh -b -p /opt/conda \
    && rm /tmp/miniforge.sh \
    && /opt/conda/bin/conda init bash

# Add conda to PATH and set CUDA environment
ENV PATH="/opt/conda/bin:$PATH"
ENV CONDA_PREFIX="/opt/conda/envs/lyra"
ENV CUDA_HOME="/usr/local/cuda"

# Set working directory
WORKDIR /workspace

# Clone Lyra repository directly in the container
RUN git clone https://github.com/nv-tlabs/lyra.git . \
    && ls -la

# Create conda environment (miniforge avoids ToS issues)
RUN conda env create --file lyra.yaml

# Activate environment and install Python dependencies
SHELL ["conda", "run", "-n", "lyra", "/bin/bash", "-c"]

# Install GEN3C requirements
RUN pip install -r requirements_gen3c.txt

# Set CUDA architecture flags for building packages
ENV TORCH_CUDA_ARCH_LIST="6.0;6.1;7.0;7.5;8.0;8.6;9.0+PTX"
ENV CUDA_VISIBLE_DEVICES=""

# Install Lyra requirements (excluding problematic packages first)
RUN pip install flash_attn==2.7.4.post1 timm==1.0.19 kiui==0.2.17 lru-dict==1.3.0 \
    mpi4py==4.1.0 plyfile==1.1.2 deepspeed==0.17.5 accelerate==1.10.0 openexr==3.2.3

# Install git-based dependencies with proper CUDA flags
RUN pip install "git+https://github.com/Dao-AILab/causal-conv1d@v1.4.0"

# Install gsplat with specific CUDA architecture
RUN TORCH_CUDA_ARCH_LIST="7.5;8.0;8.6;9.0" pip install --no-cache-dir "git+https://github.com/nerfstudio-project/gsplat.git@73fad53c31ec4d6b088470715a63f432990493de"

# Install fused-ssim
RUN pip install "git+https://github.com/rahul-goel/fused-ssim/@8bdb59feb7b9a41b1fab625907cb21f5417deaac"

# Patch Transformer Engine linking issues
RUN ln -sf $CONDA_PREFIX/lib/python3.10/site-packages/nvidia/*/include/* $CONDA_PREFIX/include/ || true \
    && ln -sf $CONDA_PREFIX/lib/python3.10/site-packages/nvidia/*/include/* $CONDA_PREFIX/include/python3.10 || true

# Install Transformer Engine
RUN pip install transformer-engine[pytorch]==1.12.0

# Install NVIDIA Apex
RUN git clone https://github.com/NVIDIA/apex /tmp/apex \
    && cd /tmp/apex \
    && CUDA_HOME=$CONDA_PREFIX pip install -v \
        --disable-pip-version-check \
        --no-cache-dir \
        --no-build-isolation \
        --config-settings "--build-option=--cpp_ext" \
        --config-settings "--build-option=--cuda_ext" \
        . \
    && cd / \
    && rm -rf /tmp/apex

# Install MoGe
RUN pip install git+https://github.com/microsoft/MoGe.git

# Install Mamba
RUN pip install --no-build-isolation "git+https://github.com/state-spaces/mamba@v2.2.4"

# Create checkpoints directory
RUN mkdir -p /workspace/checkpoints

# Set environment variables for runtime
ENV PYTHONPATH=/workspace

# Create entrypoint script
RUN echo '#!/bin/bash\n\
source /opt/conda/etc/profile.d/conda.sh\n\
conda activate lyra\n\
export CUDA_HOME=/usr/local/cuda\n\
export PYTHONPATH=/workspace\n\
exec "$@"' > /entrypoint.sh \
    && chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
CMD ["/bin/bash"]

# Expose common ports (optional)
EXPOSE 8888 6006

# Add labels
LABEL maintainer="Your Name <your.email@example.com>"
LABEL description="Docker container for NVIDIA Lyra - Generative 3D Scene Reconstruction"
LABEL version="1.0"