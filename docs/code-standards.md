# Fuzzing101 - Fuzzing Methodology and Standards

## Overview

Fuzzing101 teaches **coverage-guided evolutionary fuzzing** using AFL++ (American Fuzzy Lop). This document outlines the fuzzing methodology, best practices, and standards applied across all 10 exercises.

## Fuzzing Fundamentals

### What is Coverage-Guided Fuzzing?

Coverage-guided fuzzing is an automated testing technique that:

1. **Mutates input seeds** with random variations
2. **Executes the target** with mutated inputs
3. **Collects code coverage data** from execution
4. **Prioritizes inputs** that explore new code paths
5. **Evolves test cases** to maximize coverage and bug discovery

### AFL++ Architecture

AFL++ (American Fuzzy Lop++) is an improved fork of AFL by Google:

```
Input Seeds → Mutation Engine → Instrumented Binary
                                         ↓
                              Code Coverage Feedback
                                         ↓
                           Evolutionary Selection
                                         ↓
                        Interesting Inputs Explored
                                         ↓
                          New Coverage Found?
                           ↙                ↘
                         YES               NO
                          ↓                 ↓
                     Keep Mutant      Try Different
                     Add to Queue     Approach
```

## Standard Fuzzing Workflow

### Phase 1: Preparation

**Compile Target with Instrumentation**
```bash
# Using afl-clang-fast (standard instrumentation)
CC=afl-clang-fast ./configure
make
make install

# Using afl-clang-lto (better, collision-free instrumentation)
CC=afl-clang-lto ./configure
make
make install
```

**Rationale**: Instrumentation allows AFL++ to track code coverage during execution.

### Phase 2: Corpus Creation

**Create Seed Corpus**
- Collect legitimate input samples
- Aim for 10-100 diverse, valid inputs
- Each file should trigger different code paths
- Minimize file sizes to speed up fuzzing

**Example for Exercise 1 (PDF fuzzing)**:
```bash
mkdir corpus
wget https://github.com/mozilla/pdf.js-sample-files/raw/master/helloworld.pdf
mv helloworld.pdf corpus/sample1.pdf
# Add more samples...
```

**Rationale**: Good seeds improve fuzzing efficiency and convergence to bugs.

### Phase 3: Fuzzing Execution

**Basic AFL++ Command**
```bash
afl-fuzz -i corpus -o findings target_binary @@
```

**Common Options**:
- `-i`: Input directory (seed corpus)
- `-o`: Output directory (results)
- `-t`: Timeout (default 1000ms, increase for slow targets)
- `-m`: Memory limit (default 50MB)
- `-s`: Seed (for reproducibility, always use -s 123)
- `@@`: Placeholder for input file

**Recommended Settings for Reproducibility**:
```bash
afl-fuzz -i corpus -o findings -s 123 -t 5000 target_binary @@
```

### Phase 4: Crash Analysis (Triage)

**1. Reproduce Crash**
```bash
./target_binary crash_sample_file
```

**2. Analyze with GDB**
```bash
gdb --args ./target_binary crash_sample_file
(gdb) run
(gdb) backtrace
(gdb) info registers
```

**3. Check Sanitizer Output**
```bash
ASAN_OPTIONS=symbolize=1 ./target_binary crash_sample_file
```

**4. Document Findings**
- Note exact crash type (segmentation fault, use-after-free, etc.)
- Identify vulnerable function
- Determine if it matches known CVE
- Create minimal PoC (Proof of Concept)

## Instrumentation Methods

### Method 1: afl-clang-fast (Standard)

**Usage**: Exercises 1, 3, 6, 7

**Characteristics**:
- Basic coverage-guided instrumentation
- Compatible with LLVM
- Reasonable performance overhead
- Used as baseline for comparison

**Compilation**:
```bash
export CC=afl-clang-fast
export CXX=afl-clang-fast++
./configure
make
```

### Method 2: afl-clang-lto (Recommended)

**Usage**: Exercises 2, 5

**Characteristics**:
- Link-Time Optimization instrumentation
- Collision-free (better than afl-clang-fast)
- Slightly higher compile-time cost
- Better fuzzing results and speed
- Requires LLVM 11+

