# Fuzzing101 - Codebase Summary

## Repository Structure

```
Fuzzing101/
├── Readme.md                    # Main overview and exercise table
├── Diagram.png                  # Fuzzing loop process diagram
├── LICENSE                      # Project license
├── Resources/                   # Educational resources
│   └── SecurityLab.webp        # GitHub Security Lab logo
├── Exercise 1/                  # Xpdf - PDF viewer fuzzing
├── Exercise 2/                  # libexif - EXIF library fuzzing
├── Exercise 3/                  # TCPdump - Packet analyzer fuzzing
├── Exercise 4/                  # LibTIFF - Image library with coverage
├── Exercise 5/                  # LibXML2 - Parallel fuzzing
├── Exercise 6/                  # GIMP - Persistent mode fuzzing
├── Exercise 7/                  # VLC - Partial instrumentation
├── Exercise 8/                  # Adobe Reader - QEMU mode
├── Exercise 9/                  # 7-Zip - Windows fuzzing
├── Exercise 10/                 # Chrome V8 - JavaScript fuzzing
└── docs/                        # Documentation (this folder)
```

## Exercise Breakdown

### Exercise 1: Xpdf (2 hours)

**Target**: Xpdf 3.02 PDF viewer
**CVE**: CVE-2019-13288 (infinite recursion)
**Location**: `/Exercise 1/`

**Contents**:
- `Readme.md`: Complete step-by-step instructions (~272 lines)
- `Images/`: Screenshots of AFL++ output and GDB session
- `Solutions/`: Complete solution scripts and build commands

**Key Concepts**:
- Compile with afl-clang-fast (basic instrumentation)
- Run afl-fuzz with seed corpus
- Triage crashes with GDB debugger
- Understand stack overflow via recursion

**Tools**: afl-clang-fast, afl-fuzz, GDB, PDF sample files

---

### Exercise 2: libexif (6 hours)

**Target**: libexif 0.6.14 EXIF parsing library
**CVEs**: CVE-2009-3895 (heap buffer overflow), CVE-2012-2836 (out-of-bounds read)
**Location**: `/Exercise 2/`

**Contents**:
- `Readme.md`: Detailed fuzzing instructions (~261 lines)
- `Images/`: Eclipse IDE screenshots, crash analysis
- `Solutions/`: Build scripts for library fuzzing

**Key Concepts**:
- Fuzz libraries via wrapper application
- Use afl-clang-lto (better instrumentation than afl-clang-fast)
- Collission-free instrumentation for improved results
- Use Eclipse IDE for easier crash debugging
- EXIF image format understanding

**Tools**: afl-clang-lto, afl-fuzz, Eclipse IDE, image samples with EXIF data

---

### Exercise 3: TCPdump (4 hours)

**Target**: TCPdump 4.8.1 packet analyzer
**CVE**: CVE-2017-13028 (buffer overflow)
**Location**: `/Exercise 3/`

**Contents**:
- `Readme.md`: Instructions for sanitizer-based fuzzing (~207 lines)
- `Images/`: AddressSanitizer output examples
- `Solutions/`: Build configuration with ASan enabled

**Key Concepts**:
- Enable AddressSanitizer (ASan) for memory error detection
- Understand heap vs stack buffer overflows
- Sanitizer reports and crash correlation
- Fuzzing command-line argument parsing

**Tools**: afl-clang-fast with ASan, afl-fuzz, AddressSanitizer, ASAN_OPTIONS

---

### Exercise 4: LibTIFF (3 hours)

**Target**: LibTIFF 4.0.3 image library
**CVE**: CVE-2016-9297 (out-of-bounds write)
**Location**: `/Exercise 4/`

**Contents**:
- `Readme.md`: Coverage-focused fuzzing guide (~193 lines)
- `Images/`: LCOV coverage report screenshots
- `Solutions/`: LCOV instrumentation and visualization

**Key Concepts**:
- Measure code coverage with LCOV
- Understand coverage-guided fuzzing benefits
- Generate HTML coverage reports
- Identify code paths not yet explored
- Optimize seed corpus based on coverage

**Tools**: afl-clang-fast, afl-fuzz, LCOV, genhtml, gcov

---

### Exercise 5: LibXML2 (3 hours)

**Target**: LibXML2 2.9.1 XML parser
**CVE**: CVE-2017-9048 (invalid pointer dereference)
**Location**: `/Exercise 5/`

