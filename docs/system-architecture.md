# Fuzzing101 - System Architecture and Fuzzing Process

## Overview

This document explains how fuzzing works in Fuzzing101, from the high-level fuzzing loop to the specific architectural decisions in AFL++ that make effective vulnerability discovery possible.

## The Fuzzing Loop (High Level)

The fuzzing process follows a continuous cycle:

```
┌─────────────────────────────────────────────────┐
│                 START                           │
│          (Initialization Phase)                 │
│  Load seeds, setup instrumentation, init AFL   │
└────────────────┬────────────────────────────────┘
                 │
                 ↓
┌─────────────────────────────────────────────────┐
│         SELECT SEED INPUT FROM QUEUE            │
│  Pick input from corpus prioritized by coverage │
└────────────────┬────────────────────────────────┘
                 │
                 ↓
┌─────────────────────────────────────────────────┐
│         MUTATE INPUT (Mutation Phase)           │
│  Apply bit flips, byte flips, arithmetic ops   │
│  Havoc mode, dictionary-based mutations        │
└────────────────┬────────────────────────────────┘
                 │
                 ↓
┌─────────────────────────────────────────────────┐
│      EXECUTE TARGET (Execution Phase)          │
│  Run instrumented binary with mutated input     │
│  Collect code coverage via instrumentation      │
│  Monitor for crashes/hangs                      │
└────────────────┬────────────────────────────────┘
                 │
                 ↓
        ┌────────┴────────┐
        │                 │
        ↓                 ↓
   CRASH? ──Yes──→ TRIAGE & SAVE ─→ STORE IN crashes/
        │                             (unique crash)
        │
       No
        │
        ↓
┌─────────────────────────────────────────────────┐
│     ANALYZE COVERAGE (Feedback Phase)          │
│  Compare execution path to known coverage      │
│  Identify new code blocks executed             │
└────────────────┬────────────────────────────────┘
                 │
                 ↓
        ┌────────┴────────┐
        │                 │
        ↓                 ↓
   NEW COVERAGE? ──Yes──→ ADD TO QUEUE
        │                 (prioritize new paths)
        │
       No
        │
        ↓
┌─────────────────────────────────────────────────┐
│     REPEAT OR STOP CONDITION?                  │
│  Stop if timeout reached, queue empty, or user  │
│  Otherwise, select next seed and iterate        │
└────────────────┬────────────────────────────────┘
                 │
                 ├─→ Continue Loop ──→ Back to SELECT
                 │
                 └─→ Stop ───→ Report Results
```

## AFL++ Component Architecture

AFL++ consists of several interconnected components:

