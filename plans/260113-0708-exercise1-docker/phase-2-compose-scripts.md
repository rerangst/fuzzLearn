# Phase 2: Docker Compose and Scripts

## Objective
Create docker-compose.yml and shell scripts for easy build and run.

## Implementation

### File: `Exercise 1/docker/docker-compose.yml`

```yaml
version: "3.8"

services:
  fuzzer:
    build: .
    image: fuzzing101-ex1
    container_name: fuzzing101-ex1
    privileged: true  # Required for core_pattern
    volumes:
      - ./output:/fuzzing/out
    command: >
      sh -c "echo core > /proc/sys/kernel/core_pattern &&
             afl-fuzz -i /fuzzing/pdf_examples
                      -o /fuzzing/out
                      -s 123
                      -- /fuzzing/install/bin/pdftotext @@ /tmp/output"
    stdin_open: true
    tty: true
```

### File: `Exercise 1/docker/build.sh`

```bash
#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

echo "Building Fuzzing101 Exercise 1 Docker image..."
docker build -t fuzzing101-ex1 .

echo ""
echo "Build complete. Run './run-fuzzer.sh' to start fuzzing."
```

### File: `Exercise 1/docker/run-fuzzer.sh`

```bash
#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
OUTPUT_DIR="$SCRIPT_DIR/output"

# Create output directory
mkdir -p "$OUTPUT_DIR"

echo "Starting AFL++ fuzzer for Xpdf 3.02..."
echo "Crashes will be saved to: $OUTPUT_DIR/default/crashes/"
echo ""

# Run with privileged to set core_pattern
docker run -it --rm \
    --privileged \
    -v "$OUTPUT_DIR:/fuzzing/out" \
    fuzzing101-ex1 \
    sh -c 'echo core > /proc/sys/kernel/core_pattern && \
           afl-fuzz -i /fuzzing/pdf_examples \
                    -o /fuzzing/out \
                    -s 123 \
                    -- /fuzzing/install/bin/pdftotext @@ /tmp/output'
```

## Key Decisions

1. **privileged: true** - allows writing to /proc/sys/kernel/core_pattern
2. **Volume mount ./output** - persist crashes outside container
3. **-s 123** - fixed seed for reproducibility (per Fuzzing101)
4. **stdin_open + tty** - interactive AFL++ UI
5. **--rm** - auto-remove container on exit

## Alternative: Host core_pattern

If privileged not desired, set on host before running:
```bash
sudo sh -c 'echo core > /proc/sys/kernel/core_pattern'
```

Then remove privileged flag and core_pattern command from scripts.

## Estimated Time: 30 min
- 15 min: Create compose and scripts
- 15 min: Test and verify volume mounting
