#!/usr/bin/env bash
set -e

echo "========================================================"
echo "🔧 Automated Samsung Boot Repacker (magiskboot)"
echo "========================================================"

MAGISKBOOT_BIN="/content/toolchains/magiskboot"
mkdir -p "/content/toolchains"

if [ ! -f "$MAGISKBOOT_BIN" ]; then
    echo "⬇️ Downloading official magiskboot (Linux x86_64)..."
    curl -sL "https://github.com/topjohnwu/Magisk/releases/download/v28.1/Magisk-v28.1.apk" -o /tmp/Magisk.apk
    unzip -p /tmp/Magisk.apk lib/x86_64/libmagiskboot.so > "$MAGISKBOOT_BIN"
    chmod 755 "$MAGISKBOOT_BIN"
    rm -f /tmp/Magisk.apk
    echo "✅ magiskboot ready!"
fi

KERNEL_IMAGE=$(find /content -maxdepth 5 -name "Image" 2>/dev/null | grep "arch/arm64/boot/Image" | head -n 1 || true)
if [ -z "$KERNEL_IMAGE" ] || [ ! -f "$KERNEL_IMAGE" ]; then
    echo "❌ Error: Could not find compiled kernel 'Image'."
    exit 1
fi
echo "✅ Kernel Image: $KERNEL_IMAGE"

STOCK_BOOT="/content/boot.img"
if [ ! -f "$STOCK_BOOT" ]; then
    echo "❌ Error: Stock 'boot.img' not found at /content/boot.img"
    echo "👉 Please upload your stock boot.img into /content/"
    exit 1
fi
echo "✅ Stock boot.img: $STOCK_BOOT"

WORK_DIR="/content/repack_work"
rm -rf "$WORK_DIR" && mkdir -p "$WORK_DIR" && cd "$WORK_DIR"

echo "📦 Unpacking boot.img..."
"$MAGISKBOOT_BIN" unpack "$STOCK_BOOT"

echo "🔄 Replacing kernel..."
cp -f "$KERNEL_IMAGE" kernel

echo "🔨 Repacking boot image..."
"$MAGISKBOOT_BIN" repack "$STOCK_BOOT" new-boot.img

OUTPUT_DIR="/content/build_output"
mkdir -p "$OUTPUT_DIR"
cp -f new-boot.img "$OUTPUT_DIR/boot.img"
cp -f new-boot.img "$OUTPUT_DIR/BakaSU-A035F-V2.1.0.img"

cd "$OUTPUT_DIR"
echo "📦 Packaging Odin .tar..."
tar -H ustar -c boot.img > BakaSU-A035F-V2.1.0.tar
rm -rf "$WORK_DIR"

echo ""
echo "========================================================"
echo "🎉 REPACK & PACKAGING SUCCESSFUL!"
echo "========================================================"
ls -lh "$OUTPUT_DIR/BakaSU-A035F-V2.1.0.tar" "$OUTPUT_DIR/BakaSU-A035F-V2.1.0.img"
echo ""
echo "🔒 Checksums (SHA-256):"
sha256sum BakaSU-A035F-V2.1.0.tar BakaSU-A035F-V2.1.0.img
