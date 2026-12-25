#!/bin/bash
#
# OpenIPC | version 2023.11.30

# Autoupdate BUILDER repo
# Remove old building folder (for full rebuild)
# Download OpenIPC repo
# Copy files from Device Overlay
# Build Firmware
# Copy Kernel and Rootfs to Archive
# Copy Kernel and Rootfs to TFTP server

DEVICE="$1"
BUILDER_DIR=$(pwd)
FIRMWARE_DIR="${BUILDER_DIR}/openipc"
TIMESTAMP=$(date +"%Y%m%d%H%M")
VERSION=$(stat -c"%Y" $0)

echo_c() {
    # 30 grey, 31 red, 32 green, 33 yellow, 34 blue, 35 magenta, 36 cyan, 37 white
    t="\e[1;$1m$2\e[0m" || t="$2"
    echo -e "$t"
}

autoup_rootfs() {
    DT=$(date +"%y.%m.%d")
    OPENIPC_VER=$(echo OpenIPC v${DT:0:1}.${DT:1})
    SOC=$(echo ${DEVICE} | cut -d_ -f1)

    echo_c 34 "\nDownloading u-boot created by OpenIPC"
    rm -f ./output/images/u-boot-${SOC}-nor.bin
    curl --fail --show-error --location --output ./output/images/u-boot-${SOC}-nor.bin \
        https://github.com/OpenIPC/firmware/releases/download/latest/u-boot-${SOC}-nor.bin ||
        { echo_c 31 "\nCannot download u-boot-${SOC}-nor.bin"; return 1; }

    echo_c 34 "\nMaking autoupdate u-boot image"
    ./output/host/bin/mkimage -A arm -O linux -T firmware -n "$OPENIPC_VER" \
        -a 0x0 -e 0x50000 -d ./output/images/u-boot-${SOC}-nor.bin \
        ./output/images/autoupdate-uboot.img

    echo_c 34 "\nMaking autoupdate kernel image"
    ./output/host/bin/mkimage -A arm -O linux -T kernel -C none -n "$OPENIPC_VER" \
        -a 0x50000 -e 0x250000 -d ./output/images/uImage.${SOC} \
        ./output/images/autoupdate-kernel.img

    echo_c 34 "\nMaking autoupdate rootfs image"
    ./output/host/bin/mkimage -A arm -O linux -T filesystem -n "$OPENIPC_VER" \
        -a 0x250000 -e 0x750000 -d ./output/images/rootfs.squashfs.${SOC} \
        ./output/images/autoupdate-rootfs.img
}

copy_to_archive() {
    echo_c 32 "Copying files to local archive"
    DEST="${BUILDER_DIR}/archive/${DEVICE}/${TIMESTAMP}"
    mkdir -p "${DEST}"
    # Each pattern is optional: a NOR board ships squashfs + uImage, while an
    # SD/eMMC board ships a single .tgz. For the RV1109 eMMC target also keep
    # the boot image and rootfs that go into that package, so a local archive
    # is usable without unpacking it. Unmatched patterns are skipped instead of
    # handing the literal glob to cp.
    for pattern in \
        "${FIRMWARE_DIR}/output/images/rootfs.squashfs."* \
        "${FIRMWARE_DIR}/output/images/uImage."* \
        "${FIRMWARE_DIR}/output/images/"*.tar \
        "${FIRMWARE_DIR}/output/images/openipc."*.tgz \
        "${FIRMWARE_DIR}/output/images/zboot.img" \
        "${FIRMWARE_DIR}/output/images/rootfs.ext2" \
        "${FIRMWARE_DIR}/output/images/flash.fls"; do
        if [ -e "${pattern}" ]; then
            cp -a "${pattern}" "${DEST}/"
        fi
    done

    cp -a ${FIRMWARE_DIR}/output/images/sizes.*.json \
        "${DEST}" 2>/dev/null || true

    if [ -f "${FIRMWARE_DIR}/output/images/autoupdate-kernel.img" ]; then
        cp -a ${FIRMWARE_DIR}/output/images/autoupdate* ${BUILDER_DIR}/archive/${DEVICE}/${TIMESTAMP}
    fi

    echo_c 35 "\nAssembled firmware available in:"
    tree -C "${BUILDER_DIR}/archive/${DEVICE}/${TIMESTAMP}"

    if $(echo ${DEVICE} | grep -q hi3518ev200_lite); then
        autoup_rootfs
    fi
}

copy_to_tftp() {
    echo_c 32 "\nCopying files to a TFTP server using SCP protocol"
    scp -r \
        ${FIRMWARE_DIR}/output/images/rootfs.squashfs.* \
        ${FIRMWARE_DIR}/output/images/uImage.* \
        ${FIRMWARE_DIR}/output/images/openipc.*.tgz \
        ${TFTP_STORAGE}

    if [ -f "${FIRMWARE_DIR}/output/images/autoupdate-kernel.img" ]; then
        scp -r ${FIRMWARE_DIR}/output/images/autoupdate* ${TFTP_STORAGE}
    fi
}