**Compilation**:
```bash
export CC=afl-clang-lto
export CXX=afl-clang-lto++
./configure
make
```

**When to Use**:
- When fuzzing libraries (Exercise 2)
- When performance matters (Exercise 5)
- When higher instrumentation quality needed

### Method 3: QEMU Mode

**Usage**: Exercise 8 (closed-source)

**Characteristics**:
- Binary-level instrumentation
- No source code required
- Works with proprietary software
- Lower performance than source-level instrumentation

**Setup**:
```bash
cd AFLplusplus/qemu_mode
./build_qemu_support.sh
```

**Usage**:
```bash
afl-fuzz -Q -i corpus -o findings binary @@
```

### Method 4: DynamoRIO (Windows)

**Usage**: Exercise 9 (Windows)

**Characteristics**:
- Windows binary instrumentation
- Uses dynamic instrumentation
- Requires DynamoRIO installation
- For WinAFL fuzzing

**Setup**: Integrated with WinAFL package

### Method 5: Fuzzilli (JavaScript)

**Usage**: Exercise 10 (JavaScript engines)

**Characteristics**:
- Specialized for JavaScript engines
- Generates valid JavaScript syntax
- Understands V8 semantics
- Better than generic mutation for JS

**Usage**:
```bash
./Fuzzilli --worker-type=AFL -i corpus -o findings
```

## Sanitizer Integration

### AddressSanitizer (ASan)

**Usage**: Exercise 3, optional in 5-10

**Purpose**: Detect memory errors (heap overflows, use-after-free, etc.)

**Compilation**:
```bash
export CFLAGS="-fsanitize=address -g"
export LDFLAGS="-fsanitize=address"
./configure
make
```

**Execution**:
```bash
export ASAN_OPTIONS=symbolize=1:abort_on_error=1
afl-fuzz -i corpus -o findings target_binary @@
```

**Output**:
```
=================================================================
==12345==ERROR: AddressSanitizer: heap-buffer-overflow on ...
    #0 0x... in vulnerable_function
    #1 0x... in caller_function
    ...
```

**Advantages**:
- Detects memory errors before crash
- Provides precise error location
- Correlates crashes more reliably
- Helps identify vulnerability type

## Code Coverage Analysis

### LCOV (Coverage Measurement)

**Usage**: Exercise 4

**Purpose**: Measure what code paths AFL++ explored

**Compilation**:
```bash
export CFLAGS="--coverage -g"
export LDFLAGS="--coverage"
./configure
make
```

**Measurement**:
```bash
# Before fuzzing
lcov --directory . --zerocounters

# Run fuzzer
afl-fuzz -i corpus -o findings target_binary @@

# After fuzzing
lcov --directory . --capture --output-file coverage.info
genhtml coverage.info --output-directory html_report
```

**Interpretation**:
- Identify untested code paths
- Understand fuzzer effectiveness
- Improve seed corpus coverage
- Optimize target selection

## Parallel Fuzzing

### Master/Slave Architecture

**Usage**: Exercise 5

**Purpose**: Distribute fuzzing across multiple CPU cores

**Setup**:
```bash
# Master instance
afl-fuzz -i corpus -o findings -s 123 target_binary @@

# Slave instance 1
afl-fuzz -i corpus -o findings -s 124 -S slave1 target_binary @@

# Slave instance 2
afl-fuzz -i corpus -o findings -s 125 -S slave2 target_binary @@
```

**Characteristics**:
- Master explores broadly
- Slaves explore specific paths
- Results synchronized in findings directory
- Useful for large/slow targets

**Efficiency Gains**:
- 2-3x speedup with 4 instances (diminishing returns)
- Each instance uses different random seed
- Increases likelihood of finding bugs

## Persistent Mode

### High-Speed Fuzzing

**Usage**: Exercise 6

**Purpose**: Avoid process restart overhead for interactive apps

**How It Works**:
1. Target reads input in-memory
2. Processes input without exiting
3. AFL++ reuses process for next input
4. 10-50x faster than fork-based fuzzing

