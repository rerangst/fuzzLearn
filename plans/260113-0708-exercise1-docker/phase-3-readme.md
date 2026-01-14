# Phase 3: README Documentation

## Objective
Create README with usage instructions for the Docker fuzzing setup.

## Implementation

### File: `Exercise 1/docker/README.md`

```markdown
# Fuzzing101 Exercise 1 - Docker Setup

Docker environment for fuzzing Xpdf 3.02 to find CVE-2019-13288 (infinite recursion).

## Prerequisites

- Docker installed and running
- ~2GB disk space for image
- Privileged container access (for core_pattern)

## Quick Start

1. **Build the image:**
   ```bash
   ./build.sh
   ```

2. **Run the fuzzer:**
   ```bash
   ./run-fuzzer.sh
   ```

3. **Or use docker-compose:**
   ```bash
   docker-compose up
   ```

## Expected Output

AFL++ UI will appear showing:
- `total execs`: number of test cases executed
- `uniq crashes`: crash count (target: at least 1)
- `exec speed`: executions per second

First crash typically found within 1-2 hours.

## Finding Crashes

Crashes saved to: `./output/default/crashes/`

Filename format: `id:000000,sig:11,src:...,op:...`

## Reproducing a Crash

```bash
# Enter container
docker run -it fuzzing101-ex1 bash

# Test crash file
/fuzzing/install/bin/pdftotext /fuzzing/out/default/crashes/<crash_file> /tmp/out
```

## Troubleshooting

**"Hmm, your system is configured to send core dump..."**
- Script handles this automatically with privileged mode
- Or run on host: `sudo sh -c 'echo core > /proc/sys/kernel/core_pattern'`

**Build fails on apt packages**
- Check internet connection
- Some package versions may vary; update package names if needed

**No crashes after hours**
- Normal; CVE may take 1-2+ hours depending on CPU
- Check `exec speed` > 100/sec for reasonable performance

## Image Contents

| Path | Description |
|------|-------------|
| /opt/AFLplusplus | AFL++ source |
| /fuzzing/install/bin | Instrumented Xpdf binaries |
| /fuzzing/pdf_examples | Seed corpus (3 PDFs) |
| /fuzzing/out | Fuzzing output directory |

## CVE-2019-13288

Infinite recursion in Parser::getObj causing stack exhaustion. Debug crash with GDB to see recursive call pattern.

## Resources

- [Fuzzing101 Exercise 1](../Readme.md)
- [AFL++ Documentation](https://github.com/AFLplusplus/AFLplusplus)
- [CVE Details](https://www.cvedetails.com/cve/CVE-2019-13288/)
```

## Key Decisions

1. **Minimal README** - focus on getting started fast
2. **Troubleshooting section** - address known issues from Fuzzing101
3. **Table for paths** - quick reference
4. **Link to original exercise** - for full context

## Estimated Time: 15 min
- 10 min: Write README
- 5 min: Verify links and formatting
