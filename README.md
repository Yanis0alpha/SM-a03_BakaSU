# Samsung Galaxy A03 (SM-A035F) Ultimate Kernel Source
### Linux 4.14.199 with BakaSU, SuSFS, CPU/GPU Overclock & EROFS 5.15

[![Kernel Version](https://img.shields.io/badge/Kernel-Linux%204.14.199-blue.svg)](https://kernel.org)
[![Device](https://img.shields.io/badge/Device-Samsung%20Galaxy%20A03%20(SM--A035F)-red.svg)](#)
[![BakaSU](https://img.shields.io/badge/Root-BakaSU-brightgreen.svg)](https://github.com/Baka-SU/BakaSU)
[![SuSFS](https://img.shields.io/badge/Stealth-SuSFS%20Non--GKI-orange.svg)](https://gitlab.com/simonpunk/susfs4ksu)
[![CPU Overclock](https://img.shields.io/badge/CPU-1.95%20GHz%20(T616)-red.svg)](#)
[![GPU Overclock](https://img.shields.io/badge/GPU-Mali--G57%20850%20MHz-darkred.svg)](#)
[![EROFS](https://img.shields.io/badge/Filesystem-EROFS%205.15-green.svg)](#)
[![License](https://img.shields.io/badge/License-GPL--2.0--only-yellow.svg)](COPYING)

---

## 📖 1. What is this Repository?

This repository contains the complete, hardware-tested, and compile-verified custom kernel source for the **Samsung Galaxy A03 (`SM-A035F`)**. 

It transforms the stock entry-level Samsung Linux 4.14.199 kernel into an **Ultimate Performance & Maximum Stealth** engine, combining:
- Kernel-level root via **BakaSU** (modern KernelSU fork).
- Complete anti-detection invisibility via **SuSFS Non-GKI**.
- Full hardware capability liberation (**CPU overclocked to 1.95 GHz** and **GPU unlocked to 850 MHz**).
- Modern filesystem & memory backports (**EROFS 5.15**, **ZRAM ZSTD**, **Google BBR**).
- Extended compatibility for modern Android versions (**Android 11 through Android 16**).

---

## 🌳 2. Repository Structure & Branches

This repository strictly follows the standard **Git Flow** branching model:

```text
SM-a03_BakaSU/
├── arch/arm64/configs/a03_cis_open_defconfig  # Target defconfig for SM-A035F
├── drivers/
│   ├── input/touchscreen/HS03/jdchipset/     # Hardened touchscreen driver (ThinLTO fix)
│   └── kernelsu/ -> ../KernelSU/kernel       # Symlinked BakaSU driver
├── fs/
│   ├── erofs/                                 # Backported EROFS 5.15 engine
│   └── susfs.c                                # SuSFS implementation
├── include/linux/
│   ├── susfs.h & susfs_def.h                  # SuSFS definitions and ioctl commands
│   └── thread_info.h                          # Hardened memory bounds checking
├── KernelSU/kernel/                           # BakaSU source tree
├── BUILD.md                                   # Comprehensive step-by-step compilation guide
└── README.md                                  # Main repository documentation
```

### Active Branches:
* **`main`** : **Stable / Production Release.** Contains all fully tested, bootable, and verified code.
* **`dev`** : **Development / Staging Branch.** Used for staging and testing upcoming improvements before merging into `main`.

---

## 📱 3. Target Device & Hardware Specifications

This kernel is specifically engineered for a single hardware target:

| Parameter | Specification |
| :--- | :--- |
| **Exact Device** | **Samsung Galaxy A03 (`SM-A035F` only)** |
| **Chipset (SoC)** | Unisoc T606 / UMS9230 (Sharkl3 / sp9863a tree) |
| **CPU Architecture** | ARM64 (`aarch64` / `arm64-v8a`) — 2x Cortex-A75 + 6x Cortex-A55 |
| **GPU Model** | ARM Mali-G57 MP1 (Valhall architecture) |
| **Base Kernel** | Samsung OEM Stock Linux `4.14.199` |
| **Android Targets** | Stock One UI Core, One UI Ports, AOSP, LineageOS, and Android 11–16 GSIs (Verified on **VoltageOS EROFS Android 16 QPR2**) |
| **Target Defconfig**| `arch/arm64/configs/a03_cis_open_defconfig` |

---

## ⚡ 4. What's Included? (Features & Optimizations)

### 🛡️ A. Root & Stealth Engine
1. **BakaSU**:
   - Modern KernelSU downstream with full Non-GKI inline hook integration.
   - Works natively with official **BakaSU Manager**, **KOWSU**, and **KernelSU Manager**.
   - Zero modifications required on `/system` or `/vendor`.
2. **SuSFS (Super User Snoop File System)**:
   - **Priority UID Filter**: Protects root daemon scheduling signatures from detection by userland apps.
   - **Native Bitmap App Filter**: Fast $O(1)$ app filtering engine.
   - **Hidden Kernel Symbols**: Wipes all root symbols from `/proc/kallsyms`.
   - **Mount & Path Spoofing**: Complete cloaking of `/data/adb`, modules, overlays, and bootloader status flags.
   - **Samsung VFS Hook**: Preserves custom camouflage for `/data` directory paths.

### 🚀 B. Hardware Overclocking
1. **CPU Overclock (Unisoc T616 Table)**:
   - Cortex-A75 performance cores unlocked from stock 1.60 GHz up to **1.95 GHz**.
   - Hardware thermal governor (`CONFIG_SPRD_THERMAL`) remains strictly active for silicon safety.
2. **GPU Overclock (Mali-G57 MP1)**:
   - Frequency boosted and locked to **850 MHz** (+31% increase over stock 650 MHz) for smooth 3D rendering.

### 💾 C. Filesystem, Memory, Network & Battery
1. **Backported EROFS (Linux 5.15 Format)**:
   - Native support for modern compressed EROFS filesystems, chunk deduplication, and LZ4 decompression.
   - **Hardware-tested & boot-verified on VoltageOS EROFS (Android 16 QPR2)**.
   - Automatic EXT4-to-EROFS fallback for booting modern GSI images seamlessly.
2. **Modern Android Network Stack (eBPF)**:
   - Backported modern eBPF atomic operations with ARM64 JIT acceleration.
   - Transparent loader compatibility for modern Android userspace networking daemons.
3. **Battery Health HAL Support**:
   - Standardized sysfs charging voltage and current reporting for AOSP, LineageOS, and custom ROMs.
4. **ZRAM with ZSTD Compression**:
   - Replaced legacy LZO with high-ratio, low-latency **ZSTD** algorithm for swap memory.
5. **Google BBR Default TCP Congestion Control**:
   - Hardcoded BBR algorithm replacing Cubic, significantly cutting packet latency on 4G LTE and Wi-Fi.
6. **Selective Per-Domain SELinux Enforcing**:
   - Userspace reports strict **Enforcing (`1`)** for SafetyNet/Play Integrity while root daemons execute unhindered.
7. **ThinLTO Compiler Hardening**:
   - Hardened memory bounds in vendor drivers to prevent ThinLTO boundary errors.

---

## 🔨 5. How to Compile (Quick Overview)

Compilation requires **Google Clang r416183b1** (Android Clang 12.0.7) and **GCC 4.9** cross-compilers with **ThinLTO** enabled:

```bash
cd SM-a03_BakaSU
export PATH="/content/toolchains/clang-r416183b1/bin:/content/toolchains/aarch64-linux-android-4.9/bin:/content/toolchains/arm-linux-androideabi-4.9/bin:$PATH"

# 1. Generate configuration
make ARCH=arm64 a03_cis_open_defconfig

# 2. Compile kernel Image with ThinLTO
make -j$(nproc --all) \
    ARCH=arm64 \
    SUBARCH=arm64 \
    CROSS_COMPILE=aarch64-linux-android- \
    CROSS_COMPILE_ARM32=arm-linux-androideabi- \
    CC=clang \
    CLANG_TRIPLE=aarch64-linux-gnu- \
    LD=ld.lld \
    Image
```

👉 **For detailed prerequisites, toolchain download commands, and automated Colab scripts, read the dedicated [BUILD.md](BUILD.md) guide.**

---

## 📲 6. Flashing Guide (Odin & Heimdall)

### Pre-requisites
* Unlocked bootloader on your Galaxy A03 (`SM-A035F`).
* **Enter Download Mode**: Power off completely → Hold **Volume Up + Volume Down** → Insert USB cable connected to PC → Press **Volume Up** on the warning screen.

---

### Method A: Odin (Windows)
**Flash file:** `.tar` package (from Releases)
1. Open **Odin v3.14.4+** as Administrator.
2. Connect your phone in Download Mode (ensure the `ID:COM` box turns blue).
3. Click the **AP** slot and select your `.tar` package.
4. Leave default settings (**Auto Reboot** and **F. Reset Time** checked).
5. Click **Start** and wait for the green **PASS!** confirmation.

---

### Method B: Heimdall (Linux / macOS / CLI)
**Flash file:** `Image` / `boot.img`
1. Verify device detection:
   ```bash
   heimdall detect
   ```
2. Flash directly to the boot partition:
   ```bash
   heimdall flash --BOOT BakaSU-A035F.img
   ```
3. Force reboot by holding **Power + Volume Down** for 7 seconds.

---

### Post-Boot Setup: Manager & Companion Module
> [!TIP]
> All matching Manager APKs and companion module archives are available directly in the [**Releases**](https://github.com/Yanis0alpha/SM-a03_BakaSU/releases) section corresponding to your kernel version.

1. Download and install the compatible **Manager APK** matching your preference from the release assets.
2. Open the Manager application.
3. Go to **Modules** → **Install from storage**.
4. Select and flash the companion module zip included with the release.
5. Reboot the phone to activate all kernel cloaking and stealth protections.

---

## 🌟 7. Credits & Acknowledgments

Sincere thanks to the open-source projects and developers that made this kernel possible:

| Contributor / Upstream Project | Acknowledged Contribution |
| :--- | :--- |
| **[Samsung Open Source](https://opensource.samsung.com/)** | Upstream Linux 4.14.199 source tree and vendor platform drivers for SM-A035F. |
| **[simonpunk (susfs4ksu)](https://gitlab.com/simonpunk/susfs4ksu)** | Creator of SuSFS (Super User Snoop File System), premier kernel-level root hiding framework. |
| **[JackA1ltman (NonGKI_Kernel_Build_2nd)](https://github.com/JackA1ltman/NonGKI_Kernel_Build_2nd)** | Non-GKI Linux 4.14 SuSFS reference backports and inline hook implementations. |
| **[sidex15 (susfs4ksu-module)](https://github.com/sidex15/susfs4ksu-module)** | Official userspace companion service module and WebUI for SuSFS. |
| **[Baka-SU Team](https://github.com/Baka-SU/BakaSU)** | Downstream KernelSU fork providing modern backports and Non-GKI optimizations. |
| **[KernelSU Team](https://github.com/tiann/KernelSU)** | Pioneering kernel-space root solution for modern Android. |
| **[Yanis0alpha](https://github.com/Yanis0alpha)** | SM-A035F integration, T616 CPU (1.95 GHz) & Mali-G57 GPU (850 MHz) unlocks, ThinLTO linker hardening, EROFS 5.15 backport, and hardware validation. |

---

## ⚖️ License

* **Linux Kernel**: Distributed under the [GNU General Public License Version 2 (GPL-2.0-only)](COPYING).
* **BakaSU / KernelSU**: Kernel-space code licensed under **GPL-2.0-only**; userspace tools under **GPL-3.0-or-later**.
* **SuSFS**: Developed by simonpunk under GPL licensing.
