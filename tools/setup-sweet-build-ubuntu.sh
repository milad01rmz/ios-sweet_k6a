#!/usr/bin/env bash
# Prepare an Ubuntu 24.04 WSL2 build environment. Run as the normal user.
set -euo pipefail
if [ "$(id -u)" -eq 0 ]; then
    echo "Run as a normal user with sudo access." >&2
    exit 1
fi
sudo apt-get update
sudo apt-get install -y build-essential gcc-aarch64-linux-gnu binutils-aarch64-linux-gnu \
    python3 python3-venv git curl ca-certificates gawk cpio gzip xz-utils rsync cmake \
    ninja-build pkg-config libfuse3-dev fuse3 libbz2-dev libattr1-dev zlib1g-dev \
    hfsprogs mkbootimg device-tree-compiler
work="$HOME/sweet-build-tools"
mkdir -p "$work"
if [ ! -d "$work/apfs-fuse/.git" ]; then
    git clone --no-checkout https://github.com/sgan81/apfs-fuse.git "$work/apfs-fuse"
fi
git -C "$work/apfs-fuse" checkout --detach 66b86bd525e8cb90f9012543be89b1f092b75cf3
git -C "$work/apfs-fuse" submodule update --init --recursive
test "$(git -C "$work/apfs-fuse/3rdparty/lzfse" rev-parse HEAD)" = e634ca58b4821d9f3d560cdc6df5dec02ffc93fd
cmake -S "$work/apfs-fuse" -B "$work/apfs-build" -DUSE_FUSE3=ON
cmake --build "$work/apfs-build" --target apfs-fuse -j "$(nproc)"
sudo install -m 755 "$work/apfs-build/apfs-fuse" /usr/local/bin/apfs-fuse
cmake -S "$work/apfs-fuse/3rdparty/lzfse" -B "$work/lzfse-build" -DBUILD_SHARED_LIBS=OFF
cmake --build "$work/lzfse-build" --target lzfse_cli -j "$(nproc)"
sudo install -m 755 "$work/lzfse-build/lzfse" /usr/local/bin/lzfse
for tool in python3 aarch64-linux-gnu-gcc aarch64-linux-gnu-objcopy aarch64-linux-gnu-readelf \
    aarch64-linux-gnu-nm mkbootimg lzfse gcc gawk cpio gzip apfs-fuse mkfs.hfsplus rsync; do
    command -v "$tool" || { echo "Missing $tool" >&2; exit 1; }
done
grep -E 'hfsplus|fuse' /proc/filesystems || true
echo "Build tools installed. Verify filesystem mount support before constructing the root."
