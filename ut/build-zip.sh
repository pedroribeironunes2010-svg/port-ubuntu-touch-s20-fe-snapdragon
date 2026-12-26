#!/usr/bin/env bash
# Monta o zip do Ubuntu Touch (20.04, Halium 11) para TWRP. Rodar como root,
# depois de kernel/build.sh. Precisa de: e2fsprogs zip curl git python3 (~12 GB livres).
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
W=$HERE/../work
OUT=$(cd "${OUT:-$W/out}" && pwd)
BOOT=$OUT/arch/arm64/boot
J=https://ci.ubports.com/job
mkdir -p "$W/dl" "$W/zip"

# TAR: precisa de um tar que preserve os links simbólicos do rootfs
TAR=${TAR:-tar}
get() { [ -s "$W/dl/$1" ] || curl -sSfL -o "$W/dl/$1" "$2"; }
get gsi.tar.xz "$J/UBportsCommunityPortsJenkinsCI/job/ubports%252Fporting%252Fcommunity-ports%252Fjenkins-ci%252Fgeneric_arm64/job/halium-11.0/lastSuccessfulBuild/artifact/halium_halium_arm64.tar.xz"
get rootfs.tar.gz "$J/ubuntu-touch-rootfs/job/ubports%252Ffocal/lastSuccessfulBuild/artifact/ubuntu-touch-android9plus-rootfs-arm64.tar.gz"
get initrd.img https://github.com/halium/initramfs-tools-halium/releases/download/dynparts/initrd.img-touch-arm64
[ -d "$W/dl/mkbootimg" ] || git clone -q --depth 1 -b lineage-20.0 \
    https://github.com/LineageOS/android_system_tools_mkbootimg "$W/dl/mkbootimg"

# boot.img
find "$BOOT/dts/vendor/qcom" -name '*.dtb' | sort | xargs cat > "$W/zip/dtb"
python3 "$W/dl/mkbootimg/mkbootimg.py" --header_version 2 \
    --kernel "$BOOT/Image" --ramdisk "$W/dl/initrd.img" --dtb "$W/zip/dtb" \
    --base 0x0 --kernel_offset 0x00008000 --ramdisk_offset 0x02000000 \
    --second_offset 0x0 --tags_offset 0x01e00000 --dtb_offset 0x01f00000 --pagesize 4096 \
    --os_version 11.0.0 --os_patch_level 2025-01 \
    --cmdline "console=tty0 androidboot.hardware=qcom lpm_levels.sleep_disabled=1 video=vfb:640x400,bpp=32,memsize=3072000 msm_rtb.filter=0x237 service_locator.enable=1 androidboot.usbcontroller=a600000.dwc3 swiotlb=2048 firmware_class.path=/vendor/firmware_mnt/image loop.max_part=7 apparmor=1 security=apparmor androidboot.selinux=permissive" \
    -o "$W/zip/boot.img"
printf SEANDROIDENFORCE >> "$W/zip/boot.img"
[ "$(stat -c%s "$W/zip/boot.img")" -le 67108864 ] || { echo "boot.img maior que 64 MiB"; exit 1; }
rm "$W/zip/dtb"
cp "$BOOT/dtbo.img" "$W/zip/"

# rootfs.img
R=$W/rootfs
rm -rf "$R" "$W/zip/rootfs.img"; mkdir -p "$R"
"$TAR" xpzf "$W/dl/rootfs.tar.gz" --numeric-owner -C "$R"
"$TAR" xpJf "$W/dl/gsi.tar.xz" --numeric-owner -C "$R" --strip-components=1 system
[ -L "$R/sbin" ] && [ -L "$R/data" ] || { echo "links não preservados; defina TAR"; exit 1; }
COMMON=$W/dl/sm8250-common
[ -d "$COMMON" ] || git clone -q --depth 1 -b lineage-24.0 \
    https://github.com/LineageOS/android_device_samsung_sm8250-common "$COMMON"
python3 -I "$HERE/overlay.py" "$R" "$COMMON/init/ueventd.qcom.rc"
mke2fs -q -t ext4 -d "$R" "$W/zip/rootfs.img" 3584M
rm -rf "$R"

cp -r "$HERE/META-INF" "$W/zip/"
(cd "$W/zip" && sha256sum boot.img dtbo.img >sha256sums)
rm -f "$W/ubuntu-touch-r8q-experimental.zip"
(cd "$W/zip" && zip -qr "$W/ubuntu-touch-r8q-experimental.zip" META-INF sha256sums boot.img dtbo.img rootfs.img)
ls -l "$W/ubuntu-touch-r8q-experimental.zip"
