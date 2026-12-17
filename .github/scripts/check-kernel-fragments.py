#!/usr/bin/env python3
"""Check that the firmware kernel config fragments reached the build.

WHY THIS EXISTS. builder.sh copies devices/<device>/* over a fresh firmware
clone before building, so a file a device ships replaces firmware's copy
outright. A device defconfig is one of those files, and a defconfig line is
not merged with the line it replaces -- it *is* the line:

    BR2_LINUX_KERNEL_CONFIG_FRAGMENT_FILES="$(EXTERNAL_VENDOR)/board/$(OPENIPC_SOC_FAMILY)/gk7102ca_393_2m_4g_cmdline.config"

firmware's gk7102ca_lite_defconfig also lists gk7102ca.lite.config there, and
the device copy silently dropped it. Nothing failed: the build went green, the
image booted, and the board's GPIO block simply never switched to the v1_30
generation the vendor U-Boot demands -- so every pin of the board table,
including the microSD slot's, read garbage (OpenIPC/linux#436, #491). The
image shipped that way.

WHAT THIS CHECKS, per device of the build matrix, against the firmware clone
the build just produced (--tree openipc):

  1. the device defconfig still lists every fragment firmware's platform
     defconfig (the first two '_' fields of the device name) lists. Tokens
     compare on the path after `board/`, so $(EXTERNAL_VENDOR) versus any
     other external spelling compares equal;
  2. every CONFIG_X=y those fragment files set is CONFIG_X=y in the kernel
     .config the build actually produced. A fragment can be listed and still
     not land: olddefconfig drops symbols the kernel source lacks without a
     word -- the mtdsplit lesson behind the dl-cache pruning in master.yml.

Both halves are needed: the first catches the defconfig clobber, the second
catches a fragment that is listed but ineffective.

DELIBERATE SKIPS -- a note and exit 0, never a failure: no device defconfig
under any br-ext-chip-*/configs; the platform defconfig missing, or *being*
the device defconfig (a "common" device whose name is its platform's); a
platform defconfig that sets no fragments; no built kernel .config to check
symbols against. A skip means this check has nothing to say about that device
-- the note says which, so a silent skip cannot be mistaken for a pass.

WHAT IT CANNOT SEE is firmware itself dropping a fragment from a platform
defconfig, or a board config drifting in firmware's tree: that is the
scheduled drift checker's territory, not a per-build gate's.

Usage:
    check-kernel-fragments.py --tree openipc --device gk7102ca_lite_393-2m-4g
    check-kernel-fragments.py --self-test   # check this checker still bites
"""

import argparse
import io
import re
import sys
import tempfile
from pathlib import Path

FRAGMENT_VAR = "BR2_LINUX_KERNEL_CONFIG_FRAGMENT_FILES"

# The whole point is a defconfig line, so match a plain assignment; a value
# quoted (the only way to carry more than one fragment) or bare (one token).
FRAGMENT_LINE = re.compile(r"^\s*" + FRAGMENT_VAR + r"\s*=\s*(.+?)\s*$")

# Fragments are hand-written: enforce only what Kconfig merges as enabled.
# `# CONFIG_X is not set` and CONFIG_X=m are deliberately not required.
CONFIG_SET_Y = re.compile(r"^\s*(CONFIG_[A-Za-z0-9_]+)=y\s*$")
CONFIG_ANY = re.compile(r"^\s*(CONFIG_[A-Za-z0-9_]+)=(\S+)\s*$")


def find_defconfig(tree, name):
    """First br-ext-chip-*/configs/<name>_defconfig in the clone, if any."""
    for chip in sorted(tree.glob("br-ext-chip-*")):
        candidate = chip / "configs" / f"{name}_defconfig"
        if candidate.is_file():
            return candidate
    return None


def fragment_value(defconfig):
    """The assigned value of FRAGMENT_VAR, or None when the line is absent."""
    for line in defconfig.read_text(errors="replace").splitlines():
        match = FRAGMENT_LINE.match(line)
        if match:
            value = match.group(1).strip()
            if len(value) >= 2 and value[0] == '"' and value[-1] == '"':
                value = value[1:-1]
            return value
    return None


def normalize_fragment(token):
    """Reduce a fragment token to the part that identifies the file.

    $(EXTERNAL_VENDOR)/board/$(OPENIPC_SOC_FAMILY)/foo.config and
    $(BR2_EXTERNAL_FOO_PATH)/board/gk710x/foo.config are the same file with
    different variable spellings; what may not differ is the path after
    board/. A token without board/ is compared by its basename.
    """
    marker = token.find("board/")
    if marker >= 0:
        return token[marker + len("board/"):]
    return token.rsplit("/", 1)[-1]