**Implementation Example**:
```c
int main(int argc, char *argv[]) {
    // Initialization code
    init();

    // Persistent loop
    while (__AFL_LOOP(1000)) {
        // Read input from stdin or shared memory
        size_t len = read_input();

        // Process input
        process_data(input_buffer, len);

        // Reset state if needed
        cleanup_iteration();
    }

    return 0;
}
```

**Compile with AFL aware macros**:
```bash
export CC=afl-clang-fast
gcc -o target target.c
```

## Fuzzing Dictionaries

### Grammar-Aware Input Generation

**Usage**: Exercise 5

**Purpose**: Guide AFL++ to generate valid structured inputs

**Format** (dictionary file):
```
# Comments start with #
keyword1="value1"
keyword2="value2"
...
```

**Example for XML fuzzing**:
```
attr_start="<"
attr_end=">"
tag_open="<tag"
tag_close="</tag>"
quote="\""
equals="="
```

**Usage**:
```bash
afl-fuzz -i corpus -o findings -x dictionary.txt target_binary @@
```

**Benefits**:
- Reduces time to valid inputs
- Improves mutation effectiveness
- Targets specific input grammar
- Accelerates bug discovery

## Selective/Partial Instrumentation

### Targeted Instrumentation

**Usage**: Exercise 7

**Purpose**: Instrument only relevant code, skip third-party libraries

**Implementation**:
```bash
# AFL_LLVM_SKIP_NEVERZERO=1 for faster but less precise
# AFL_LLVM_MAP_SIZE for custom coverage map

# Compile specific files with instrumentation
afl-clang-fast -c mycode.c -o mycode.o

# Compile third-party without instrumentation
gcc -c thirdparty.c -o thirdparty.o

# Link together
gcc -o target mycode.o thirdparty.o -lz -lm
```

**Rationale**:
- Reduces overhead
- Focuses on vulnerable code
- Avoids instrumenting unmaintainable code
- Improves fuzzing speed

## Standard Workflow by Exercise

### Exercise 1: Basic Fuzzing
1. Compile Xpdf with afl-clang-fast
2. Create PDF seed corpus
3. Run single-instance fuzzing
4. Triage crashes with GDB

### Exercise 2: Library Fuzzing
1. Build libexif with afl-clang-lto
2. Compile image processing app with instrumentation
3. Create EXIF sample corpus
4. Run fuzzing
5. Debug with Eclipse IDE

### Exercise 3: Memory Error Detection
1. Compile TCPdump with ASan + afl-clang-fast
2. Create packet sample corpus
3. Run fuzzing with ASAN_OPTIONS set
4. Analyze sanitizer output

### Exercise 4: Coverage Analysis
1. Compile LibTIFF with coverage flags
2. Create TIFF image corpus
3. Run fuzzing
4. Generate LCOV report
5. Analyze coverage gaps

### Exercise 5: Parallelization
1. Compile LibXML2 with afl-clang-lto
2. Create XML dictionary and corpus
3. Run master + 3-4 slave instances
4. Monitor synchronized results
5. Triage unique crashes

### Exercise 6: Persistent Mode
1. Modify GIMP code for persistent fuzzing
2. Compile with afl-clang-fast
3. Run persistent fuzzer
4. Compare speed vs traditional fuzzing

### Exercise 7: Selective Instrumentation
1. Configure VLC build system
2. Selectively compile media parsing code
3. Create media file corpus
4. Run optimized fuzzer

### Exercise 8: QEMU Mode
1. Build AFL++ QEMU support
2. No recompilation of Adobe Reader
3. Run QEMU-mode fuzzing
4. Use QASAN for sanitizer support

### Exercise 9: Windows Fuzzing
1. Download WinAFL
2. Install DynamoRIO
3. Build 7-Zip harness
4. Run WinAFL on Windows system

### Exercise 10: JavaScript Fuzzing
1. Build Fuzzilli
2. Compile V8 JavaScript engine
3. Configure Fuzzilli for AFL++
4. Run JavaScript test generation

## Best Practices

