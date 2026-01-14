# Fuzzing101 - Learning Roadmap

## Overview

This roadmap guides learners from fuzzing basics to advanced specialization across 10 exercises. Each stage builds upon previous knowledge, with clear prerequisites and learning outcomes.

## Complete Learning Path

```
BEGINNER → INTERMEDIATE → ADVANCED → SPECIALIZED
(Ex 1-3)   (Ex 4-5)      (Ex 6-7)   (Ex 8-10)

Time: 50-60 hours total
Difficulty: ★★★ (moderate to challenging)
```

---

## Stage 1: Foundations (Exercises 1-3, ~10 hours)

### Goal
Master basic fuzzing concepts, compilation techniques, and crash analysis using AFL++.

### Exercise 1: Xpdf (2 hours) ⭐ START HERE

**What You Learn**:
- Install AFL++ from source
- Compile target with afl-clang-fast
- Run afl-fuzz with simple configuration
- Triage crashes with GDB
- Understand stack overflow vulnerability (CVE-2019-13288)

**Key Concepts**:
- Instrumentation basics
- File-based fuzzing
- GDB debugging workflow
- AFL++ status interpretation

**Prerequisites**:
- Linux command-line comfort
- GDB basics helpful (not required)

**Time**: 120 minutes
- Setup & download: 20 min
- Build target: 30 min
- Create corpus: 10 min
- Fuzzing: 30 min
- Crash analysis: 30 min

**Success Criteria**:
- [ ] AFL++ compiles successfully
- [ ] Xpdf builds with instrumentation
- [ ] AFL++ runs for 5+ minutes
- [ ] At least 1 crash discovered
- [ ] Crash reproduced with GDB
- [ ] CVE-2019-13288 understood

**Next**: Exercise 2 (once comfortable with Exercise 1)

---

### Exercise 2: libexif (6 hours)

**What You Learn**:
- Fuzz libraries (not just standalone apps)
- Use afl-clang-lto (better instrumentation)
- Collision-free coverage feedback
- Eclipse IDE for crash debugging
- Triage heap overflows and OOB reads

**Key Concepts**:
- Library wrapper/harness creation
- LTO instrumentation benefits
- Eclipse IDE integration
- Multiple vulnerability types
- EXIF format basics

**Prerequisites**:
- ✅ Exercise 1 completed
- Understanding of AFL++ basics
- Familiarity with compiler flags

**Time**: 360 minutes (6 hours)
- Research libexif: 30 min
- Create harness: 60 min
- Build with afl-clang-lto: 30 min
- Create EXIF corpus: 30 min
- Fuzzing: 120 min
- Crash analysis: 90 min

**Success Criteria**:
- [ ] libexif compiles with afl-clang-lto
- [ ] Test harness works with sample EXIF files
- [ ] Fuzz at least 200+ execs/sec
- [ ] Multiple crashes discovered
- [ ] CVE-2009-3895 (heap overflow) triaged
- [ ] CVE-2012-2836 (OOB read) triaged
- [ ] Eclipse IDE used for at least one crash

**Key Insights**:
- afl-clang-lto provides better coverage feedback
- Library fuzzing requires custom harness
- Different crash types need different analysis
- EXIF format understanding helps seed corpus

**Next**: Exercise 3 (now ready for memory error detection)

---

### Exercise 3: TCPdump (4 hours)

**What You Learn**:
- Enable AddressSanitizer (ASan) instrumentation
- Understand memory errors (heap overflow, use-after-free)
- Detect bugs before they crash
- Interpret ASan error messages
- Analyze packet parsing vulnerabilities

**Key Concepts**:
- Sanitizer instrumentation
- Shadow memory checks
- Memory error types (heap vs stack)
- ASan error reports
- Packet parsing logic

**Prerequisites**:
- ✅ Exercise 1 & 2 completed
- Understanding of memory management
- Comfortable with C/C++ basics

**Time**: 240 minutes (4 hours)
- Download and build: 30 min
- Enable ASan: 15 min
- Create packet corpus: 30 min
- Fuzzing with ASan: 90 min
- Crash analysis: 45 min

**Success Criteria**:
- [ ] TCPdump compiles with ASan
- [ ] ASAN_OPTIONS configured correctly
- [ ] Fuzzing produces ASan output
- [ ] CVE-2017-13028 (buffer overflow) triggered
- [ ] Error report interpreted correctly
- [ ] Vulnerability understood

