# Fuzzing101 - Project Overview and Learning Objectives

## Project Summary

**Fuzzing101** is an educational repository that teaches fuzzing (fuzz testing) techniques through 10 hands-on exercises using AFL++ (American Fuzzy Lop). Each exercise targets real-world software with known CVEs (Common Vulnerabilities and Exposures), enabling learners to discover actual security vulnerabilities through automated testing.

### What is Fuzzing?

**Fuzz testing (fuzzing)** is an automated software testing technique that feeds programs with random/mutated input values while monitoring for exceptions, crashes, or unexpected behavior. It's one of the most effective methods for finding security vulnerabilities and software bugs.

### Key Fuzzing Concepts

**Coverage-guided evolutionary fuzzer** characteristics:
- **Evolutionary**: Mutates and evolves initial test seeds over time using selection criteria
- **Coverage-guided**: Gathers code coverage data to identify new execution paths that may reveal bugs
- **Automated**: Requires minimal human intervention once configured

## Course Structure

The course consists of 10 progressive exercises, each building on previous knowledge:

| Exercise | Target | CVEs | Time | Main Topics |
|----------|--------|------|------|------------|
| 1 | Xpdf (PDF viewer) | CVE-2019-13288 | 2 hrs | AFL basics, afl-clang-fast, GDB debugging |
| 2 | libexif (EXIF library) | CVE-2009-3895, CVE-2012-2836 | 6 hrs | afl-clang-lto, library fuzzing, Eclipse IDE |
| 3 | TCPdump (packet analyzer) | CVE-2017-13028 | 4 hrs | AddressSanitizer (ASan), memory error detection |
| 4 | LibTIFF (image library) | CVE-2016-9297 | 3 hrs | Code coverage measurement, LCOV |
| 5 | LibXML2 (XML parser) | CVE-2017-9048 | 3 hrs | Fuzzing dictionaries, parallel fuzzing, CLI arguments |
| 6 | GIMP (image editor) | CVE-2016-4994, bonus | 7 hrs | Persistent mode, interactive app fuzzing |
| 7 | VLC media player | CVE-2019-14776 | 6 hrs | Partial instrumentation, custom fuzzing harness |
| 8 | Adobe Reader (closed-source) | - | 8 hrs | QEMU mode, closed-source app fuzzing |
| 9 | 7-Zip (archiver, Windows) | CVE-2016-2334 | 8 hrs | WinAFL, Windows app fuzzing, DynamoRIO |
| 10 | Google Chrome/V8 (JavaScript) | CVE-2019-5847 | 8 hrs | Fuzzilli, JavaScript engine fuzzing |

## Learning Objectives

### By Exercise Completion

**Exercise 1-3**: Foundation
- Compile targets with instrumentation (afl-clang-fast, afl-clang-lto)
- Run AFL++ fuzzer and interpret results
- Triage crashes with GDB debugger
- Detect memory errors with AddressSanitizer

**Exercise 4-5**: Measurement & Optimization
- Measure code coverage with LCOV
- Create seed corpora and fuzzing dictionaries
- Parallelize fuzzing sessions (master/slave mode)

**Exercise 6-7**: Advanced Techniques
- Implement persistent fuzzing mode for performance
- Fuzz interactive/GUI applications
- Apply partial instrumentation to complex targets
- Create custom fuzzing harnesses

**Exercise 8-10**: Specialized Targets
- Fuzz closed-source binaries with QEMU
- Fuzz Windows applications with WinAFL
- Fuzz JavaScript engines with Fuzzilli

### Cumulative Skills

After completing all 10 exercises, you will:
1. Master AFL++ configuration and optimization
2. Find real vulnerabilities in production software
3. Understand fuzzer behavior and coverage analysis
4. Debug and triage crashes effectively
5. Adapt fuzzing strategies for different target types
6. Parallelize fuzzing for efficiency
7. Work with both open-source and closed-source targets
8. Understand deep technical concepts (ASan, instrumentation, persistent mode)

## Target Audience

