#!/bin/bash
# Run AFL++ fuzzer for Xpdf CVE-2019-13288

set -e

# Create output directory if not exists
mkdir -p output pdf_samples

# Check if image exists
if ! docker images | grep -q "fuzzing101-ex1"; then
    echo "❌ Image not found. Run ./build.sh first!"
    exit 1
fi

echo "🚀 Starting AFL++ fuzzer for Xpdf..."
echo "   Press Ctrl+C to stop"
echo ""

# Run fuzzer with proper settings
docker run --rm -it \
    --privileged \
    -v "$(pwd)/output:/root/fuzzing_xpdf/out" \
    -v "$(pwd)/pdf_samples:/root/fuzzing_xpdf/pdf_examples" \
    fuzzing101-ex1:latest \
    bash -c "echo core > /proc/sys/kernel/core_pattern && \
             afl-fuzz -i /root/fuzzing_xpdf/pdf_examples \
                      -o /root/fuzzing_xpdf/out \
                      -s 123 \
                      -- /root/fuzzing_xpdf/install/bin/pdftotext @@ /tmp/out"
