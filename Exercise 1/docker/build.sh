#!/bin/bash
# Build Docker image for Fuzzing101 Exercise 1

set -e

echo "🔨 Building Docker image for Fuzzing101 Exercise 1..."
echo "   This may take 5-10 minutes on first build."
echo ""

docker build -t fuzzing101-ex1:latest .

echo ""
echo "✅ Build complete!"
echo ""
echo "Next steps:"
echo "  ./run-fuzzer.sh      # Start fuzzing"
echo "  docker-compose up -d # Run in background"