select_device() {
    AVAILABLE_DEVICES=$(find devices -name *_defconfig | sort | cut -d/ -f5)
    cmd="whiptail --title \"Available devices\" --menu \"Please select a device from the list below:\" 20 70 12"
    for p in ${AVAILABLE_DEVICES//_defconfig}; do cmd="${cmd} \"$p\" \"\""; done
    DEVICE=$(eval "${cmd} 3>&1 1>&2 2>&3")
    if [ $? != 0 ]; then
        echo_c 31 "Cancelled."
        exit 1
    fi
}

copy_extra_packages() {
    extra_package=${BUILDER_DIR}/package
    firmware_package=${FIRMWARE_DIR}/general/package
    cp -afv $extra_package/* $firmware_package
    package_list_file=$firmware_package/Config.in
    for f in "$extra_package"/*
    do
        package_name=$(basename $f)
        if ! grep -Fq "$package_name" $package_list_file
        then
            printf 'source "$BR2_EXTERNAL_GENERAL_PATH/package/%s/Config.in"\n' $package_name >> $package_list_file
        fi
    done
}

echo_c 37 "Experimental system for building OpenIPC firmware for known devices"
echo_c 30 "https://openipc.org/"
echo_c 30 "Version: ${VERSION}"

while [ -z "${DEVICE}" ]; do select_device; done

echo_c 31 "\nStarting a device for ${DEVICE}"
ITEM=$(find devices -name ${DEVICE}_defconfig | cut -d/ -f1,2)
tree -C "${ITEM}"

sleep 3

echo_c 33 "\nUpdating Builder"
git pull

rm -rf openipc
# OPENIPC_FW_REPO selects the firmware repo to clone (default: OpenIPC/firmware)
# — point it at a fork to build changes that are not merged upstream yet.
# OPENIPC_FW_REV pins a specific ref (branch, tag, or SHA) on that repo for
# cross-repo bisect of size/regression issues — set by build-one.yml's
# firmware_ref input. When unset, clones HEAD of the default branch as before.
FW_REPO="${OPENIPC_FW_REPO:-https://github.com/OpenIPC/firmware.git}"
if [ ! -d "$FIRMWARE_DIR" ]; then
    if [ -n "$OPENIPC_FW_REV" ]; then
        echo_c 33 "\nDownloading Firmware @ ${OPENIPC_FW_REV}"
        git clone "$FW_REPO" "$FIRMWARE_DIR" || exit 1
        # A ref missing from the selected repo would leave its default branch
        # checked out; without this the build proceeds and may publish an
        # image built from the wrong firmware. Exit 64, distinct from a
        # transient clone/build failure, so the caller can fail fast instead
        # of retrying a deterministic miss through the backoff budget.
        git -C "$FIRMWARE_DIR" checkout "$OPENIPC_FW_REV" || exit 64
    else
        echo_c 33 "\nDownloading Firmware"
        git clone --depth=1 "$FW_REPO" "$FIRMWARE_DIR" || exit 1
    fi
    cd "$FIRMWARE_DIR" || exit 1
else
    echo_c 33 "\nUpdating Firmware"
    cd "$FIRMWARE_DIR"
    # git reset HEAD --hard
    # git pull --rebase
fi

echo_c 33 "\nCopying extra packages"
copy_extra_packages

echo_c 33 "\nCopying device files"
cp -afv ${BUILDER_DIR}/${ITEM}/* ${FIRMWARE_DIR}

echo_c 33 "\nBuilding the device"
# Propagate make's status. Without this the script ALWAYS exits 0: the result is
# discarded, copy_to_archive then runs over an empty output/images and still
# prints "Assembled firmware available in:", and the caller sees success over an
# empty directory.
#
# The expensive consequence is in CI. master.yml calls this inside a retry loop
# written as `bash builder.sh ${NAME} && break`, wrapped in a six-step backoff
# meant to absorb transient toolchain and CDN flakes. A script that cannot fail
# breaks on the first attempt, so the budget never retried anything and the
# `exit 1` after the loop was unreachable — a genuinely failed build reported
# green instead of being re-attempted.
#
# Explicit rather than `set -e` at the top: this script does a lot of unguarded
# cp/rm/cd, and enabling errexit globally would change failure behaviour well
# beyond this line.
make BOARD=${DEVICE}
BUILD_RC=$?
if [ ${BUILD_RC} -ne 0 ]; then
    echo_c 31 "\nBuild FAILED (make exited ${BUILD_RC}) - not archiving"
    exit ${BUILD_RC}
fi

# Best-effort: emit per-package/per-kernel-module size JSON next to the .tgz.
# Target lives in firmware's Makefile (PR #2166); ignore failure so legacy
# pinned firmware refs without the target don't sink the build.
make BOARD=${DEVICE} size-report || true

copy_to_archive
echo_c 35 "\nDone"
cd "$BUILDER_DIR"