```
┌──────────────────────────────────────────────────────────┐
│                    AFL++ COMPONENTS                       │
├──────────────────────────────────────────────────────────┤
│                                                           │
│  ┌────────────────────────────────────────────────────┐  │
│  │  INSTRUMENTATION LAYER (Compile-Time)             │  │
│  ├────────────────────────────────────────────────────┤  │
│  │  - afl-clang-fast: LLVM passes for coverage track │  │
│  │  - afl-clang-lto: Link-time instrumentation       │  │
│  │  - QEMU mode: Binary instrumentation (no source)  │  │
│  │  - DynamoRIO: Dynamic Windows instrumentation     │  │
│  │  Result: Instrumented binary that reports edge    │  │
│  │          coverage to shared memory                │  │
│  └────────────────────────────────────────────────────┘  │
│                                                           │
│  ┌────────────────────────────────────────────────────┐  │
│  │  MUTATION ENGINE (Runtime)                         │  │
│  ├────────────────────────────────────────────────────┤  │
│  │  - Random bit flips (1 to 16 bits)               │  │
│  │  - Random byte flips (1 to 4 bytes)              │  │
│  │  - Interesting values (0xFF, 0x0000, etc.)       │  │
│  │  - Dictionary-based mutations (custom tokens)     │  │
│  │  - Havoc mode (random chaos, combines techniques) │  │
│  │  - Crossover (combine two inputs)                 │  │
│  │  Result: Mutated test case sent to target         │  │
│  └────────────────────────────────────────────────────┘  │
│                                                           │
│  ┌────────────────────────────────────────────────────┐  │
│  │  COVERAGE FEEDBACK SYSTEM                          │  │
│  ├────────────────────────────────────────────────────┤  │
│  │  - Instrumented target writes edge coverage       │  │
│  │  - AFL++ reads coverage map from shared memory    │  │
│  │  - Compares with previously seen coverage        │  │
│  │  - Identifies new execution paths                │  │
│  │  - Calculates crash distance metrics              │  │
│  │  Result: Prioritization of interesting inputs     │  │
│  └────────────────────────────────────────────────────┘  │
│                                                           │
│  ┌────────────────────────────────────────────────────┐  │
│  │  QUEUE MANAGEMENT & SCHEDULING                     │  │
│  ├────────────────────────────────────────────────────┤  │
│  │  - Maintain queue of test cases                   │  │
│  │  - Prioritize by coverage potential               │  │
│  │  - Track execution count per case                 │  │
│  │  - Implement timeout and resource limits          │  │
│  │  - Manage parent/child relationships               │  │
│  │  Result: Efficient exploration of input space      │  │
│  └────────────────────────────────────────────────────┘  │
│                                                           │
│  ┌────────────────────────────────────────────────────┐  │
│  │  CRASH DETECTION & STORAGE                         │  │
│  ├────────────────────────────────────────────────────┤  │
│  │  - Monitor exit code and signals                  │  │
│  │  - Detect segmentation faults                     │  │
│  │  - Detect assertion failures                      │  │
│  │  - Handle timeouts (hangs)                        │  │
│  │  - Deduplicate crashes by execution signature     │  │
│  │  Result: crashes/ directory with unique crashes   │  │
│  └────────────────────────────────────────────────────┘  │
│                                                           │
└──────────────────────────────────────────────────────────┘
```

## Data Flow in Instrumentation

When a binary is compiled with AFL++ instrumentation:

```
SOURCE CODE
    │
    ↓
┌─────────────────────┐
│  afl-clang-fast     │  ← Add instrumentation LLVM passes
│  (Compiler)         │
└────────┬────────────┘
         │
         ↓
INSTRUMENTED BINARY
    │
    ├── Main code (original)
    │
    ├── Instrumentation code (AFL additions):
    │   └─ Edge coverage tracking
    │   └─ Shared memory communication
    │   └─ CRC feedback hash
    │
    └─ Linked with AFL runtime library

EXECUTION:
    │
    Input File ──→ Instrumented Binary
                       │
                       ├─ Execute target code
                       │
                       ├─ Coverage tracking:
                       │  │
                       │  ├─ Record each edge executed
                       │  │  (transition: block A → block B)
                       │  │
                       │  ├─ Write to shared memory map
                       │  │  (4MB buffer by default)
                       │  │
                       │  └─ CRC of coverage combined
                       │     (hash of all edges)
                       │
                       ├─ Monitor signals/exit codes
                       │
                       └─ Return to AFL++

AFL++ FEEDBACK:
    │
    ├─ Read coverage map from shared memory
    │
    ├─ Compare with previous executions
    │   │
    │   ├─ Same coverage? ────→ Not interesting
    │   │
    │   └─ New coverage? ────→ Add to queue
    │
    ├─ Detect crashes
    │   │
    │   ├─ SIGSEGV (crash)
    │   ├─ SIGABRT (assertion)
    │   ├─ SIGBUS (bus error)
    │   └─ Timeout (hang)
    │
    └─ Save crash input to crashes/ directory
```

## Exercise-Specific Architectural Decisions

### Exercise 1: Basic Coverage-Guided Fuzzing

**Architecture**:
```
Xpdf Source Code
       ↓
[afl-clang-fast]
       ↓
Instrumented Xpdf Binary ──→ PDF Input
                               ↓
                          [Mutual Instrumentation]
                               ↓
                          Coverage Feedback
                               ↓
                          Queue Management
                               ↓
                        Crash Detection
```

