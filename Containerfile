FROM python:3.9-slim-bookworm

# Install build dependencies for compiling libgit2
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    cmake \
    git \
    libssl-dev \
    pkg-config \
    wget \
    zlib1g-dev \
    && rm -rf /var/lib/apt/lists/*

# Compile and install libgit2 0.26.2 (matching pygit2 0.26.2)
RUN wget -q https://github.com/libgit2/libgit2/archive/refs/tags/v0.26.2.tar.gz -O /tmp/libgit.tar.gz \
    && tar xzf /tmp/libgit.tar.gz -C /tmp \
    && cd /tmp/libgit2-0.26.2 \
    && cmake -DCMAKE_INSTALL_PREFIX=/usr/local -DBUILD_CLAR=OFF . \
    && make -j"$(nproc)" \
    && make install \
    && ldconfig \
    && cd / \
    && rm -rf /tmp/libgit*

ENV LIBGIT2=/usr/local
ENV LD_LIBRARY_PATH=/usr/local/lib:${LD_LIBRARY_PATH}

# Explicitly install pygit2 0.26.2
RUN pip3 install --no-cache-dir pygit2==0.26.2

# Install vcsSHARK
ARG PYCOSHARK_SPEC=""
COPY . /vcsSHARK
RUN pip3 install --no-cache-dir /vcsSHARK \
    && if [ -n "$PYCOSHARK_SPEC" ]; then pip3 install --no-cache-dir --no-deps --force-reinstall "$PYCOSHARK_SPEC"; fi