**Contents**:
- `Readme.md`: Advanced fuzzing techniques (~195 lines)
- `Images/`: Parallel fuzzing setup diagrams
- `Solutions/`: Dictionary files, parallel fuzzing config

**Key Concepts**:
- Create fuzzing dictionaries for grammar-based inputs
- Parallelize fuzzing with master/slave architecture
- Distribute work across multiple CPU cores
- Synchronize findings across fuzzer instances
- Fuzz complex CLI argument parsing

**Tools**: afl-clang-lto, afl-fuzz, dictionary files, parallel AFL setup

---

### Exercise 6: GIMP (7 hours)

**Target**: GIMP 2.8.16 image editor
**CVE**: CVE-2016-4994 (heap buffer overflow, plus bonus bugs)
**Location**: `/Exercise 6/`

**Contents**:
- `Readme.md`: GUI and persistent mode fuzzing (~209 lines)
- `Images/`: GIMP interface and fuzzing harness examples
- `Solutions/`: Persistent fuzzing harness code

**Key Concepts**:
- Fuzz interactive GUI applications
- Implement persistent fuzzing mode (faster than fork-based)
- Create custom fuzzing harnesses for non-CLI tools
- Reduce overhead by avoiding process restart
- Handle stateful applications

**Tools**: afl-clang-fast, persistent mode AFL, custom harness development

---

### Exercise 7: VLC (6 hours)

**Target**: VLC 2.2.1 media player
**CVE**: CVE-2019-14776 (buffer overflow)
**Location**: `/Exercise 7/`

**Contents**:
- `Readme.md`: Selective instrumentation guide (~199 lines)
- `Images/`: Build configuration and harness code
- `Solutions/`: Partial instrumentation configuration

**Key Concepts**:
- Apply partial instrumentation to large projects
- Instrument only relevant source files
- Skip third-party libraries in instrumentation
- Create fuzzing harness for complex applications
- Handle multimedia format parsing

**Tools**: afl-clang-fast, partial instrumentation, custom harness

---

### Exercise 8: Adobe Reader (8 hours)

**Target**: Adobe Reader (proprietary, closed-source)
**Location**: `/Exercise 8/`

**Contents**:
- `Readme.md`: Closed-source binary fuzzing (~219 lines)
- `Images/`: QEMU setup and output
- `Solutions/`: QEMU mode configuration

**Key Concepts**:
- Fuzz closed-source binaries without source code
- Use QEMU mode for binary instrumentation
- Handle proprietary software dependencies
- QASU (QEMU AddressSanitizer) for closed-source ASan
- Work around licensing restrictions

**Tools**: afl-qemu-mode, AFL++, QASAN, AFL_QEMU_PATCH_TYPE

---

### Exercise 9: 7-Zip (8 hours)

**Target**: 7-Zip 16.00 (Windows archiver)
**CVE**: CVE-2016-2334 (heap buffer overflow)
**Location**: `/Exercise 9/`

**Contents**:
- `Readme.md`: Windows fuzzing with WinAFL (~147 lines)
- `Images/`: WinAFL setup and crash output
- `Solutions/`: DynamoRIO configuration, build scripts

**Key Concepts**:
- Fuzz Windows applications with WinAFL
- Use DynamoRIO for Windows binary instrumentation
- Handle Windows API and library dependencies
- Adapt fuzzing for Windows GUI applications
- Cross-platform vulnerability assessment

**Tools**: WinAFL, DynamoRIO, AFL++, Windows development environment

---

### Exercise 10: Chrome V8 (8 hours) - Final Challenge

**Target**: Google Chrome V8 JavaScript engine
**CVE**: CVE-2019-5847 (use-after-free)
**Location**: `/Exercise 10/`

**Contents**:
- `Readme.md`: JavaScript engine fuzzing (~187 lines)
- `Images/`: Fuzzilli setup and crash analysis
- `Solutions/`: Fuzzilli configuration and JavaScript generation

**Key Concepts**:
- Fuzz JavaScript engines with specialized tools
- Use Fuzzilli for JavaScript test case generation
- Generate valid JavaScript syntax through mutation
- Handle JIT compilation and optimization
- Understand engine-specific vulnerability patterns
- Advanced debugging of compiled code

**Tools**: Fuzzilli, AFL++, V8 engine build, JavaScript debugging

---

## Common Exercise Structure

Each exercise directory follows a consistent pattern:

```
Exercise N/
├── Readme.md           # Complete walkthrough with instructions
├── Images/             # Screenshots and diagrams
│   └── *.png          # Visual aids for the exercise
└── Solutions/         # Optional: pre-made solutions
    ├── build.sh       # Build script with AFL instrumentation
    ├── fuzz.sh        # Fuzzing command with AFL++ options
    └── (other files)  # Additional resources
```

