FROM docker.io/library/ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive

# Yocto/OpenBMC host requirements and general development tools.
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential git wget curl gawk diffstat chrpath cpio texinfo file \
    debianutils iputils-ping libacl1 libcrypt-dev lz4 locales \
    python3 python3-git python3-jinja2 python3-pexpect python3-pip \
    python3-subunit python3-venv python3-dev python3-setuptools \
    socat unzip xz-utils zstd bzip2 ca-certificates patch rsync psmisc \
    rpcsvc-proto util-linux \
    gcc-arm-linux-gnueabi g++-arm-linux-gnueabi \
    gcc-arm-linux-gnueabihf g++-arm-linux-gnueabihf \
    gcc-arm-none-eabi binutils-arm-none-eabi libnewlib-arm-none-eabi \
    cmake ninja-build meson pkg-config flex bison bc swig \
    libssl-dev libncurses-dev libelf-dev libgnutls28-dev \
    device-tree-compiler u-boot-tools gdb-multiarch openocd \
    qemu-system-arm binutils minicom lrzsz openssh-client \
    ipmitool i2c-tools tcpdump tshark tftp-hpa jq \
    vim nano xxd tree nodejs npm \
    && rm -rf /var/lib/apt/lists/*

RUN locale-gen en_US.UTF-8
ENV LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8

# Build with the caller's UID/GID, not as root.
ARG HOST_UID=1000
ARG HOST_GID=1000
RUN if id ubuntu >/dev/null 2>&1; then userdel -r ubuntu; fi; \
    set -e; \
    if ! getent group "$HOST_GID" >/dev/null; then groupadd -g "$HOST_GID" developer; fi; \
    useradd -M -d /work/home -u "$HOST_UID" -g "$HOST_GID" -s /bin/bash developer

USER developer
ENV HOME=/work/home
WORKDIR /work