def find_fragment_file(tree, token):
    """The fragment file a token points at, wherever its family dir sits."""
    name = normalize_fragment(token).rsplit("/", 1)[-1]
    matches = sorted(tree.glob(f"br-ext-chip-*/board/**/{name}"))
    return matches[0] if matches else None


def built_kernel_configs(tree):
    """Every output/build/linux-*/.config, merged into one symbol map.

    First seen wins on conflict; a symbol absent from the map is one no built
    .config sets, which is exactly how olddefconfig's silence looks here.
    """
    configs = sorted(tree.glob("output/build/linux-*/.config"))
    symbols = {}
    for config in configs:
        for line in config.read_text(errors="replace").splitlines():
            match = CONFIG_ANY.match(line)
            if match:
                symbols.setdefault(match.group(1), match.group(2))
    return configs, symbols


def check(tree, device, out):
    """Print findings for one device; return a process exit code."""
    tree = Path(tree)

    device_defconfig = find_defconfig(tree, device)
    if device_defconfig is None:
        print(f"note: no {device}_defconfig under {tree}/br-ext-chip-*/configs; "
              f"nothing to check", file=out)
        return 0

    platform = "_".join(device.split("_")[:2])
    platform_defconfig = find_defconfig(tree, platform)
    if platform_defconfig is None:
        print(f"note: no {platform}_defconfig in firmware; cannot tell which "
              f"kernel fragments firmware asks for", file=out)
        return 0
    if platform_defconfig.resolve() == device_defconfig.resolve():
        print(f"note: {device}_defconfig is firmware's own {platform}_defconfig; "
              f"nothing device-specific to check", file=out)
        return 0

    firmware_value = fragment_value(platform_defconfig)
    if not firmware_value:  # absent, or set empty
        print(f"note: {platform}_defconfig sets no {FRAGMENT_VAR}; "
              f"nothing to check", file=out)
        return 0
    firmware_fragments = firmware_value.split()

    device_value = fragment_value(device_defconfig) or ""
    device_fragments = {normalize_fragment(t) for t in device_value.split()}
    missing = [t for t in firmware_fragments
               if normalize_fragment(t) not in device_fragments]
    for fragment in missing:
        print(f"::error::device {device} replaces {FRAGMENT_VAR} and drops "
              f"firmware fragment {fragment}; add it next to the device's own "
              f"fragment", file=out)

    built_paths, built_symbols = built_kernel_configs(tree)
    if not built_paths:
        print(f"note: no built kernel .config under {tree}/output/build/linux-*/; "
              f"the symbol half is skipped", file=out)

    dropped_symbols = 0
    checked_symbols = 0
    for fragment in firmware_fragments:
        path = find_fragment_file(tree, fragment)
        if path is None:
            print(f"note: fragment {fragment} not found under "
                  f"{tree}/br-ext-chip-*/board/; its symbols are not checked",
                  file=out)
            continue
        if not built_paths:
            continue
        for line in path.read_text(errors="replace").splitlines():
            match = CONFIG_SET_Y.match(line)
            if not match:
                continue
            checked_symbols += 1
            symbol = match.group(1)
            actual = built_symbols.get(symbol)
            if actual != "y":
                dropped_symbols += 1
                state = f"{symbol}={actual}" if actual is not None \
                    else f"{symbol} not set"
                print(f"::error::device {device}: firmware fragment {fragment} "
                      f"sets {symbol}=y but the built kernel .config has "
                      f"{state}", file=out)

    if missing or dropped_symbols:
        print(f"check-kernel-fragments: {device}: {len(missing)} dropped "
              f"fragment(s), {dropped_symbols} lost symbol(s)", file=out)
        return 1

    print(f"kernel fragments ok: {device} ({len(firmware_fragments)} "
          f"fragment(s) from firmware, {checked_symbols} symbol(s))", file=out)
    return 0


