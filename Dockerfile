FROM ubuntu:20.04

ENV DEBIAN_FRONTEND=noninteractive

# Install core dependencies
RUN apt-get update && apt-get install -y \
    sudo \
    git \
    wget \
    curl \
    python3 \
    python3-pip \
    python3-venv \
    build-essential \
    qemu-system-arm \
    qemu-system-mips \
    qemu-user-static \
    busybox \
    net-tools \
    iproute2 \
    bridge-utils \
    tcpdump \
    tshark \
    libguestfs-tools \
    libglib2.0-dev \
    libpixman-1-dev \
    zlib1g-dev \
    squashfs-tools \
    p7zip-full \
    unzip \
    vim \
    ca-certificates \
    cpio \
    lzop \
    lzma \
    mtd-utils \
    gzip \
    bzip2 \
    arj \
    cabextract \
    cramfsswap \
    sleuthkit \
    default-jdk \
    lhasa \
    libmagic-dev \
    postgresql-client \
    binwalk \
    && rm -rf /var/lib/apt/lists/*

# Install Python packages for API and FirmAE scripts
RUN pip3 install --no-cache-dir \
    fastapi \
    uvicorn \
    requests \
    python-multipart \
    psycopg2-binary \
    python-magic \
    jefferson \
    cstruct \
    ubi_reader

# Set working directory
WORKDIR /tmp/firmae_setup

# Copy FirmAE source temporarily to run download
COPY . .

# Download FirmAE binaries (kernels, busybox, etc.) to a persistent location
RUN mkdir -p /opt/firmae_binaries
RUN chmod +x *.sh && ./download.sh && mv binaries/* /opt/firmae_binaries/

# Set final working directory
WORKDIR /work/FirmAE

# Copy FirmAE source again (though it will be mounted over, this is good for standalone use)
COPY . .

# Set environment variables
ENV FIRMAE_DOCKER=1
ENV BINARY_DIR=/opt/firmae_binaries/

# Fix permissions
RUN chmod +x *.sh scripts/*.sh scripts/*.py || true
RUN chmod +x sources/*/*.py || true

# Default command
CMD ["/bin/bash"]