**Key Insights**:
- ASan detects bugs faster than crashes
- Memory error reports are precise
- ASan overhead ~2x slowdown acceptable
- Sanitizers catch subtle memory errors

**Foundation Skills Mastered**:
- ✅ Compilation with instrumentation
- ✅ AFLpp fuzzing workflow
- ✅ Crash triage and debugging
- ✅ Memory error detection
- ✅ Three different target types (app, library, CLI)

**Checkpoint**: Ready for intermediate fuzzing techniques

---

## Stage 2: Intermediate Techniques (Exercises 4-5, ~6 hours)

### Goal
Learn code coverage analysis, optimization techniques, and parallel fuzzing for improved bug discovery.

### Exercise 4: LibTIFF (3 hours)

**What You Learn**:
- Measure code coverage with LCOV
- Understand coverage metrics
- Generate HTML coverage reports
- Optimize seed corpus based on coverage
- Identify unexplored code paths

**Key Concepts**:
- GCC coverage instrumentation
- Code coverage metrics
- LCOV workflow
- Coverage visualization
- Coverage-guided optimization

**Prerequisites**:
- ✅ Stage 1 (Ex 1-3) completed
- Understanding of code paths
- Graph/report interpretation

**Time**: 180 minutes (3 hours)
- Setup coverage: 30 min
- Build and fuzz: 60 min
- Generate report: 15 min
- Analyze coverage: 45 min
- Optimize corpus: 30 min

**Success Criteria**:
- [ ] LibTIFF compiles with coverage flags
- [ ] Coverage data collected during fuzzing
- [ ] LCOV generates HTML report
- [ ] Coverage map analyzed
- [ ] Corpus optimized based on coverage
- [ ] CVE-2016-9297 discovered

**Key Insights**:
- Code coverage shows fuzzer effectiveness
- Many crashes near coverage boundaries
- Corpus minimization improves efficiency
- Coverage plateau indicates diminishing returns

**Next**: Exercise 5 (now ready for parallelization)

---

### Exercise 5: LibXML2 (3 hours)

**What You Learn**:
- Create fuzzing dictionaries for grammar-based inputs
- Parallelize fuzzing with master/slave architecture
- Distribute work across multiple cores
- Synchronize results between instances
- Optimize for complex file formats

**Key Concepts**:
- Dictionary design
- Master/slave fuzzing
- Synchronization
- Core utilization
- XML format basics

**Prerequisites**:
- ✅ Stage 1 (Ex 1-3) completed
- Basic understanding of XML
- Multi-core system (4+ cores recommended)

**Time**: 180 minutes (3 hours)
- Create dictionary: 30 min
- Build target: 30 min
- Setup parallel fuzzing: 30 min
- Run fuzzing: 45 min
- Crash analysis: 15 min

**Success Criteria**:
- [ ] Dictionary created with relevant tokens
- [ ] Master instance runs smoothly
- [ ] 2-4 slave instances started
- [ ] Results synchronized correctly
- [ ] Speed improvement measured (2-3x expected)
- [ ] CVE-2017-9048 triggered by parallel fuzzing

**Key Insights**:
- Dictionaries guide mutation effectively
- Parallel fuzzing finds bugs faster
- Slave instances explore different paths
- Synchronization prevents redundant work
- Not all targets benefit equally from parallelization

**Intermediate Skills Mastered**:
- ✅ Code coverage measurement and analysis
- ✅ Fuzzing dictionary creation
- ✅ Parallel fuzzing setup and management
- ✅ Result analysis across instances
- ✅ Performance optimization

**Checkpoint**: Ready for advanced optimization techniques

---

## Stage 3: Advanced Techniques (Exercises 6-7, ~13 hours)

### Goal
Master specialized fuzzing modes and handle complex real-world targets with custom instrumentation strategies.

### Exercise 6: GIMP (7 hours)

**What You Learn**:
- Fuzz interactive GUI applications
- Implement persistent fuzzing mode
- Create custom fuzzing harness
- Reduce overhead via in-process fuzzing
- Handle stateful applications
- Achieve massive speed improvements (50-100x)

**Key Concepts**:
- Persistent mode architecture
- Custom harness design
- GUI application interaction
- State management
- Performance optimization

