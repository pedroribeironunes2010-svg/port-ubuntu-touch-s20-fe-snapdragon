#!/usr/bin/env bash
# Compila o kernel r8q (Halium) num PC x86_64 Ubuntu 24.04.
# Dependências: clang-20 lld-20 llvm-20 gcc-aarch64-linux-gnu gcc-arm-linux-gnueabi
#               bc bison flex libssl-dev libelf-dev cpio lz4 device-tree-compiler python3 pahole
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=${SRC:-$HERE/../work/kernel}
OUT=${OUT:-$HERE/../work/out}
REPO=https://github.com/doubledashdot/not_samsung.sm8250-4.19
COMMIT=a265508933bbecb682e45e3b956d95bf4426d60b

if [ ! -d "$SRC/.git" ]; then
    git init -q "$SRC"
    git -C "$SRC" fetch --depth 1 "$REPO" "$COMMIT"
    git -C "$SRC" checkout -q FETCH_HEAD
    git -C "$SRC" submodule update --init --depth 1
fi
cp "$HERE/halium.config" "$SRC/arch/arm64/configs/vendor/halium.config"
mkdir -p "$OUT"
OUT=$(cd "$OUT" && pwd)

export PATH=/usr/lib/llvm-20/bin:$PATH PROJECT_NAME=r8q PLATFORM_VERSION=11
M=(-C "$SRC" O="$OUT" ARCH=arm64 LLVM=1 LLVM_IAS=1
   CROSS_COMPILE=aarch64-linux-gnu- CROSS_COMPILE_ARM32=arm-linux-gnueabi-)

make "${M[@]}" vendor/kona-perf_defconfig vendor/samsung/kona-sec-common.config \
    vendor/samsung/r8q.config vendor/not/ksu.config vendor/not/localversion.config \
    vendor/halium.config
make "${M[@]}" olddefconfig
make "${M[@]}" KCFLAGS="-O3 -mtune=cortex-a77" -j"$(nproc)" Image.gz dtbs dtbo.img
