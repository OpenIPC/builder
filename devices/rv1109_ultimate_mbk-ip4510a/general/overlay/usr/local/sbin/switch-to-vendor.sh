#!/bin/sh
# Switch to the stock slot: mount the vendor rootfs read-only and run its
# updateEngine in place. No vendor binary is copied into OpenIPC.
set -e
case "$(cat /proc/cmdline 2>/dev/null)" in
	*slot_suffix=_a*) OTHER=p7 ;;
	*slot_suffix=_b*) OTHER=p6 ;;
	*) echo "switch-to-vendor: no slot_suffix in /proc/cmdline" >&2; exit 1 ;;
esac

mkdir -p /mnt/vendor /dev/block/by-name
grep -q ' /mnt/vendor ' /proc/mounts || \
	mount -t squashfs -o ro "/dev/mmcblk0${OTHER}" /mnt/vendor

# p3 is misc in this board's GPT (p4/p5 boot_a/b, p6/p7 system_a/b).
ln -sf /dev/mmcblk0p3 /dev/block/by-name/misc

exec env LD_LIBRARY_PATH=/mnt/vendor/usr/lib \
	/mnt/vendor/usr/bin/updateEngine --misc=other --reboot