**Prerequisites**:
- ✅ Stage 1 & 2 completed
- Understanding of C code modification
- GIMP plugin/extension knowledge helpful

**Time**: 420 minutes (7 hours)
- Analyze GIMP code: 60 min
- Design harness: 60 min
- Implement __AFL_LOOP: 60 min
- Build and test: 45 min
- Fuzzing: 120 min
- Crash analysis: 45 min

**Success Criteria**:
- [ ] GIMP compiles with persistent mode
- [ ] __AFL_LOOP macro correctly used
- [ ] Persistent fuzzing runs 10x+ faster
- [ ] State cleanup prevents false crashes
- [ ] Speed improvement measured (50-100x target)
- [ ] CVE-2016-4994 discovered
- [ ] Bonus vulnerabilities found

**Key Insights**:
- Persistent mode eliminates fork/exec overhead
- Speed differences between modes dramatic
- State management critical for correctness
- GUI apps need custom harness approach
- In-process fuzzing enables advanced techniques

**Advanced Achievement**: GIMP persistent mode mastery

---

### Exercise 7: VLC (6 hours)

**What You Learn**:
- Apply selective/partial instrumentation
- Instrument only relevant code
- Skip third-party libraries
- Create custom fuzzing harness for multimedia
- Optimize large, complex projects
- Balance coverage precision vs performance

**Key Concepts**:
- Partial instrumentation configuration
- Selective compilation
- Harness for multimedia input
- Large project handling
- Instrumentation overhead analysis

**Prerequisites**:
- ✅ Stage 1, 2, 3 (Ex 1-6) completed
- Understanding of build systems
- Media format knowledge helpful

**Time**: 360 minutes (6 hours)
- Analyze VLC build: 60 min
- Configure selective instrumentation: 60 min
- Create harness: 60 min
- Build and test: 45 min
- Fuzzing: 90 min
- Crash analysis: 45 min

**Success Criteria**:
- [ ] VLC builds with selective instrumentation
- [ ] Only media parsing code instrumented
- [ ] Third-party libs not instrumented
- [ ] Performance > 100 execs/sec
- [ ] CVE-2019-14776 discovered
- [ ] Custom harness handles media files

**Key Insights**:
- Partial instrumentation provides 2-5x speedup
- Selective approach balances coverage and speed
- Large projects require strategic instrumentation
- Skip instrumentation of unmaintainable code
- Custom harnesses essential for complex formats

**Advanced Skills Mastered**:
- ✅ Persistent fuzzing mode
- ✅ Custom harness development
- ✅ Selective instrumentation
- ✅ Performance optimization
- ✅ Handling large real-world targets

**Checkpoint**: Ready for specialized tools and closed-source targets

---

## Stage 4: Specialization (Exercises 8-10, ~24 hours)

### Goal
Master specialized fuzzing tools for closed-source binaries, Windows targets, and JavaScript engines.

### Exercise 8: Adobe Reader (8 hours)

**What You Learn**:
- Fuzz closed-source binaries without source code
- Use QEMU instrumentation mode
- Understand binary-level fuzzing
- Use QASAN for sanitizer on closed-source
- Handle proprietary software dependencies
- Deal with licensing restrictions

**Key Concepts**:
- QEMU mode architecture
- Binary instrumentation
- No-source fuzzing techniques
- QASAN integration
- Proprietary software handling

**Prerequisites**:
- ✅ Stage 3 completed (Ex 1-7)
- Understanding of binary execution
- Patience for slower fuzzing

**Time**: 480 minutes (8 hours)
- Install QEMU support: 30 min
- Download Adobe Reader: 15 min
- Setup QEMU mode: 45 min
- Create harness: 60 min
- Build corpus: 30 min
- Fuzzing: 200 min
- Analysis: 100 min

**Success Criteria**:
- [ ] QEMU mode builds successfully
- [ ] Adobe Reader runs under QEMU
- [ ] Fuzzing proceeds at 50-100 execs/sec
- [ ] Multiple crashes discovered
- [ ] QASAN detects memory errors
- [ ] Closed-source target fuzzing mastered

**Key Insights**:
- QEMU instrumentation ~10x slower than source
- Works without any target recompilation
- Binary instrumentation has lower accuracy
- QASAN provides partial sanitizer support
- Essential skill for production software fuzzing

**Specialized Achievement**: Closed-source fuzzing expert