- **Security researchers** learning practical vulnerability discovery
- **Developers** interested in software security and testing
- **Students** studying security or software engineering
- **Practitioners** wanting hands-on experience with industry tools

### Prerequisites

- **Required**: Basic Linux command-line skills
- **Recommended**: Basic understanding of C/C++
- **System**: Ubuntu 20.04.2 LTS (native or VM, preferably bare-metal)
- **Internet**: Required for downloading tools and targets
- **Time commitment**: 50-60 hours total (distributed across 10 exercises)

## Technical Environment

### Software Tools

- **AFL++**: Coverage-guided fuzzer (latest version)
- **GDB**: GNU Debugger for crash analysis
- **LLVM/Clang**: Compiler with instrumentation support
- **AddressSanitizer (ASan)**: Memory error detector
- **LCOV**: Code coverage visualization
- **Eclipse IDE**: Optional, for easier debugging
- **QEMU**: For closed-source binary fuzzing
- **WinAFL**: Windows fuzzing via DynamoRIO
- **Fuzzilli**: JavaScript engine fuzzer

### System Requirements

- **OS**: Ubuntu 20.04.2 LTS (tested baseline)
- **RAM**: 4GB minimum, 8GB recommended
- **Storage**: 20GB+ for exercises
- **CPU**: Multi-core recommended for parallel fuzzing
- **Hardware**: Bare-metal preferred (VMs acceptable but slower)

### Provided Resources

- Ubuntu 20.04.2 LTS VMware image (optional)
- Sample PDF files for Exercise 1
- Pre-configured solutions for each exercise

## Key Features

### Real-World Targets

Exercises use actual vulnerable software with documented CVEs:
- Popular open-source projects (Xpdf, libexif, TCPdump, etc.)
- Complex closed-source software (Adobe Reader, Chrome/V8)
- Cross-platform support (Linux exercises 1-7, Windows exercise 9)

### Progressive Difficulty

Each exercise introduces new fuzzing techniques and tools:
1. Start with instrumentation basics
2. Advance to memory error detection
3. Progress to code coverage analysis
4. Master parallel fuzzing and optimization
5. Handle specialized targets (GUI, closed-source, Windows)

### Comprehensive Solutions

Each exercise includes:
- Detailed problem statement
- Step-by-step instructions
- Multiple solution approaches
- Crash triage and analysis
- Vulnerability reporting guidance

## Success Criteria

### Exercise Completion

Successfully completing an exercise means:
- Compiling the target with appropriate instrumentation
- Running AFL++ with effective seed corpus
- Discovering at least one valid crash or PoC
- Triaging and understanding the vulnerability
- Documenting findings

### Course Completion

Successfully completing the course means:
- Completing all 10 exercises
- Finding the target CVEs in 8+ exercises
- Understanding fuzzer behavior and optimization
- Applying appropriate techniques for different target types
- Building intuition about vulnerability discovery

## Quality Standards

### Security Standards

- Exercises use real, documented CVEs for learning
- Learners encouraged to submit security reports
- Coordination with GitHub Security Lab for responsible disclosure
- Emphasis on ethical vulnerability research

### Educational Standards

- Clear, progressive curriculum design
- Hands-on, experiential learning
- Real-world practical skills
- Community support and resources
- Documented solutions and explanations

## Project History

- **Original Author**: Antonio Morales
- **Maintained by**: GitHub Security Lab
- **Recent Updates**: Exercise fixes (2021-2022)
- **Contributors**: Security researchers and fuzzing community

## Support and Community

### Getting Help

- GitHub Security Lab Slack: `#fuzzing` channel
- GitHub Issues for technical questions
- Email: securitylab-social@github.com

### Contributing

- Report bugs and improvements
- Share fuzzing experiences
- Contribute enhanced solutions
- Help improve documentation

## Versioning

This documentation aligns with Fuzzing101 as of January 2026. Exercises remain relatively stable, though AFL++ and tool versions may be updated. Always verify installation instructions with latest tool documentation.

---

**Language Note**: Original course in English. Key terms provided in Vietnamese where helpful for non-English speakers learning fuzzing concepts.
