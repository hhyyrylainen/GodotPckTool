FROM ubuntu:22.04 as mold-builder

# Git tag of the mold linker to build
ENV MOLD_VERSION="v3.0.0"

RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get -y install \
    git curl ca-certificates build-essential pkg-config zlib1g-dev && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

# mold requires a newer Rust than what the distro provides
ENV RUSTUP_HOME=/opt/rustup CARGO_HOME=/opt/cargo PATH=/opt/cargo/bin:$PATH
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | \
    sh -s -- -y --profile minimal --default-toolchain stable

RUN git clone --depth 1 --branch "${MOLD_VERSION}" https://github.com/rui314/mold.git /mold && \
    cd /mold && cargo build --release && \
    DESTDIR=/mold-install PREFIX=/usr/local ./install-mold.sh

FROM ubuntu:22.04 as builder

RUN apt-get update && apt-get -y upgrade && DEBIAN_FRONTEND=noninteractive apt-get -y install \
    make cmake build-essential g++ coreutils zlib1g && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

COPY --from=mold-builder /mold-install/usr/local/ /usr/local/
