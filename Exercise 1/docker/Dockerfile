# Fuzzing101 Exercise 1 - Xpdf CVE-2019-13288
# Ubuntu 20.04 + AFL++ + Xpdf 3.02

FROM ubuntu:20.04

ENV DEBIAN_FRONTEND=noninteractive
ENV HOME=/root

# Install dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    python3-dev \
    automake \
    git \
    flex \
    bison \
    libglib2.0-dev \
    libpixman-1-dev \
    python3-setuptools \
    lld \
    llvm \
    llvm-dev \
    clang \
    wget \
    gdb \
    && rm -rf /var/lib/apt/lists/*

# Build AFL++
WORKDIR /root
RUN git clone https://github.com/AFLplusplus/AFLplusplus && \
    cd AFLplusplus && \
    make distrib && \
    make install

# Download and extract Xpdf 3.02
WORKDIR /root
RUN mkdir -p fuzzing_xpdf && \
    cd fuzzing_xpdf && \
    wget -q https://dl.xpdfreader.com/old/xpdf-3.02.tar.gz && \
    tar -xzf xpdf-3.02.tar.gz

# Build Xpdf with AFL++ instrumentation
WORKDIR /root/fuzzing_xpdf/xpdf-3.02
RUN CC=afl-clang-fast CXX=afl-clang-fast++ \
    ./configure --prefix="/root/fuzzing_xpdf/install/" && \
    make && \
    make install

# Download sample PDF files
WORKDIR /root/fuzzing_xpdf
RUN mkdir -p pdf_examples && \
    cd pdf_examples && \
    wget -q https://github.com/mozilla/pdf.js-sample-files/raw/master/helloworld.pdf || true

# Create output directory
RUN mkdir -p /root/fuzzing_xpdf/out

# Set working directory
WORKDIR /root/fuzzing_xpdf

# Default command
CMD ["bash"]