## Key Technical Progression

### Instrumentation Methods (Exercises 1-10)

| Method | Exercise | Purpose |
|--------|----------|---------|
| afl-clang-fast | 1, 3, 6, 7 | Standard coverage-guided instrumentation |
| afl-clang-lto | 2, 5 | Faster, collision-free instrumentation |
| QEMU mode | 8 | Binary instrumentation without source |
| DynamoRIO | 9 | Windows binary instrumentation |
| Fuzzilli | 10 | Specialized JavaScript generation |

### Sanitizer Integration (Exercises 1-10)

- **Exercise 1-2**: No sanitizer (basic fuzzing)
- **Exercise 3**: AddressSanitizer for memory errors
- **Exercise 4**: LCOV for coverage (not sanitizer)
- **Exercise 5-7**: Optional ASan with persistence
- **Exercise 8**: QASAN for closed-source
- **Exercise 9-10**: Depends on tool support

### Parallelization Techniques

- **Exercises 1-4**: Single-instance fuzzing
- **Exercise 5**: Multi-instance parallel fuzzing (master/slave)
- **Exercises 6+**: Single-instance optimization (persistent mode)

## File Organization Patterns

### Readme Files
- Written in Markdown with detailed instructions
- Include "Do it yourself!" section before solutions
- Solutions in `<details>` HTML tags for optional viewing
- Step-by-step commands for complete reproducibility
- Contact information for support

### Solution Directories
- Shell scripts for building targets
- Configuration files for tools
- Sometimes pre-built binaries or resources
- Seed corpora in `corpus/` subdirectories
- Crash samples in `crashes/` subdirectories

### Image Directories
- Screenshots of tool output
- Crash analysis visualizations
- IDE interface examples
- Fuzzing progress charts

## Common Patterns and Standards

### Build Process
1. Download and extract vulnerable software
2. Configure with AFL compiler (afl-clang-fast or afl-clang-lto)
3. Compile with appropriate sanitizers if needed
4. Install to local directory to avoid system pollution

### Fuzzing Workflow
1. Create seed corpus (sample inputs)
2. Run afl-fuzz with configuration options
3. Monitor fuzzer status through AFL UI
4. Export crashes when found
5. Triage with GDB or appropriate debugger

### Crash Analysis
1. Reproduce crash with original input
2. Analyze with GDB or AddressSanitizer output
3. Understand vulnerability type (buffer overflow, use-after-free, etc.)
4. Create minimal PoC (Proof of Concept)
5. Report to security lab if applicable

## Total Content Metrics

- **Total Exercise Files**: 10 main Readme.md files (~2,000 lines total)
- **Total Images**: 30+ screenshots across all exercises
- **Total Solutions**: 10 solution directories with scripts and corpora
- **Documentation Language**: English (original)
- **Target Scope**: Real vulnerabilities across 10 different software projects

## Learning Outcomes by Exercise

| Exercise | Fuzzing Skill | Tool Knowledge | Vulnerability Type |
|----------|---------------|-----------------|-------------------|
| 1 | Basic compilation | GDB | Stack overflow |
| 2 | Library fuzzing | Eclipse IDE, afl-clang-lto | Heap overflow, OOB read |
| 3 | ASan usage | AddressSanitizer | Buffer overflow |
| 4 | Coverage analysis | LCOV | Heap write overflow |
| 5 | Parallelization | Master/slave AFL | Invalid pointer |
| 6 | Persistent mode | Custom harness | Heap overflow |
| 7 | Selective instrumentation | Custom harness | Buffer overflow |
| 8 | Closed-source fuzzing | QEMU mode, QASAN | Proprietary |
| 9 | Windows fuzzing | WinAFL, DynamoRIO | Platform-specific |
| 10 | JS engine fuzzing | Fuzzilli | Use-after-free |

## Documentation References

- **Main README**: Overview and quick reference
- **Exercise READMEs**: Detailed step-by-step guides
- **AFL++ Documentation**: https://github.com/AFLplusplus/AFLplusplus
- **OWASP Resources**: Vulnerability classifications
- **CWE Database**: Common Weakness Enumeration
- **GitHub Security Lab**: Community support

---

**Last Updated**: January 2026
**Fuzzing101 Status**: Active educational project
**Maintenance Level**: Community maintained with GitHub Security Lab oversight