---

### Exercise 9: 7-Zip (8 hours) - Windows Fuzzing

**What You Learn**:
- Fuzz Windows applications
- Use WinAFL for Windows fuzzing
- Integrate DynamoRIO for instrumentation
- Understand Windows-specific issues
- Adapt techniques for different platform
- Handle Windows GUI and API

**Key Concepts**:
- WinAFL architecture
- DynamoRIO instrumentation
- Windows exception handling
- Cross-platform fuzzing strategies
- Windows dependency management

**Prerequisites**:
- ✅ Stage 3 completed (Ex 1-7)
- Windows system or VM
- Understanding of Windows architecture
- DynamoRIO basics

**Time**: 480 minutes (8 hours)
- Setup environment: 60 min
- Install WinAFL/DynamoRIO: 30 min
- Build 7-Zip: 60 min
- Create harness: 60 min
- Build corpus: 30 min
- Fuzzing: 150 min
- Crash analysis: 90 min

**Success Criteria**:
- [ ] WinAFL compiles on Windows
- [ ] DynamoRIO integrates correctly
- [ ] 7-Zip fuzzer runs successfully
- [ ] 50+ crashes found
- [ ] CVE-2016-2334 discovered
- [ ] Windows-specific crashes understood

**Key Insights**:
- Windows fuzzing uses different instrumentation
- Structured exception handling (SEH) different from signals
- DynamoRIO provides runtime instrumentation
- WinAFL similar workflow to AFL++
- Cross-platform vulnerability assessment

**Platform-Specific Achievement**: Windows fuzzing expertise

---

### Exercise 10: Chrome V8 (8 hours) - Final Challenge

**What You Learn**:
- Fuzz JavaScript engines
- Use Fuzzilli for specialized fuzzing
- Understand JIT compilation vulnerabilities
- Generate valid JavaScript test cases
- Work with complex compilation targets
- Master the most advanced fuzzing technique

**Key Concepts**:
- Fuzzilli architecture
- JavaScript syntax understanding
- JIT compilation issues
- V8 engine specifics
- Advanced mutation strategies

**Prerequisites**:
- ✅ All previous exercises (1-9) completed
- JavaScript basics helpful
- Complex target handling skills
- Advanced debugging ability

**Time**: 480 minutes (8 hours)
- Setup Fuzzilli: 60 min
- Build V8: 90 min
- Configure Fuzzilli: 45 min
- Create seed corpus: 30 min
- Fuzzing: 180 min
- Crash analysis: 45 min

**Success Criteria**:
- [ ] Fuzzilli builds successfully
- [ ] V8 JavaScript engine compiles
- [ ] Fuzzilli generates JavaScript
- [ ] AFL++ integration working
- [ ] CVE-2019-5847 (use-after-free) found
- [ ] JIT vulnerability understood

**Key Insights**:
- Specialized fuzzers outperform generic approaches
- JavaScript semantics guide effective mutations
- JIT introduces unique vulnerability class
- Engine-specific fuzzing crucial for JS
- Most complex target type covered

**Master Achievement**: JavaScript engine fuzzing expert

---

## Cumulative Progression

### Skills Progression Matrix

| Skill | Ex1 | Ex2 | Ex3 | Ex4 | Ex5 | Ex6 | Ex7 | Ex8 | Ex9 | Ex10 |
|-------|-----|-----|-----|-----|-----|-----|-----|-----|-----|------|
| Compilation | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | - | - | ✓ |
| GDB Debugging | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | - | ✓ |
| AFL++ Fuzzing | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | - | ✓ |
| Memory Errors | - | - | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | - | - |
| Code Coverage | - | - | - | ✓ | ✓ | ✓ | ✓ | - | - | - |
| Parallelization | - | - | - | - | ✓ | ✓ | ✓ | ✓ | - | ✓ |
| Persistent Mode | - | - | - | - | - | ✓ | ✓ | - | - | - |
| Custom Harness | - | ✓ | - | - | - | ✓ | ✓ | ✓ | ✓ | ✓ |
| Partial Instrum. | - | - | - | - | - | - | ✓ | - | - | - |
| Closed-Source | - | - | - | - | - | - | - | ✓ | - | - |
| Windows Fuzzing | - | - | - | - | - | - | - | - | ✓ | - |
| JS Engines | - | - | - | - | - | - | - | - | - | ✓ |

