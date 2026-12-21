# Samsung Galaxy A03 (SM-A035F) — Development Branch (`dev`)
### Bleeding-Edge Staging Tree: eBPF 5.15 Backport, BakaSU, SuSFS v2.4.0 & Overclocking

[![Branch](https://img.shields.io/badge/Branch-dev%20(Experimental)-yellow.svg)](#)
[![Kernel Version](https://img.shields.io/badge/Kernel-Linux%204.14.199-blue.svg)](https://kernel.org)
[![Device](https://img.shields.io/badge/Device-Samsung%20Galaxy%20A03%20(SM--A035F)-red.svg)](#)
[![Stability](https://img.shields.io/badge/Status-Work%20In%20Progress-critical.svg)](#)
[![License](https://img.shields.io/badge/License-GPL--2.0--only-yellow.svg)](COPYING)

> [!WARNING]
> **EXPERIMENTAL & UNSTABLE STAGING BRANCH**  
> This branch contains work-in-progress (WIP) code, bleeding-edge backports, and active kernel patches for the **Samsung Galaxy A03 (`SM-A035F`)**.  
> Kernels compiled from this branch **may cause bootloops, kernel panics, or system instability**. Do not flash onto your daily driver device without a full backup.  
> 
> 👉 **For the verified, production-stable release, switch to the [`main`](https://github.com/Yanis0alpha/SM-a03_BakaSU/tree/main) branch.**

---

## 🚧 1. Active Development Roadmap & WIP Status

This branch is the staging ground for upcoming features prior to verification and merging into `main`.

| Feature / Backport | Target Subsystem | Status | Description |
| :--- | :--- | :---: | :--- |
| **BakaSU (UAPI 6)** | `KernelSU/kernel` | ✅ **Integrated** | Non-GKI inline hooks, compatible with modern BakaSU / KernelSU managers. |
| **SuSFS v2.4.0** | `fs/susfs.c`, `include/linux/susfs.h` | ✅ **Integrated** | Priority UID filter, path/mount cloaking, symbol wipe, hardened bounds. |
| **CPU Overclock** | `drivers/cpufreq/` | ✅ **Integrated** | Unisoc T616 frequency table (Cortex-A75 unlocked to **1.95 GHz**). |
| **GPU Overclock** | `drivers/gpu/arm/` | ✅ **Integrated** | Mali-G57 MP1 clock boosted to **850 MHz** (+31% over stock 650 MHz). |
| **EROFS 5.15 Backport** | `fs/erofs/` | ✅ **Integrated** | Chunk deduplication, 5.4 LZ4 engine, seamless GSI boot support. |
| **ZRAM ZSTD & BBR** | `mm/zsmalloc.c`, `net/ipv4/` | ✅ **Integrated** | High-efficiency memory swap & low-latency TCP congestion algorithm. |
| **ThinLTO Hardening** | `drivers/input/touchscreen/HS03/` | ✅ **Integrated** | Fixed integer underflow in `jadard_debug.c` for clean ThinLTO compilation. |
| **eBPF 5.15 / 5.18 Backport** | `kernel/bpf/`, `arch/arm64/net/` | 🟡 **In Progress** | Backporting atomic instructions (BFP_STX, BPF_ATOMIC), aarch64 BPF JIT improvements for Android 15/QPR2 network stack. |
| **Conditional `uname` Spoof** | `kernel/sys.c` | 🟡 **In Progress** | Intercepting `sys_newuname` calls strictly for `bpfloader` and `netd` binaries to report kernel `5.15.136`. |
| **Health HAL Battery Sysfs** | `drivers/battery_v2/` | 🟡 **In Progress** | Exposing `voltage_max` and `current_max` in `sec_battery` for AOSP / LineageOS battery health status. |

---

## 🌳 2. Branching Strategy & Git Flow

```text
       (Feature PRs / Testing)
              │
              ▼
        [ dev branch ]  <─── YOU ARE HERE (Active development & staging)
              │
    (Tested & Verified)
              ▼
       [ main branch ]  <─── Production release (Stable & hardware-tested)
```

- **`main`**: Strictly reserved for production-ready, boot-tested kernel releases.
- **`dev`**: The active branch for all commits, pull requests, experimental patches, and tester builds.

---

## 📱 3. Target Device & Hardware Constraints

This kernel is developed exclusively for:

| Parameter | Specification |
| :--- | :--- |
| **Exact Model** | **Samsung Galaxy A03 (`SM-A035F` only)** |
| **Chipset** | Unisoc T606 / UMS9230 (Sharkl3 / sp9863a tree) |
| **CPU Architecture** | ARM64 (`aarch64`) — 2x Cortex-A75 + 6x Cortex-A55 |
| **GPU** | ARM Mali-G57 MP1 |
| **Base Kernel** | Samsung OEM Stock Linux `4.14.199` |
| **Defconfig** | `arch/arm64/configs/a03_cis_open_defconfig` |

> [!NOTE]
> Do not attempt to build or flash this kernel on other variants. Hardware differences in baseband and PMIC will result in a hard bootloop.

---

## 🔨 4. Building from Source (`dev` branch)

The build toolchains and requirements remain identical to `main` (Clang r416183b1 + GCC 4.9 cross-compilers with ThinLTO).

```bash
# Clone the dev branch
git clone -b dev https://github.com/Yanis0alpha/SM-a03_BakaSU.git
cd SM-a03_BakaSU

# Setup toolchains path
export PATH="/content/toolchains/clang-r416183b1/bin:/content/toolchains/aarch64-linux-android-4.9/bin:/content/toolchains/arm-linux-androideabi-4.9/bin:$PATH"

# Configure defconfig
make ARCH=arm64 a03_cis_open_defconfig

# Compile kernel Image with ThinLTO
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

👉 **For the complete environment setup, toolchain download links, and automated Google Colab steps, refer to [BUILD.md](BUILD.md).**

---

## 🧪 5. Testing & Diagnostic Log Collection

When flashing experimental builds from the `dev` branch, if you encounter an issue (reboot, freeze, or app crash), collect diagnostic logs immediately:

### A. Kernel Ring Buffer (`dmesg`)
```bash
adb shell su -c "dmesg" > dmesg_dev.log
```

### B. Last Kernel Message after Panic / Crash (`pstore`)
If the phone abruptly reboots into recovery or restarts:
```bash
adb shell su -c "cat /sys/fs/pstore/console-ramoops-0" > ramoops_crash.log
# or fallback on legacy Samsung path:
adb shell su -c "cat /proc/last_kmsg" > last_kmsg.log
```

### C. SuSFS Runtime Verification
Verify active SuSFS features and version:
```bash
adb shell su -c "ksu_susfs show"
```

---

## 📲 6. Flashing Guide (Odin / Heimdall)

Refer to the primary instructions in the [main README](https://github.com/Yanis0alpha/SM-a03_BakaSU/blob/main/README.md#-6-flashing-guide-odin--heimdall):
1. **Odin (Windows)**: Flash the compiled `boot.img` packaged as a `.tar` in the **AP** slot.
2. **Heimdall (CLI)**:
   ```bash
   heimdall flash --BOOT BakaSU-A035F-dev.img
   ```
3. **Companion Module**: Flash `ksu_module_susfs_R28_fixed.zip` inside BakaSU Manager after first boot.

---

## 🌟 7. Credits & Acknowledgments

- **[Samsung Open Source](https://opensource.samsung.com/)** — Base SM-A035F kernel source tree.
- **[simonpunk (susfs4ksu)](https://gitlab.com/simonpunk/susfs4ksu)** — SuSFS root cloaking implementation.
- **[JackA1ltman (NonGKI_Kernel_Build_2nd)](https://github.com/JackA1ltman/NonGKI_Kernel_Build_2nd)** — Non-GKI 4.14 inline hooks & SuSFS reference.
- **[sidex15 (susfs4ksu-module)](https://github.com/sidex15/susfs4ksu-module)** — Companion module and WebUI.
- **[Baka-SU Team](https://github.com/Baka-SU/BakaSU)** & **[KernelSU](https://github.com/tiann/KernelSU)** — Kernel-space root subsystem.
- **[Yanis0alpha](https://github.com/Yanis0alpha)** — SM-A035F kernel maintainer, hardware overclocking, ThinLTO fixes, and backports.
