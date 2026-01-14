# Phase 1: Dockerfile

## Objective
Create Dockerfile that builds AFL++ and Xpdf 3.02 from source on Ubuntu 20.04.

## Implementation

### File: `Exercise 1/docker/Dockerfile`

```dockerfile
FROM ubuntu:20.04

ENV DEBIAN_FRONTEND=noninteractive
ENV HOME=/root

# Install AFL++ dependencies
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
    lld-11 \
    llvm-11 \
    llvm-11-dev \
    clang-11 \
    gcc-$(gcc --version|head -n1|sed 's/.* //'|sed 's/\..*//')-plugin-dev \
    libstdc++-$(gcc --version|head -n1|sed 's/.* //'|sed 's/\..*//')-dev \
    wget \
    && rm -rf /var/lib/apt/lists/*

# Build AFL++
WORKDIR /opt
RUN git clone https://github.com/AFLplusplus/AFLplusplus && \
    cd AFLplusplus && \
    export LLVM_CONFIG="llvm-config-11" && \
    make distrib && \
    make install

# Create fuzzing directory
WORKDIR /fuzzing
RUN mkdir -p xpdf install pdf_examples out

# Download and extract Xpdf 3.02
RUN wget https://dl.xpdfreader.com/old/xpdf-3.02.tar.gz && \
    tar -xzf xpdf-3.02.tar.gz && \
    rm xpdf-3.02.tar.gz

# Build Xpdf with AFL instrumentation
WORKDIR /fuzzing/xpdf-3.02
RUN export LLVM_CONFIG="llvm-config-11" && \
    CC=afl-clang-fast CXX=afl-clang-fast++ \
    ./configure --prefix="/fuzzing/install" && \
    make && \
    make install

# Download sample PDFs
WORKDIR /fuzzing/pdf_examples
RUN wget -q https://github.com/mozilla/pdf.js-sample-files/raw/master/helloworld.pdf && \
    wget -q http://www.africau.edu/images/default/sample.pdf && \
    wget -q https://www.melbpc.org.au/wp-content/uploads/2017/10/small-example-pdf-file.pdf || true

WORKDIR /fuzzing
```

## Key Decisions

1. **Single RUN for AFL++ build** - reduces layers, faster build
2. **LLVM 11** - matches Fuzzing101 recommendation
3. **wget with -q** - quiet mode, less build output
4. **|| true on last wget** - continue if one PDF URL fails
5. **Cleanup apt lists** - smaller image size

## Verification

After build, container should have:
- `/opt/AFLplusplus/` - AFL++ source and binaries
- `/fuzzing/install/bin/pdftotext` - instrumented Xpdf binary
- `/fuzzing/pdf_examples/` - seed corpus (3 PDFs)
- `afl-fuzz` accessible in PATH

## Estimated Time: 45 min
- 30 min: Dockerfile creation and testing
- 15 min: Debug build issues, optimize layers
