# Debug với GDB (GNU Debugger)

## GDB là gì?

**GDB** = **G**NU **D**e**B**ugger

Giống như **kính hiển vi** để xem chương trình chạy từng bước!

```
┌─────────────────────────────────────────────────────────┐
│  Không có GDB:                                          │
│  Program crashed! → "Tại sao???" 🤷                     │
│                                                          │
│  Có GDB:                                                 │
│  Program crashed! → Xem chính xác dòng nào, hàm nào,    │
│                     biến nào gây crash! 🔍              │
└─────────────────────────────────────────────────────────┘
```

---

## Cài đặt GDB

```bash
sudo apt install gdb
```

---

## Build với Debug Symbols

**QUAN TRỌNG**: Phải build với flag `-g` để GDB hiểu được code!

```bash
# Build bình thường (KHÔNG có debug info)
gcc program.c -o program

# Build với debug symbols (CÓ debug info) ✅
gcc -g -O0 program.c -o program
```

| Flag | Ý nghĩa |
|------|---------|
| `-g` | Thêm debug symbols (tên hàm, tên biến, số dòng) |
| `-O0` | Tắt tối ưu hóa (code dễ đọc hơn khi debug) |

### Ví dụ với Xpdf:

```bash
# Xóa build cũ
make clean

# Build với debug symbols
CFLAGS="-g -O0" CXXFLAGS="-g -O0" ./configure --prefix="..."
make
make install
```

---

## Cách chạy GDB

### Cách 1: Chạy trực tiếp
```bash
gdb ./program
```

### Cách 2: Chạy với arguments
```bash
gdb --args ./program arg1 arg2 arg3
```

### Cách 3: Attach vào process đang chạy
```bash
gdb -p <PID>
```

### Ví dụ với crash file từ AFL++:
```bash
gdb --args ~/fuzzing_xpdf/install/bin/pdftotext /tmp/crash.pdf /tmp/out
```

---

## Các lệnh GDB cơ bản

### Điều khiển chương trình

| Lệnh | Viết tắt | Ý nghĩa |
|------|----------|---------|
| `run` | `r` | Chạy chương trình |
| `continue` | `c` | Tiếp tục sau breakpoint |
| `next` | `n` | Chạy dòng tiếp theo (không vào hàm) |
| `step` | `s` | Chạy dòng tiếp theo (vào trong hàm) |
| `finish` | `fin` | Chạy hết hàm hiện tại |
| `quit` | `q` | Thoát GDB |

### Xem thông tin

| Lệnh | Viết tắt | Ý nghĩa |
|------|----------|---------|
| `backtrace` | `bt` | **Xem call stack** (quan trọng nhất!) |
| `backtrace full` | `bt full` | Call stack + biến local |
| `info registers` | `i r` | Xem giá trị registers |
| `info locals` | `i lo` | Xem biến local |
| `print <var>` | `p <var>` | In giá trị biến |
| `list` | `l` | Xem source code |
| `where` | | Giống `bt` |

### Breakpoints

| Lệnh | Ý nghĩa |
|------|---------|
| `break main` | Dừng ở hàm main |
| `break file.c:123` | Dừng ở dòng 123 của file.c |
| `break function_name` | Dừng ở đầu hàm |
| `info breakpoints` | Liệt kê breakpoints |
| `delete 1` | Xóa breakpoint số 1 |
| `disable 1` | Tắt breakpoint số 1 |

### Memory

| Lệnh | Ý nghĩa |
|------|---------|
| `x/10x $rsp` | Xem 10 words hex từ stack pointer |
| `x/s <addr>` | Xem string tại địa chỉ |
| `x/i $rip` | Xem instruction tiếp theo |

---

## Quy trình debug crash từ Fuzzing

### Bước 1: Copy crash file
```bash
cp ~/fuzzing_xpdf/out/default/crashes/id:000000,... /tmp/crash.pdf
```

### Bước 2: Chạy GDB
```bash
gdb --args ~/fuzzing_xpdf/install/bin/pdftotext /tmp/crash.pdf /tmp/out
```

### Bước 3: Chạy chương trình
```
(gdb) run
```

### Bước 4: Khi crash, xem backtrace
```
(gdb) bt
```

