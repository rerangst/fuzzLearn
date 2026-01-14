---
title: "Docker Setup for Fuzzing101 Exercise 1"
description: "Minimal Docker environment for fuzzing Xpdf 3.02 with AFL++ to find CVE-2019-13288"
status: pending
priority: P2
effort: 2h
branch: main
tags: [docker, fuzzing, exercise1, xpdf, afl++]
created: 2026-01-13
---

# Docker Setup for Fuzzing101 Exercise 1

## Overview

Containerized fuzzing environment for Xpdf 3.02 (CVE-2019-13288 - infinite recursion). Build AFL++ and Xpdf from source inside container, ready to fuzz immediately.

## Target Structure

```
Exercise 1/docker/
├── Dockerfile           # Ubuntu 20.04, AFL++, Xpdf 3.02
├── docker-compose.yml   # Volume mounts, privileged mode
├── build.sh             # One-command build script
├── run-fuzzer.sh        # Start afl-fuzz with proper args
└── README.md            # Usage instructions
```

## Implementation Phases

### Phase 1: Dockerfile (45 min)
**File:** `phase-1-dockerfile.md`

- Base: Ubuntu 20.04
- Install AFL++ dependencies (clang-11, llvm-11, build-essential)
- Clone and build AFL++ from source
- Download Xpdf 3.02, compile with afl-clang-fast
- Download sample PDFs (3 files from known URLs)
- Set WORKDIR and entry point

### Phase 2: Docker Compose + Scripts (30 min)
**File:** `phase-2-compose-scripts.md`

- docker-compose.yml: volume for output/crashes, privileged for core_pattern
- build.sh: `docker build -t fuzzing101-ex1 .`
- run-fuzzer.sh: mount volumes, set core_pattern, run afl-fuzz

### Phase 3: README Documentation (15 min)
**File:** `phase-3-readme.md`

- Prerequisites (Docker installed)
- Quick start commands
- Expected output and crash location
- Troubleshooting common issues

## Technical Details

| Component | Version/Source |
|-----------|---------------|
| Base Image | ubuntu:20.04 |
| AFL++ | latest (GitHub clone) |
| Xpdf | 3.02 (dl.xpdfreader.com) |
| Compiler | afl-clang-fast |

## Key Commands

```bash
# Build
cd "Exercise 1/docker" && ./build.sh

# Run fuzzer
./run-fuzzer.sh

# Or with compose
docker-compose up
```

## Constraints

- Local use only (no Docker Hub push)
- core_pattern requires privileged or host config
- Volume mount for persistent crash output
- Seed: -s 123 for reproducibility

## Success Criteria

1. Container builds without errors
2. afl-fuzz starts immediately after `docker run`
3. Crashes appear in mounted output directory
4. Works on fresh Docker installation
