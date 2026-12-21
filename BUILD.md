# Comprehensive Kernel Compilation Guide
## Samsung Galaxy A03 (SM-A035F) — BakaSU & SuSFS v2.4.0

This guide provides full instructions for compiling the custom Linux 4.14.199 kernel for the **Samsung Galaxy A03 (`SM-A035F`)** on **Google Colab** or an **Ubuntu / Debian x86_64** machine.

---

## 1. Environment & Package Prerequisites

Install the standard kernel compilation toolchains and dependencies:

```bash
sudo apt-get update -qq
sudo apt-get install -y -qq \
    build-essential libncurses-dev bison flex libssl-dev \
    libelf-dev bc git curl tar zip python-is-python3
```

> **Note on Python:** Ensure `/usr/bin/python` points to `python3`. The Google prebuilt GCC 4.9 cross-compilers invoke `#!/usr/bin/python`. If missing, run:
> ```bash
> sudo ln -sf $(which python3) /usr/bin/python
> ```

---

## 2. Toolchain Setup (Clang r416183b1 + GCC 4.9)

Create your toolchains directory and download the prebuilt Google toolchains:

```bash
mkdir -p /content/toolchains/clang-r416183b1

# 1. Android Clang 12.0.7 (r416183b1)
echo "⬇️ Downloading Clang r416183b1..."
curl -sL https://android.googlesource.com/platform/prebuilts/clang/host/linux-x86/+archive/refs/tags/android-12.1.0_r27/clang-r416183b1.tar.gz | tar -xz -C /content/toolchains/clang-r416183b1

# 2. GCC 4.9 aarch64 (64-bit binutils/assembler)
echo "⬇️ Cloning GCC aarch64 4.9..."
git clone --depth=1 https://android.googlesource.com/platform/prebuilts/gcc/linux-x86/aarch64/aarch64-linux-android-4.9 -b android-10.0.0_r47 /content/toolchains/aarch64-linux-android-4.9

# 3. GCC 4.9 arm (32-bit VDSO support)
echo "⬇️ Cloning GCC arm 4.9..."
git clone --depth=1 https://android.googlesource.com/platform/prebuilts/gcc/linux-x86/arm/arm-linux-androideabi-4.9 -b android-10.0.0_r47 /content/toolchains/arm-linux-androideabi-4.9
```

---

## 3. Clone the Source Code

Clone the repository and select the desired branch:

```bash
cd /content
git clone --depth=1 https://github.com/Yanis0alpha/SM-a03_BakaSU.git -b main
cd SM-a03_BakaSU
```

---

## 4. Build Configuration & Compilation

Export environment variables and run the build:

```bash
# 1. Export toolchain PATH
CLANG_DIR="/content/toolchains/clang-r416183b1"
export PATH="${CLANG_DIR}/bin:/content/toolchains/aarch64-linux-android-4.9/bin:/content/toolchains/arm-linux-androideabi-4.9/bin:$PATH"

# 2. Generate defconfig for SM-A035F
make mrproper
make ARCH=arm64 a03_cis_open_defconfig

# 3. Compile kernel image with ThinLTO
make -j$(nproc --all) \
    ARCH=arm64 \
    SUBARCH=arm64 \
    CROSS_COMPILE=aarch64-linux-android- \
    CROSS_COMPILE_ARM32=arm-linux-androideabi- \
    CC=clang \
    CLANG_TRIPLE=aarch64-linux-gnu- \
    LD=ld.lld \
    Image 2>&1 | tee /content/build_kernel.log
```

---

## 5. Output Verification

Upon successful compilation:
- Output location: `arch/arm64/boot/Image`
- Approximate file size: `~24 MB`
- Verification command:
  ```bash
  ls -lh arch/arm64/boot/Image
  ```

---

## 6. Packaging into Flashable Formats

### Generating `BakaSU-A035F-V2.tar` for Odin
```bash
# Place your repacked boot.img here as boot.img
tar -cvf BakaSU-A035F-V2.tar boot.img
```

### Generating `BakaSU-A035F-V2.img` for Heimdall
```bash
cp boot.img BakaSU-A035F-V2.img
```