### Bước 5: Phân tích backtrace
```
#0  0x00007ffff78690a7 in __printf_buffer ()
#1  0x00007ffff786b73b in __vfprintf_internal ()
#2  0x00007ffff785f5fc in __fprintf ()
#3  0x000055555559d2f6 in error () at Error.cc:29
#4  0x00005555555f8287 in Lexer::getObj () at Lexer.cc:424
#5  0x0000555555601699 in Parser::shift () at Parser.cc:226
#6  0x0000555555600ff2 in Parser::getObj () at Parser.cc:111  ← LỖI Ở ĐÂY!
#7  0x0000555555600da6 in Parser::getObj () at Parser.cc:85   ← GỌI LẠI!
#8  0x0000555555600da6 in Parser::getObj () at Parser.cc:85   ← GỌI LẠI!
...
```

---

## Đọc Backtrace

### Cấu trúc một frame:

```
#6  0x0000555555600ff2 in Parser::getObj () at Parser.cc:111
│   │                      │                    │
│   │                      │                    └─── File và dòng code
│   │                      └────────────────────── Tên hàm
│   └───────────────────────────────────────────── Địa chỉ memory
└───────────────────────────────────────────────── Số frame (0 = gần nhất)
```

### Đọc từ dưới lên trên:

```
#10 main()           ← Bắt đầu từ đây
#9  process_file()   ← Gọi hàm này
#8  parse_pdf()      ← Gọi hàm này
...
#1  some_func()      ← Gọi hàm này
#0  crash_here()     ← CRASH TẠI ĐÂY!
```

---

## Nhận biết các loại lỗi

### 1. Infinite Recursion (CVE-2019-13288)

**Dấu hiệu**: Cùng một hàm xuất hiện nhiều lần liên tục

```
#5  Parser::getObj()
#6  Parser::getObj()  ← Lặp lại!
#7  Parser::getObj()  ← Lặp lại!
#8  Parser::getObj()  ← Lặp lại!
...
```

### 2. Buffer Overflow

**Dấu hiệu**: Crash trong hàm copy/write với địa chỉ lạ

```
#0  0x00007ffff... in memcpy ()
#1  0x000055555... in copy_data () at file.c:50
```

### 3. Use-After-Free

**Dấu hiệu**: Truy cập pointer đã bị free

```
#0  0x000055555... in process () at file.c:100
    ptr = 0x0 (NULL) hoặc địa chỉ lạ
```

### 4. NULL Pointer Dereference

**Dấu hiệu**: Truy cập địa chỉ 0x0 hoặc gần 0

```
Program received signal SIGSEGV
0x0000000000000000 in ?? ()
```

---

## Signal codes thường gặp

| Signal | Số | Ý nghĩa |
|--------|-----|---------|
| SIGSEGV | 11 | Truy cập memory không hợp lệ |
| SIGABRT | 6 | Chương trình tự abort (assert fail) |
| SIGFPE | 8 | Lỗi toán học (chia cho 0) |
| SIGBUS | 7 | Bus error (memory alignment) |
| SIGKILL | 9 | Bị kill bởi hệ thống |

---

## Chạy GDB không tương tác (batch mode)

Hữu ích khi muốn tự động hóa:

```bash
# Chạy và in backtrace rồi thoát
gdb -batch -ex "run" -ex "bt" --args ./program input_file

# Chạy và in backtrace 50 frame
gdb -batch -ex "run" -ex "bt 50" --args ./program input_file

# Timeout sau 10 giây (tránh infinite loop)
timeout 10 gdb -batch -ex "run" -ex "bt" --args ./program input_file
```

---

## GDB Cheat Sheet

```
┌─────────────────────────────────────────────────────────┐
│  ĐIỀU KHIỂN           │  XEM THÔNG TIN                  │
│  run (r)   - chạy     │  bt        - backtrace          │
│  cont (c)  - tiếp tục │  bt full   - bt + biến          │
│  next (n)  - bước qua │  info reg  - registers          │
│  step (s)  - bước vào │  info loc  - biến local         │
│  finish    - ra hàm   │  print x   - in biến x          │
│  quit (q)  - thoát    │  list      - xem code           │
├─────────────────────────────────────────────────────────┤
│  BREAKPOINT           │  MEMORY                         │
│  break main           │  x/10x $rsp - xem stack         │
│  break file:line      │  x/s addr   - xem string        │
│  delete N             │  x/i $rip   - xem instruction   │
└─────────────────────────────────────────────────────────┘
```

---

## Tài liệu tham khảo

- GDB Tutorial: https://www.cs.cmu.edu/~gilpin/tutorial/
- GDB Cheat Sheet: https://darkdust.net/files/GDB%20Cheat%20Sheet.pdf
- GDB Manual: https://sourceware.org/gdb/current/onlinedocs/gdb/

---

*Ghi chú từ Exercise 1 - Fuzzing101*
*Ngày: 2026-01-13*