### Reproducibility

**Always use fixed seeds**:
```bash
afl-fuzz -i corpus -o findings -s 123 target_binary @@
```

**Rationale**: Makes fuzzing results consistent and debuggable

### Target Preparation

**Strip unnecessary debugging symbols** (after building):
```bash
strip target_binary
```

**Use consistent compiler flags**:
- `-O0`: Preserve original code for debugging
- `-g`: Include debug symbols
- Avoid aggressive optimizations that hide bugs

### Seed Corpus Quality

**Effective seed corpus characteristics**:
- 10-100 files (fewer is often better)
- Minimal file sizes (< 10KB each)
- Diverse content covering different code paths
- All files valid for the target

### Memory and Time Limits

**Configure appropriately**:
```bash
# Generous for slow targets
afl-fuzz -m 2048 -t 10000 ...

# Tight for fast targets
afl-fuzz -m 50 -t 1000 ...
```

### Monitoring Fuzzing Progress

**AFL++ UI shows**:
- Speed: execs/sec (target 100-1000+)
- Coverage: unique paths found
- Crashes: distinct crash types
- Uniques: unique crashing inputs

**When to stop**:
- Found target vulnerability
- No new crashes in hours
- Coverage plateau
- Diminishing returns observed

## Common Issues and Solutions

| Issue | Cause | Solution |
|-------|-------|----------|
| Slow fuzzing (<50 execs/sec) | Timeout too short | Increase `-t` value |
| Crashes on startup | Wrong arguments | Check `@@` placeholder usage |
| Memory exhaustion | Seed file too large | Minimize corpus files |
| No coverage | Wrong instrumentation | Verify compiler used |
| Stuck at specific input | Infinite loop | Add timeout, use persistent mode |
| Duplicate crashes | Same vulnerability, different input | Triage carefully |

## Security Considerations

### Responsible Disclosure

- Report vulnerabilities to project maintainers
- Follow GitHub Security Lab guidelines
- Do not publicly disclose before fix
- Give 90-day disclosure window

### Vulnerability Assessment

- Confirm vulnerability is real (not false positive)
- Test on unmodified target version
- Document exact reproduction steps
- Provide minimal PoC code

## Tool Versions and Compatibility

### Recommended Environment

```
OS: Ubuntu 20.04.2 LTS
Kernel: Linux 5.4+
GCC: 9.3+
LLVM: 10+
AFL++: Latest from GitHub
Python: 3.8+
```

### Version-Specific Notes

- **AFL++**: Rapidly evolving; newer versions recommended
- **LLVM**: Minimum version 10 for LTO mode
- **AddressSanitizer**: Built into LLVM/Clang
- **LCOV**: Compatible with GCC instrumentation

## Performance Optimization

### Fuzzing Speed Goals

| Exercise | Target Speed | Notes |
|----------|--------------|-------|
| 1 (Xpdf) | 100-300 execs/sec | PDF parsing efficient |
| 2 (libexif) | 500-2000 execs/sec | Library fuzzing fast |
| 3 (TCPdump) | 200-500 execs/sec | ASan overhead |
| 4 (LibTIFF) | 300-1000 execs/sec | Coverage overhead |
| 5 (LibXML2) | 1000+ execs/sec | Per-instance speed |
| 6 (GIMP) | 5000+ execs/sec | Persistent mode |
| 7 (VLC) | 100-300 execs/sec | Complex target |
| 8 (Adobe) | 50-100 execs/sec | QEMU overhead |
| 9 (7-Zip) | 100-500 execs/sec | Platform variance |
| 10 (V8) | 200-500 execs/sec | JS complexity |

### Optimization Techniques

1. **Reduce timeout** (if target doesn't hang)
2. **Minimize seed corpus** (remove redundant files)
3. **Use persistent mode** (for interactive apps)
4. **Parallelize** (distribute across cores)
5. **Skip unimportant code** (partial instrumentation)
6. **Use LTO** (collision-free instrumentation)

---

**Last Updated**: January 2026
**Standards Version**: 1.0
**Fuzzing101 Alignment**: All exercises follow these standards