def self_test():
    """Prove the checker still catches the clobber it was written for.

    Each case builds a throwaway firmware clone: one chip, a board dir with
    two fragment files, a platform defconfig asking for both, a device
    defconfig per case, and a built kernel .config per case. TemporaryDirectory
    takes the tree away again, so the test leaves nothing behind.
    """
    ok = True

    def case(name, device_defconfig, built_config, want_code, want_text=None,
             device="fakeplat_lite_dev-1"):
        nonlocal ok
        with tempfile.TemporaryDirectory() as tmp:
            tree = Path(tmp)
            board = tree / "br-ext-chip-fake" / "board" / "fakefam"
            configs = tree / "br-ext-chip-fake" / "configs"
            board.mkdir(parents=True)
            configs.mkdir(parents=True)
            # The stand-in for gk7102ca.lite.config: the board-specific symbol
            # only the firmware fragment carries.
            (board / "fakefam.lite.config").write_text(
                "# the v1_30 GPIO block\nCONFIG_FAKE_GPIO_V1_30=y\n")
            (board / "fakefam_cmdline.config").write_text(
                "CONFIG_CMDLINE_OVERRIDE=y\n")
            (configs / "fakeplat_lite_defconfig").write_text(
                f'{FRAGMENT_VAR}="$(EXTERNAL_VENDOR)/board/'
                '$(OPENIPC_SOC_FAMILY)/fakefam.lite.config '
                '$(EXTERNAL_VENDOR)/board/$(OPENIPC_SOC_FAMILY)/'
                'fakefam_cmdline.config"\n')
            (configs / f"{device}_defconfig").write_text(device_defconfig)
            build = tree / "output" / "build" / "linux-custom"
            build.mkdir(parents=True)
            (build / ".config").write_text(built_config)
            out = io.StringIO()
            code = check(tree, device, out)
        text = out.getvalue()
        if code == want_code and (want_text is None or want_text in text):
            print(f"ok   self-test: {name}")
        else:
            ok = False
            print(f"FAIL self-test: {name}: exit {code}, expected {want_code}"
                  + (f" with {want_text!r} in the output" if want_text else ""))
            for line in text.splitlines():
                print(f"     | {line}")

    lite = "$(EXTERNAL_VENDOR)/board/$(OPENIPC_SOC_FAMILY)/fakefam.lite.config"
    cmdline = ("$(EXTERNAL_VENDOR)/board/$(OPENIPC_SOC_FAMILY)/"
               "fakefam_cmdline.config")

    case(
        "device keeps every firmware fragment and the symbols land",
        f'{FRAGMENT_VAR}="{lite} {cmdline}"\n',
        "CONFIG_FAKE_GPIO_V1_30=y\nCONFIG_CMDLINE_OVERRIDE=y\n",
        0,
        "kernel fragments ok: fakeplat_lite_dev-1 (2 fragment(s) from "
        "firmware, 2 symbol(s))",
    )
    case(
        "device defconfig clobbers the firmware fragment",
        f'{FRAGMENT_VAR}="{cmdline}"\n',
        "CONFIG_FAKE_GPIO_V1_30=y\nCONFIG_CMDLINE_OVERRIDE=y\n",
        1,
        f"drops firmware fragment {lite}",
    )
    case(
        "listed fragment whose symbol olddefconfig dropped",
        f'{FRAGMENT_VAR}="{lite} {cmdline}"\n',
        "# CONFIG_FAKE_GPIO_V1_30 is not set\nCONFIG_CMDLINE_OVERRIDE=y\n",
        1,
        "sets CONFIG_FAKE_GPIO_V1_30=y but the built kernel .config has "
        "CONFIG_FAKE_GPIO_V1_30 not set",
    )
    case(
        "common device: the platform defconfig is not a thing",
        f'{FRAGMENT_VAR}="{cmdline}"\n',
        "CONFIG_FAKE_GPIO_V1_30=y\n",
        0,
        device="fakecommon_v1",
    )

    if not ok:
        print("check-kernel-fragments: self-test FAILED")
        return 1
    print("check-kernel-fragments: self-test ok (4 case(s))")
    return 0


def main(argv):
    parser = argparse.ArgumentParser(
        description="Check that the firmware kernel config fragments a device "
                    "defconfig is supposed to carry reached the built kernel "
                    ".config.")
    parser.add_argument("--tree", default="openipc",
                        help="firmware clone the build produced (default: "
                             "openipc, as master.yml lays it out)")
    parser.add_argument("--device",
                        help="device name from the build matrix, e.g. "
                             "gk7102ca_lite_393-2m-4g")
    parser.add_argument("--self-test", action="store_true",
                        help="run the checker against throwaway trees instead")
    args = parser.parse_args(argv)
    if args.self_test:
        return self_test()
    if not args.device:
        parser.error("--device is required unless --self-test")
    return check(Path(args.tree), args.device, sys.stdout)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