**Key Components**:
- Single fuzzer instance
- File-based input (PDF files)
- Fork-based execution
- GDB for crash analysis

---

### Exercise 2: Library Fuzzing with LTO

**Architecture**:
```
libexif Source
     ↓
[afl-clang-lto]
     ↓
libexif.a (instrumented)
     │
     └─→ Test Harness (ecif tool)
            ↓
            [afl-clang-lto]
            ↓
     Test Binary ───→ EXIF Input
                         ↓
                    [Collision-free Coverage]
                         ↓
                    Better feedback quality
```

**Advantages of LTO**:
- Link-time analysis prevents edge count collisions
- More accurate coverage map
- Better mutation guidance

---

### Exercise 3: Memory Error Detection

**Architecture**:
```
TCPdump Source Code
         ↓
[afl-clang-fast + ASAN instrumentation]
         ↓
Instrumented TCPdump (with ASan runtime)
         ↓
Packet Input
         ├─ Normal execution
         ├─ AddressSanitizer shadow memory checks
         │  └─ Detects: heap overflow, UAF, OOB read
         └─ AFL++ coverage tracking
```

**Shadow Memory Mechanism**:
```
Normal Memory:     0xDEADBEEF
                        │
Shadow Memory Map: 0xDEADBEEF/8
                        │
                   [0: allocated]
                   [1: freed]
                   [2: overflow]

On every memory access:
- Check shadow byte status
- If error: SIGABRT with detailed report
- AFL++ detects crash → save input
```

---

### Exercise 4: Coverage Analysis

**Architecture**:
```
LibTIFF Source Code
         ↓
[GCC with --coverage flags]
         ↓
Instrumented TIFF Binary
+ .gcno/.gcda instrumentation
         ↓
Fuzzing Run (afl-fuzz)
         │
         └─ Collects .gcda files
            (execution counters per basic block)
         │
         ↓
[lcov --capture]
         ↓
coverage.info (raw data)
         ↓
[genhtml]
         ↓
HTML Coverage Report
(shows covered/uncovered lines)
```

**Parallel Fuzzing with Coverage**:
- Each instance collects coverage independently
- Results can be merged with lcov
- Understand fuzzer effectiveness

---

### Exercise 5: Parallel Fuzzing Architecture

**Architecture**:
```
MASTER INSTANCE:              SLAVE 1:                SLAVE 2:
afl-fuzz                      afl-fuzz                afl-fuzz
  │                             │                       │
  ├─ Broad exploration        │  Exploit slave1      │  Exploit slave2
  │                             │  variant            │  variant
  └─ Synchronization          └─ Fast specialized   └─ Fast specialized
     (merges slave results)       fuzzing               fuzzing


Shared Directory (findings/):
├─ master/
│  ├─ queue/ (master queue)
│  └─ crashes/ (master crashes)
├─ slave1/
│  ├─ queue/
│  └─ crashes/
├─ slave2/
│  ├─ queue/
│  └─ crashes/
└─ sync/ (shared discoveries)

Synchronization Flow:
Slave 1 finds crash → Save to slave1/crashes
                   → Copy to sync directory
Master polls sync → Adds to master exploration
Master finds new → Slaves pick up in next sync cycle
```