### Difficulty Progression

```
Exercise 1  ★★☆☆☆ (Easy)
Exercise 2  ★★★☆☆ (Medium-Easy)
Exercise 3  ★★★☆☆ (Medium-Easy)
Exercise 4  ★★★☆☆ (Medium-Easy)
Exercise 5  ★★★☆☆ (Medium-Easy)
Exercise 6  ★★★★☆ (Medium-Hard)
Exercise 7  ★★★★☆ (Medium-Hard)
Exercise 8  ★★★★☆ (Medium-Hard)
Exercise 9  ★★★★★ (Hard)
Exercise 10 ★★★★★ (Hard)
```

### Time Distribution

```
Stage 1 (Foundations):     10 hours (Ex 1-3)
Stage 2 (Intermediate):     6 hours (Ex 4-5)
Stage 3 (Advanced):        13 hours (Ex 6-7)
Stage 4 (Specialized):     24 hours (Ex 8-10)
─────────────────────────────────────
TOTAL:                     53 hours
```

---

## Learning Outcomes Summary

### After Completing All 10 Exercises

**Technical Skills**:
- Master AFL++ and variants (clang-fast, clang-lto, QEMU, DynamoRIO)
- Proficient with memory sanitizers (ASan, QASAN)
- Implement persistent fuzzing mode
- Create custom fuzzing harnesses
- Measure and analyze code coverage
- Parallelize fuzzing effectively
- Fuzz diverse target types (CLI, library, GUI, binary, cross-platform)

**Vulnerability Assessment**:
- Find real vulnerabilities in production software
- Triage and analyze crashes effectively
- Understand multiple vulnerability types
- Create PoC code for vulnerabilities
- Communicate findings responsibly

**Target Specialization**:
- Open-source CLI applications
- System libraries
- GUI applications
- Closed-source binaries
- Windows software
- JavaScript engines

**Problem-Solving**:
- Design effective seed corpora
- Optimize fuzzer performance
- Debug complex crashes
- Adapt techniques for different targets
- Troubleshoot fuzzing issues

---

## Self-Assessment Checkpoints

### After Exercise 3 (Foundations)
- [ ] Can compile targets with instrumentation
- [ ] Can run AFL++ and interpret results
- [ ] Can debug crashes with GDB
- [ ] Understand memory errors
- [ ] Ready for intermediate techniques

### After Exercise 5 (Intermediate)
- [ ] Can measure code coverage
- [ ] Can create fuzzing dictionaries
- [ ] Can parallelize fuzzing
- [ ] Understand fuzzing optimization
- [ ] Ready for advanced techniques

### After Exercise 7 (Advanced)
- [ ] Can implement persistent mode
- [ ] Can create custom harnesses
- [ ] Can selectively instrument code
- [ ] Can optimize complex targets
- [ ] Ready for specialized tools

### After Exercise 10 (Master)
- [ ] Can fuzz any type of target
- [ ] Expert in multiple fuzzing tools
- [ ] Can handle real-world challenges
- [ ] Ready for independent fuzzing research

---

## Recommended Study Pace

### Intensive (2 weeks)
- 3-4 hours per day
- Complete 10 exercises
- Deep technical learning
- Requires focused time

### Moderate (4-6 weeks)
- 1-2 hours per day
- 2-3 exercises per week
- Balanced learning
- Sustainable pace

### Leisurely (3 months+)
- 1 hour per day
- 1-2 exercises per week
- Flexible scheduling
- Deep reflection time

---

## Next Steps After Fuzzing101

### Continue Learning
- **AFL++ Documentation**: Advanced features and optimization
- **LLVM Instrumentation**: Custom instrumentation techniques
- **Kernel Fuzzing**: syzkaller and kernel vulnerability discovery
- **Protocol Fuzzing**: libFuzzer and grammar-based fuzzing
- **Hardware Fuzzing**: QEMU system emulation

### Practical Projects
- Fuzz open-source projects of interest
- Contribute vulnerability reports
- Develop specialized fuzzers
- Create fuzzing infrastructure

### Career Path
- Security Research
- Vulnerability Assessment
- Red Team Operations
- Bug Bounty Programs
- Security Tool Development

---

**Last Updated**: January 2026
**Roadmap Version**: 1.0
**Total Duration**: 50-60 hours for complete mastery
