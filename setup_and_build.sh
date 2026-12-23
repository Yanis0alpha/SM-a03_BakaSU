#!/usr/bin/env bash
set -e

echo "========================================================"
echo "🚀 Starting Ultimate Kernel Setup & Build Environment..."
echo "========================================================"

read -s -p "🔑 Enter your GitHub Personal Access Token (PAT): " GITHUB_TOKEN
echo ""

if [ -z "$GITHUB_TOKEN" ]; then
    echo "❌ Error: GitHub Token is required."
    exit 1
fi

echo "📦 Installing build dependencies..."
sudo apt-get update -qq
sudo apt-get install -y -qq build-essential libncurses-dev bison flex libssl-dev libelf-dev bc git curl tar zip python-is-python3
sudo ln -sf "$(which python3)" /usr/bin/python

TOOLCHAIN_DIR="/content/toolchains"
mkdir -p "$TOOLCHAIN_DIR/clang-r416183b1"

if [ ! -f "$TOOLCHAIN_DIR/clang-r416183b1/bin/clang" ]; then
    echo "⬇️ Downloading Google Clang r416183b1..."
    curl -sL "https://android.googlesource.com/platform/prebuilts/clang/host/linux-x86/+archive/refs/tags/android-12.1.0_r27/clang-r416183b1.tar.gz" | tar -xz -C "$TOOLCHAIN_DIR/clang-r416183b1"
fi

if [ ! -d "$TOOLCHAIN_DIR/aarch64-linux-android-4.9" ]; then
    echo "⬇️ Cloning GCC 4.9 aarch64..."
    git clone --depth=1 https://android.googlesource.com/platform/prebuilts/gcc/linux-x86/aarch64/aarch64-linux-android-4.9 -b android-10.0.0_r47 "$TOOLCHAIN_DIR/aarch64-linux-android-4.9"
fi

if [ ! -d "$TOOLCHAIN_DIR/arm-linux-androideabi-4.9" ]; then
    echo "⬇️ Cloning GCC 4.9 arm32..."
    git clone --depth=1 https://android.googlesource.com/platform/prebuilts/gcc/linux-x86/arm/arm-linux-androideabi-4.9 -b android-10.0.0_r47 "$TOOLCHAIN_DIR/arm-linux-androideabi-4.9"
fi

cd /content
if [ -d "SM-a03_BakaSU" ]; then
    cd SM-a03_BakaSU
    git remote set-url origin "https://Yanis0alpha:${GITHUB_TOKEN}@github.com/Yanis0alpha/SM-a03_BakaSU.git"
    git fetch origin
    git checkout dev
    git pull origin dev
else
    git clone -b dev "https://Yanis0alpha:${GITHUB_TOKEN}@github.com/Yanis0alpha/SM-a03_BakaSU.git"
    cd SM-a03_BakaSU
fi

git config user.name "Yanis0alpha"
git config user.email "alphaphontom@astermail.org"

export PATH="$TOOLCHAIN_DIR/clang-r416183b1/bin:$TOOLCHAIN_DIR/aarch64-linux-android-4.9/bin:$TOOLCHAIN_DIR/arm-linux-androideabi-4.9/bin:$PATH"
export KBUILD_BUILD_USER="Yanis0alpha"
export KBUILD_BUILD_HOST="A035F"

echo "⚙️ Configuring defconfig..."
make ARCH=arm64 a03_cis_open_defconfig

echo "🔨 Compiling kernel with ThinLTO..."
make -j"$(nproc --all)" \
    ARCH=arm64 \
    SUBARCH=arm64 \
    CROSS_COMPILE=aarch64-linux-android- \
    CROSS_COMPILE_ARM32=arm-linux-androideabi- \
    CC=clang \
    CLANG_TRIPLE=aarch64-linux-gnu- \
    LD=ld.lld \
    Image

OUTPUT_IMAGE="arch/arm64/boot/Image"
if [ -f "$OUTPUT_IMAGE" ]; then
    echo "🎉 COMPILATION SUCCESSFUL!"
    mkdir -p /content/build_output
    cp "$OUTPUT_IMAGE" /content/build_output/BakaSU-A035F.img
    cd /content/build_output
    tar -H ustar -c BakaSU-A035F.img > BakaSU-A035F.tar

    echo "📦 Deliverables ready in /content/build_output/:"
    ls -lh /content/build_output/
    sha256sum BakaSU-A035F.tar BakaSU-A035F.img
else
    echo "❌ Build failed."
    exit 1
fi