**Benefits**:
- 2-4x speed improvement
- Better bug discovery
- Fault tolerance (one instance crash doesn't stop others)

---

### Exercise 6: Persistent Fuzzing Mode

**Traditional Architecture** (fork-based):
```
Input (file)
    ↓
[fork() process]
    ↓
Load target into memory
  ├─ Initialize heap
  ├─ Load libraries
  ├─ Set up stack
    ↓
Execute once
    ↓
[exit(), AFL++ kills process]
    ↓
Next input starts from scratch
    ↓
[Repeat 1000s of times]

Overhead: ~10-50ms per input (initialization + cleanup)
```

**Persistent Mode Architecture**:
```
Target Initialization (once):
├─ Load libraries
├─ Initialize static variables
├─ Set up shared state
    ↓
[Enter persistent loop]
    ↓
Iteration 1:
├─ Read input #1
├─ Process input #1
├─ Reset dynamic state
└─ Continue to iteration 2 (NO process exit)
    ↓
Iteration 2:
├─ Read input #2
├─ Process input #2
├─ Reset dynamic state
└─ Continue to iteration 3
    ↓
[Repeat without fork/exec overhead]

Code pattern:
    while (__AFL_LOOP(1000)) {
        read_input();
        process_data();
        cleanup_state();
    }

Overhead: ~0.1ms per input (just memory reset)
Result: 50-100x faster fuzzing
```

---

### Exercise 7: Selective Instrumentation

**Architecture**:
```
VLC Source Tree:
├─ core/ (essential codecs)  ──→ Compile with instrumentation
├─ demuxers/                 ──→ Compile with instrumentation
├─ libraries/
│  ├─ ffmpeg/                ──→ Compile WITHOUT instrumentation
│  ├─ dvdread/               ──→ Compile WITHOUT instrumentation
│  └─ libmagic/              ──→ Compile WITHOUT instrumentation
└─ plugins/                  ──→ Compile with instrumentation

Result: Binary with selective instrumentation
├─ High-quality feedback from critical code
├─ Low overhead from third-party libs
└─ Faster overall fuzzing

Compile-time:
  For each file:
    gcc -c (no AFL)
    afl-clang-fast -c (with AFL)
  Link all together
```

---

### Exercise 8: QEMU Mode Architecture

**Traditional Instrumentation** (requires source):
```
Source Code → [afl-clang-fast] → Instrumented Binary
```

**QEMU Mode** (binary-level):
```
BINARY (no source, no recompilation)
    ↓
[AFL++ QEMU instrumentation layer]
    ↓
Virtual Execution Environment
├─ Intercepts CPU instructions
├─ Tracks memory access
├─ Emulates coverage tracking
│  └─ Without binary modification
    ↓
Provides similar coverage feedback
to source-level instrumentation
(slightly lower quality)

Advantages:
- Works with closed-source binaries
- No recompilation needed
- Covers all dependencies

Disadvantages:
- ~2-10x slower than source instrumentation
- Higher false positive rate
```

---

### Exercise 9: Windows Fuzzing with WinAFL

**Architecture**:
```
Windows Target Binary
      ↓
[DynamoRIO Client Library]
      ↓
Instrumentation Engine (runs on Windows)
├─ Intercepts at instruction level
├─ Tracks basic block execution
├─ Covers edge transitions
├─ Reports to WinAFL via shared memory
      ↓
WinAFL Fuzzer (Windows version of AFL++)
├─ Manages input queue
├─ Applies mutations
├─ Detects crashes (Windows SEH exceptions)
├─ Stores crashes
      ↓
Results:
├─ crashes/ (unique crash inputs)
└─ hangs/ (timeout inputs)
```

**Windows-Specific Considerations**:
- Exception handling (SEH vs signals)
- GUI application interaction
- DLL dependency management

---

### Exercise 10: JavaScript Engine Fuzzing with Fuzzilli

**Specialized Architecture** (not generic fuzzing):
```
Fuzzilli Fuzzer:
├─ Grammar-aware mutation
│  └─ Understands JavaScript syntax
├─ Semantic validity
│  └─ Generates valid JS statements
└─ V8-specific heuristics
   └─ Knows V8 implementation details
        ↓
Generated JavaScript Code
        ↓
V8 JavaScript Engine
├─ Parser (validates syntax)
├─ JIT Compiler (compiles to machine code)
├─ Garbage Collector
├─ Built-in functions
        ↓
[AFL++ Coverage Feedback]
        ↓
Crash Detection:
├─ Segmentation faults
├─ Assertion failures
├─ Infinite loops (with timeout)
├─ Memory exhaustion
```

**Key Difference from Generic Fuzzing**:
- Generic fuzzing: random bit flips → mostly invalid JS
- Fuzzilli: understands JS semantics → valid inputs → faster

## Memory Layout and Shared Communication

### Shared Memory Coverage Map

```
AFL++ ↔ Instrumented Binary via Shared Memory:

┌─ Shared Memory (4MB default)
│
├─ [0x00000000]: Edge coverage map
│  └─ 256 entries per edge type
│     (bit positions = edge source >> 1)
│     (combined with target >> 1)
│
├─ [Coverage Data]
│  │
│  └─ Each bit represents:
│     "Did this edge execute in this run?"
│
└─ [Checksum]
   └─ CRC of coverage = unique signature

Example:
Function A calls Function B 10 times:
├─ Edge A→B tracked each execution
├─ Coverage map updated incrementally
└─ CRC includes all edges

AFL++ Logic:
old_crc = previous_execution_crc
new_crc = current_execution_crc

if new_crc != old_crc:
    "New coverage found! Add to queue"
else:
    "Seen before, but fuzz more (maybe find crash)"
```

## Crash Detection and Deduplication

```
Target Executes:
    │
    ├─ Signal received? (SIGSEGV, SIGABRT, etc.)
    ├─ Exit code non-zero?
    ├─ Timeout exceeded?
    │
    → YES: CRASH DETECTED
    │
    └─ Check crash deduplication:
       │
       ├─ Compute crash signature
       │  └─ Based on:
       │     • Instruction pointer (crash location)
       │     • Accessing signal
       │     • Faulting address
       │
       ├─ Compare with known crashes
       │
       └─ If unique:
          └─ Save to crashes/{type}
             └─ Filename: original_input_name

Deduplication prevents:
- Flooding with same crash variants
- Wasting space on identical bugs
- Confusing triaging process
```

## Performance Metrics Architecture

AFL++ Status Screen shows:

```
┌─ Fuzzer Statistics
│
├─ cycle/iteration: How many times queue traversed
├─ execs/sec: Mutation throughput
│  │
│  └─ Target: 100-5000+ depending on exercise
│
├─ Coverage: Unique edges discovered
│  │
│  └─ Growth indicates new code paths
│
├─ Crashes: Unique crashing inputs
│  │
│  └─ Dedicated crash analysis needed
│
├─ Hangs: Timeout inputs (infinite loops)
│  │
│  └─ May indicate fuzzer stuck
│
├─ Queue: Total test cases in exploration
│  │
│  └─ Growth indicates finding interesting inputs
│
└─ Last New Path: Time since last coverage found
   │
   └─ Indicator to stop fuzzing if stuck
```

## Summary: Fuzzing Process Flow

```
┌─────────────────────────────────────────────────────┐
│  1. PREPARATION                                     │
│  Compile target with instrumentation               │
│  Create seed corpus                                │
└──────────────┬──────────────────────────────────────┘
               │
┌──────────────▼──────────────────────────────────────┐
│  2. INITIALIZATION                                  │
│  Load seeds into queue                             │
│  Set up shared memory coverage map                 │
│  Fork fuzzer process                               │
└──────────────┬──────────────────────────────────────┘
               │
┌──────────────▼──────────────────────────────────────┐
│  3. MUTATION CYCLE (Millions of iterations)         │
│  Pick input from queue                             │
│  Mutate with various strategies                    │
│  Execute instrumented target                       │
│  Collect coverage feedback                         │
│  Detect crashes                                    │
│  Update queue with new coverage                    │
└──────────────┬──────────────────────────────────────┘
               │
┌──────────────▼──────────────────────────────────────┐
│  4. CRASH TRIAGE                                    │
│  Reproduce crashes with debugger                   │
│  Analyze memory errors/stack traces                │
│  Identify vulnerability type                       │
│  Create PoC / Report                               │
└─────────────────────────────────────────────────────┘
```

---

**Last Updated**: January 2026
**Architecture Version**: 1.0
**Applies to**: All 10 exercises with exercise-specific variations
