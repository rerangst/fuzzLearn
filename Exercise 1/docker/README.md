# Fuzzing101 Exercise 1 - Docker Setup

Docker container để fuzz **Xpdf 3.02** và tìm lỗi **CVE-2019-13288**.

## Quick Start

```bash
# 1. Build image (5-10 phút lần đầu)
./build.sh

# 2. Chạy fuzzer
./run-fuzzer.sh
```

## Cấu trúc thư mục

```
docker/
├── Dockerfile          # Ubuntu 20.04 + AFL++ + Xpdf
├── docker-compose.yml  # Cấu hình docker-compose
├── build.sh            # Script build image
├── run-fuzzer.sh       # Script chạy fuzzer
├── output/             # Crashes sẽ lưu ở đây (auto-created)
└── pdf_samples/        # Thêm PDF mẫu vào đây (auto-created)
```

## Sử dụng

### Cách 1: Script đơn giản
```bash
./build.sh        # Build image
./run-fuzzer.sh   # Chạy fuzzer
```

### Cách 2: Docker Compose
```bash
docker-compose build   # Build
docker-compose up -d   # Chạy background
docker-compose logs -f # Xem logs
docker-compose down    # Dừng
```

### Cách 3: Vào shell thủ công
```bash
docker run --rm -it --privileged fuzzing101-ex1:latest bash

# Trong container:
echo core > /proc/sys/kernel/core_pattern
afl-fuzz -i pdf_examples -o out -s 123 -- /root/fuzzing_xpdf/install/bin/pdftotext @@ /tmp/out
```

## Xem kết quả

Crashes được lưu tại `./output/default/crashes/`

```bash
ls output/default/crashes/
```

## Debug crash

```bash
# Vào container
docker run --rm -it --privileged \
    -v "$(pwd)/output:/root/fuzzing_xpdf/out" \
    fuzzing101-ex1:latest bash

# Trong container - debug với GDB
cd /root/fuzzing_xpdf
gdb --args install/bin/pdftotext out/default/crashes/<crash_file> /tmp/out
# (gdb) run
# (gdb) bt
```

## Thêm PDF mẫu

Đặt file PDF vào thư mục `pdf_samples/` trước khi chạy fuzzer.

## Thông tin kỹ thuật

| Component | Version |
|-----------|---------|
| Ubuntu | 20.04 |
| AFL++ | Latest |
| Xpdf | 3.02 |
| Target CVE | CVE-2019-13288 |

## Troubleshooting

### Lỗi "No instrumentation detected"
Build lại image: `./build.sh`

### Lỗi core_pattern
Chạy với `--privileged` flag (đã có trong scripts)

### Fuzzer chạy chậm
Bình thường! Cần ~20-60 phút để tìm crash đầu tiên.

---

*Từ Fuzzing101 - https://github.com/antonio-morales/Fuzzing101*
