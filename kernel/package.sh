#!/usr/bin/env bash
# Empacota o kernel compilado num zip AnyKernel3 (rodar depois do build.sh).
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
OUT=$(cd "${OUT:-$HERE/../work/out}" && pwd)
AK=$HERE/../work/anykernel
BOOT=$OUT/arch/arm64/boot
ZIP=$HERE/../work/halium-r8q-kernel-experimental.zip

rm -rf "$AK" "$ZIP"
git clone -q --depth 1 -b r8q https://github.com/notkernel-oss/AnyKernel3 "$AK"
sed -i 's/^kernel.string=.*/kernel.string=Halium r8q EXPERIMENTAL (base: not_kernel)/' "$AK/anykernel.sh"
cp "$BOOT/Image.gz" "$BOOT/dtbo.img" "$AK/"
find "$BOOT/dts/vendor/qcom" -name '*.dtb' | sort | xargs cat > "$AK/dtb"
(cd "$AK" && zip -qr9 "$ZIP" . -x '.git/*' README.md '*placeholder')
echo "$ZIP"
