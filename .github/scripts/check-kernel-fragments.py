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
     defconfig (the first two '_' fields of the device name) lists. The
     platform defconfig is read from the clone's HEAD, not from the working
     tree: builder.sh has already copied device files over the clone, and
     devices/common ships platform defconfigs of its own, so the tree's copy
     could otherwise stand in for firmware's -- and mask, or become, the
     baseline. Tokens resolve the way the build resolves them:
     $(EXTERNAL_VENDOR) is br-ext-chip-$(BR2_OPENIPC_SOC_VENDOR) (firmware's
     general/external.mk), $(OPENIPC_SOC_FAMILY) is the defconfig's
     BR2_OPENIPC_SOC_FAMILY -- so a variable spelling and its literal
     expansion compare equal, and what compares is the chip tree together
     with the full path inside it, never a basename: a same-named file in
     another chip's tree does not stand in for firmware's fragment;
  2. every CONFIG_X=y those fragment files set is CONFIG_X=y in the kernel
     .config the build actually produced. A fragment can be listed and still
     not land: olddefconfig drops symbols the kernel source lacks without a
     word -- the mtdsplit lesson behind the dl-cache pruning in master.yml.
     The fragment files are read from the clone's HEAD, too: a device copy
     that strips a fragment file is the clobber again, one file down, and
     the built .config has to answer for firmware's symbols, not the
     overlay's.

Both halves are needed: the first catches the defconfig clobber, the second
catches a fragment that is listed but ineffective.

DELIBERATE SKIPS -- a note and exit 0, never a failure: no device defconfig
under any br-ext-chip-*/configs; the tree is not a readable firmware clone
(no .git, no git), so firmware's own copies cannot be told from device
copies; the platform defconfig missing from firmware, or *being* the device
defconfig and unchanged from firmware's copy (a "common" device whose name
is its platform's); a platform defconfig that sets no fragments; no built
kernel .config to check symbols against. A skip means this check has nothing
to say about that device -- the note says which, so a silent skip cannot be
mistaken for a pass.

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
import subprocess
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

# The vendor and family a defconfig builds for: the build expands
# $(EXTERNAL_VENDOR) and $(OPENIPC_SOC_FAMILY) with them, so they decide
# which br-ext-chip-*/board/ directory a fragment token points at.
SOC_VENDOR_LINE = re.compile(r'^\s*BR2_OPENIPC_SOC_VENDOR\s*=\s*"?([^"\n]*)"?\s*$')
SOC_FAMILY_LINE = re.compile(r'^\s*BR2_OPENIPC_SOC_FAMILY\s*=\s*"?([^"\n]*)"?\s*$')

# A fragment token names a chip external's directory, whether spelled as the
# variable firmware defines, the name buildroot gives a registered external,
# or the literal directory: $(EXTERNAL_VENDOR), $(BR2_EXTERNAL_GOKE_PATH),
# br-ext-chip-goke. The BR2_EXTERNAL_* spelling's infix is that external's
# name, which for firmware's tree is the chip: FAKE lowercased is
# br-ext-chip-fake. Resolving rewrites only the variables and keeps the chip
# in the path, so tokens naming different chip trees never compare equal.
EXTERNAL_VAR = re.compile(r"\$\(BR2_EXTERNAL_([A-Za-z0-9_]+)_PATH\)")


def find_defconfig(tree, name):
    """First br-ext-chip-*/configs/<name>_defconfig in the clone, if any."""
    for chip in sorted(tree.glob("br-ext-chip-*")):
        candidate = chip / "configs" / f"{name}_defconfig"
        if candidate.is_file():
            return candidate
    return None


def fragment_value(defconfig_text):
    """The assigned value of FRAGMENT_VAR, or None when the line is absent."""
    for line in defconfig_text.splitlines():
        match = FRAGMENT_LINE.match(line)
        if match:
            value = match.group(1).strip()
            if len(value) >= 2 and value[0] == '"' and value[-1] == '"':
                value = value[1:-1]
            return value
    return None


def soc_context(defconfig_text):
    """The (vendor, family) a defconfig builds for, either possibly None.

    They are what the build expands $(EXTERNAL_VENDOR) and
    $(OPENIPC_SOC_FAMILY) with, so a fragment token is only as resolvable as
    the defconfig's own SOC lines make it.
    """
    vendor = family = None
    for line in defconfig_text.splitlines():
        match = SOC_VENDOR_LINE.match(line)
        if match and match.group(1):
            vendor = match.group(1)
        match = SOC_FAMILY_LINE.match(line)
        if match and match.group(1):
            family = match.group(1)
    return vendor, family


def resolve_fragment(token, vendor, family):
    """A fragment token as the firmware-root path the build would read.

    $(EXTERNAL_VENDOR)/board/$(OPENIPC_SOC_FAMILY)/foo.config,
    $(BR2_EXTERNAL_GOKE_PATH)/board/gk7205v200/foo.config and
    br-ext-chip-goke/board/gk7205v200/foo.config all resolve to
    br-ext-chip-goke/board/gk7205v200/foo.config: the chip stays in the
    path, so tokens naming different chip trees resolve differently no
    matter how the paths inside those trees match. A variable this build
    gives no value stays spelled out: an unresolvable token is compared and
    reported as such, never matched on a basename.
    """
    resolved = token
    if family:
        resolved = resolved.replace("$(OPENIPC_SOC_FAMILY)", family)
    if vendor:
        resolved = resolved.replace("$(EXTERNAL_VENDOR)",
                                    f"br-ext-chip-{vendor}")
    return EXTERNAL_VAR.sub(
        lambda match: f"br-ext-chip-{match.group(1).lower()}", resolved)


def find_fragment_file(tree, token, vendor, family):
    """The clone-relative path of the file a fragment token points at, or (None, note).

    resolve_fragment pins both the chip tree and the path inside it, so the
    lookup is that one path, and a file counts as found when the working
    tree or firmware's HEAD has it there. Whatever the token cannot pin
    down -- a variable left unexpanded, a chip no directory in the tree
    answers for -- is a note, never the first file with a matching basename.
    Which copy the symbols are read from is fragment_content's call, not
    this one's.
    """
    relpath = resolve_fragment(token, vendor, family)
    if not relpath or "$(" in relpath:
        return None, (f"fragment {token} keeps an unresolvable variable "
                      f"({relpath}); its symbols are not checked")
    if (tree / relpath).is_file() \
            or upstream_file(tree, relpath)[0] is not None:
        return relpath, None
    return None, (f"fragment {token} points at {relpath}, which neither the "
                  f"tree nor firmware's HEAD has; its symbols are not checked")


def upstream_file(tree, relpath):
    """A file's content as the firmware clone committed it, or (None, why).

    builder.sh clones firmware and then copies device files over the clone,
    so the working tree can no longer say what firmware shipped at a path;
    HEAD can, and a shallow clone keeps HEAD. (None, "absent") says firmware
    never had the file; any other reason is not a clone, or no git.
    """
    try:
        proc = subprocess.run(
            ["git", "-C", str(tree), "show", f"HEAD:{relpath}"],
            capture_output=True, text=True, errors="replace", check=False)
    except FileNotFoundError:
        return None, "git is not installed"
    if proc.returncode == 0:
        return proc.stdout, None
    err = proc.stderr or ""
    if "not a git repository" in err or "ambiguous argument" in err:
        return None, "no .git"
    if "does not exist" in err or "exists on disk, but not in" in err:
        return None, "absent"
    lines = err.strip().splitlines()
    return None, (lines[-1] if lines else "git show failed")


def fragment_content(tree, relpath):
    """The fragment content the symbol half checks, or (None, note).

    The tree's copy is what the build read, but it is also the copy a device
    overlay could have gutted, and a gutted fragment checks zero symbols and
    passes -- the same clobber as a dropped defconfig line, one file down.
    So firmware's own copy from the clone's HEAD is what gets checked; a
    working copy that differs from it is named a device copy, and a file
    firmware never had is checked from the tree with a note saying so.
    """
    upstream, why = upstream_file(tree, relpath)
    working_file = tree / relpath
    working = working_file.read_text(errors="replace") \
        if working_file.is_file() else None
    if upstream is None:
        if working is None:
            return None, f"{relpath} is gone from both HEAD and the tree"
        if why == "absent":
            return working, (f"{relpath} is not in firmware's HEAD; the "
                             f"tree's copy is the device's own")
        return working, (f"firmware's HEAD is unreadable ({why}); {relpath} "
                         f"is checked from the tree's copy")
    if working is not None and working != upstream:
        return upstream, (f"{relpath} in the tree is a device copy; checking "
                          f"firmware's own from the clone's HEAD")
    return upstream, None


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

    # firmware's own baseline comes from HEAD: the working tree has had
    # device files copied over it, and devices/common ships platform
    # defconfigs of its own, so the tree's copy may not be firmware's at all.
    upstream, why = upstream_file(
        tree, platform_defconfig.relative_to(tree).as_posix())
    if upstream is None:
        if why == "absent":
            print(f"note: no {platform}_defconfig in firmware; cannot tell "
                  f"which kernel fragments firmware asks for", file=out)
        else:
            print(f"note: {tree} is not a readable firmware clone ({why}); "
                  f"firmware's own {platform}_defconfig cannot be told from "
                  f"a device copy; nothing to check", file=out)
        return 0

    working = platform_defconfig.read_text(errors="replace")
    if working != upstream:
        print(f"note: {platform}_defconfig in the tree is a device copy; "
              f"comparing against firmware's own from the clone's HEAD",
              file=out)
    if platform_defconfig.resolve() == device_defconfig.resolve() \
            and working == upstream:
        print(f"note: {device}_defconfig is firmware's own {platform}_defconfig; "
              f"nothing device-specific to check", file=out)
        return 0

    firmware_value = fragment_value(upstream)
    if not firmware_value:  # absent, or set empty
        print(f"note: {platform}_defconfig sets no {FRAGMENT_VAR}; "
              f"nothing to check", file=out)
        return 0
    firmware_fragments = firmware_value.split()

    device_text = device_defconfig.read_text(errors="replace")
    device_value = fragment_value(device_text) or ""
    device_vendor, device_family = soc_context(device_text)
    firmware_vendor, firmware_family = soc_context(upstream)
    # One build, one chip: a platform defconfig that skips the SOC lines is
    # still read through the vendor and family the device's build carries.
    firmware_vendor = firmware_vendor or device_vendor
    firmware_family = firmware_family or device_family

    device_fragments = {resolve_fragment(t, device_vendor, device_family)
                        for t in device_value.split()}
    missing = [t for t in firmware_fragments
               if resolve_fragment(t, firmware_vendor, firmware_family)
               not in device_fragments]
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
        relpath, note = find_fragment_file(tree, fragment,
                                           firmware_vendor, firmware_family)
        if relpath is None:
            print(f"note: {note}", file=out)
            continue
        if not built_paths:
            continue
        content, note = fragment_content(tree, relpath)
        if content is None:
            print(f"note: {note}", file=out)
            continue
        if note:
            print(f"note: {note}", file=out)
        for line in content.splitlines():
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


def commit_firmware_state(tree):
    """Commit the tree as firmware's own: the HEAD the checker reads from.

    The checker reads firmware's copies from the clone's HEAD, the way
    builder.sh leaves it -- clone first, device files after -- so the
    self-test commits the firmware half of a tree before the device half
    lands on top of it.
    """
    git = ["git", "-C", str(tree)]
    subprocess.run(git + ["init", "-q"], check=True,
                   stderr=subprocess.DEVNULL)
    subprocess.run(git + ["add", "-A"], check=True)
    subprocess.run(git + ["-c", "user.name=self-test",
                          "-c", "user.email=self-test@example.com",
                          "-c", "commit.gpgsign=false",
                          "commit", "-q", "-m", "firmware"], check=True)


def self_test():
    """Prove the checker still catches the clobber it was written for.

    Each case builds a throwaway tree laid out the way builder.sh leaves a
    firmware clone: a chip external with fragment files and a platform
    defconfig, committed as firmware's HEAD, then the device's files copied
    over it and a built kernel .config dropped in. TemporaryDirectory takes
    the tree away again, so the test leaves nothing behind.
    """
    ok = True
    ran = []

    def case(name, device_defconfig, built_config, want_code, want_text=None,
             device="fakeplat_lite_dev-1", overlay=None, clone=True,
             firmware_files=None, firmware_defconfig=None):
        nonlocal ok
        ran.append(name)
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
            for relpath, text in (firmware_files or {}).items():
                target = tree / relpath
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_text(text)
            (configs / "fakeplat_lite_defconfig").write_text(
                platform_defconfig if firmware_defconfig is None
                else firmware_defconfig)
            if clone:
                commit_firmware_state(tree)
            # builder.sh's copy step: the device defconfig, plus anything the
            # case's overlay replaces firmware's copies with.
            (configs / f"{device}_defconfig").write_text(device_defconfig)
            for relpath, text in (overlay or {}).items():
                target = tree / relpath
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_text(text)
            build = tree / "output" / "build" / "linux-custom"
            build.mkdir(parents=True)
            (build / ".config").write_text(built_config)
            out = io.StringIO()
            code = check(tree, device, out)
        text = out.getvalue()
        wanted = [want_text] if isinstance(want_text, str) else want_text
        if code == want_code and (wanted is None
                                  or all(t in text for t in wanted)):
            print(f"ok   self-test: {name}")
        else:
            ok = False
            print(f"FAIL self-test: {name}: exit {code}, expected {want_code}"
                  + (f" with {wanted!r} in the output" if wanted else ""))
            for line in text.splitlines():
                print(f"     | {line}")

    lite = "$(EXTERNAL_VENDOR)/board/$(OPENIPC_SOC_FAMILY)/fakefam.lite.config"
    cmdline = ("$(EXTERNAL_VENDOR)/board/$(OPENIPC_SOC_FAMILY)/"
               "fakefam_cmdline.config")
    dup = "$(EXTERNAL_VENDOR)/board/$(OPENIPC_SOC_FAMILY)/dup.config"
    # The SOC lines give the build's meaning to $(EXTERNAL_VENDOR) and
    # $(OPENIPC_SOC_FAMILY): vendor fake, family fakefam.
    soc = 'BR2_OPENIPC_SOC_VENDOR="fake"\nBR2_OPENIPC_SOC_FAMILY="fakefam"\n'
    platform_defconfig = f'{FRAGMENT_VAR}="{lite} {cmdline}"\n{soc}'
    both_built = "CONFIG_FAKE_GPIO_V1_30=y\nCONFIG_CMDLINE_OVERRIDE=y\n"

    case(
        "device keeps every firmware fragment and the symbols land",
        f'{FRAGMENT_VAR}="{lite} {cmdline}"\n{soc}',
        both_built,
        0,
        "kernel fragments ok: fakeplat_lite_dev-1 (2 fragment(s) from "
        "firmware, 2 symbol(s))",
    )
    case(
        "device defconfig clobbers the firmware fragment",
        f'{FRAGMENT_VAR}="{cmdline}"\n{soc}',
        both_built,
        1,
        f"drops firmware fragment {lite}",
    )
    case(
        "listed fragment whose symbol olddefconfig dropped",
        f'{FRAGMENT_VAR}="{lite} {cmdline}"\n{soc}',
        "# CONFIG_FAKE_GPIO_V1_30 is not set\nCONFIG_CMDLINE_OVERRIDE=y\n",
        1,
        "sets CONFIG_FAKE_GPIO_V1_30=y but the built kernel .config has "
        "CONFIG_FAKE_GPIO_V1_30 not set",
    )
    case(
        "common device: the platform defconfig is not a thing",
        f'{FRAGMENT_VAR}="{cmdline}"\n{soc}',
        "CONFIG_FAKE_GPIO_V1_30=y\n",
        0,
        device="fakecommon_v1",
    )
    case(
        "a device copy replacing the platform defconfig cannot mask firmware's",
        f'{FRAGMENT_VAR}="{cmdline}"\n{soc}',
        both_built,
        1,
        ("comparing against firmware's own from the clone's HEAD",
         f"drops firmware fragment {lite}"),
        overlay={"br-ext-chip-fake/configs/fakeplat_lite_defconfig":
                 f'{FRAGMENT_VAR}="{cmdline}"\n{soc}'},
    )
    case(
        "a shared-name device copy that differs from firmware is still compared",
        f'{FRAGMENT_VAR}="{cmdline}"\n{soc}',
        both_built,
        1,
        f"drops firmware fragment {lite}",
        device="fakeplat_lite",
    )
    case(
        "a tree that is not a firmware clone is skipped, not guessed",
        f'{FRAGMENT_VAR}="{cmdline}"\n{soc}',
        both_built,
        0,
        "not a readable firmware clone",
        clone=False,
    )
    case(
        "a platform defconfig firmware never had is the device's own affair",
        f'{FRAGMENT_VAR}="{cmdline}"\n{soc}',
        "CONFIG_CMDLINE_OVERRIDE=y\n",
        0,
        "no fakeplat_wfbng_defconfig in firmware",
        device="fakeplat_wfbng_dev-1",
        overlay={"br-ext-chip-fake/configs/fakeplat_wfbng_defconfig":
                 f'{FRAGMENT_VAR}="{cmdline}"\n{soc}'},
    )
    case(
        "two chips shipping the same basename resolve to the vendor's file",
        f'{FRAGMENT_VAR}="{dup}"\n{soc}',
        "CONFIG_FAKE_DUP_SYMBOL=y\n",
        0,
        "kernel fragments ok: fakeplat_lite_dev-1 (1 fragment(s) from "
        "firmware, 1 symbol(s))",
        firmware_defconfig=f'{FRAGMENT_VAR}="{dup}"\n{soc}',
        firmware_files={"br-ext-chip-fake/board/fakefam/dup.config":
                        "CONFIG_FAKE_DUP_SYMBOL=y\n",
                        "br-ext-chip-other/board/fakefam/dup.config":
                        "CONFIG_OTHER_SYMBOL=y\n"},
    )
    case(
        "an overlay gutting a fragment file cannot hollow out the symbol half",
        f'{FRAGMENT_VAR}="{lite} {cmdline}"\n{soc}',
        "CONFIG_CMDLINE_OVERRIDE=y\n",
        1,
        ("in the tree is a device copy; checking firmware's own from the "
         "clone's HEAD",
         "sets CONFIG_FAKE_GPIO_V1_30=y but the built kernel .config has "
         "CONFIG_FAKE_GPIO_V1_30 not set"),
        overlay={"br-ext-chip-fake/board/fakefam/fakefam.lite.config": ""},
    )
    case(
        "a working copy that differs from firmware is checked against firmware",
        f'{FRAGMENT_VAR}="{lite} {cmdline}"\n{soc}',
        "CONFIG_FAKE_GPIO_V1_30=y\nCONFIG_CMDLINE_OVERRIDE=y\n",
        0,
        ("in the tree is a device copy; checking firmware's own from the "
         "clone's HEAD",
         "kernel fragments ok: fakeplat_lite_dev-1 (2 fragment(s) from "
         "firmware, 2 symbol(s))"),
        overlay={"br-ext-chip-fake/board/fakefam/fakefam.lite.config":
                 "CONFIG_FAKE_GPIO_V1_30=y\nCONFIG_DEVICE_EXTRA=y\n"},
    )
    case(
        "a fragment only the device ships is checked from the tree, with a note",
        f'{FRAGMENT_VAR}="$(EXTERNAL_VENDOR)/board/$(OPENIPC_SOC_FAMILY)/'
        f'device-only.config"\n{soc}',
        "CONFIG_DEVICE_ONLY=y\n",
        0,
        ("is not in firmware's HEAD",
         "kernel fragments ok: fakeplat_lite_dev-1 (1 fragment(s) from "
         "firmware, 1 symbol(s))"),
        firmware_defconfig=(
            f'{FRAGMENT_VAR}="$(EXTERNAL_VENDOR)/board/'
            f'$(OPENIPC_SOC_FAMILY)/device-only.config"\n{soc}'),
        overlay={"br-ext-chip-fake/board/fakefam/device-only.config":
                 "CONFIG_DEVICE_ONLY=y\n"},
    )
    case(
        "a fragment spelled through another external's variable still compares",
        f'{FRAGMENT_VAR}="$(BR2_EXTERNAL_FAKE_PATH)/board/fakefam/'
        f'fakefam.lite.config $(BR2_EXTERNAL_FAKE_PATH)/board/fakefam/'
        f'fakefam_cmdline.config"\n{soc}',
        both_built,
        0,
        "kernel fragments ok: fakeplat_lite_dev-1 (2 fragment(s) from "
        "firmware, 2 symbol(s))",
    )
    case(
        "a same-named fragment from another chip's tree does not stand in",
        f'{FRAGMENT_VAR}="br-ext-chip-other/board/fakefam/fakefam.lite.config '
        f'{cmdline}"\n{soc}',
        "CONFIG_FAKE_GPIO_V1_30=y\nCONFIG_CMDLINE_OVERRIDE=y\n"
        "CONFIG_OTHER_CHIP_GPIO=y\n",
        1,
        "drops firmware fragment "
        "$(EXTERNAL_VENDOR)/board/$(OPENIPC_SOC_FAMILY)/fakefam.lite.config",
        firmware_files={"br-ext-chip-other/board/fakefam/fakefam.lite.config":
                        "CONFIG_OTHER_CHIP_GPIO=y\n"},
    )
    case(
        "one chip spelled three ways is still firmware's fragments",
        f'{FRAGMENT_VAR}="$(BR2_EXTERNAL_FAKE_PATH)/board/fakefam/'
        f'fakefam.lite.config br-ext-chip-fake/board/fakefam/'
        f'fakefam_cmdline.config"\n{soc}',
        both_built,
        0,
        "kernel fragments ok: fakeplat_lite_dev-1 (2 fragment(s) from "
        "firmware, 2 symbol(s))",
    )
    case(
        "duplicate basenames in other chips are not substituted for a chip "
        "nothing answers for",
        f'{FRAGMENT_VAR}="$(BR2_EXTERNAL_UNKNOWN_PATH)/board/fakefam/'
        f'dup.config"\n{soc}',
        "CONFIG_FAKE_DUP_SYMBOL=y\nCONFIG_OTHER_SYMBOL=y\n",
        0,
        ("points at br-ext-chip-unknown/board/fakefam/dup.config",
         "0 symbol(s)"),
        firmware_defconfig=(
            f'{FRAGMENT_VAR}="$(BR2_EXTERNAL_UNKNOWN_PATH)/board/fakefam/'
            f'dup.config"\n{soc}'),
        firmware_files={"br-ext-chip-x/board/fakefam/dup.config":
                        "CONFIG_FAKE_DUP_SYMBOL=y\n",
                        "br-ext-chip-y/board/fakefam/dup.config":
                        "CONFIG_OTHER_SYMBOL=y\n"},
    )
    case(
        "a fragment token the build cannot resolve is diagnosed, not guessed",
        f'{FRAGMENT_VAR}="{cmdline}"\n{soc}',
        "CONFIG_CMDLINE_OVERRIDE=y\n",
        1,
        ("keeps an unresolvable variable", "drops firmware fragment"),
        firmware_defconfig=(
            f'{FRAGMENT_VAR}="$(SOME_VENDOR_VAR)/board/fakefam.lite.config"'
            f"\n{soc}"),
    )

    if not ok:
        print("check-kernel-fragments: self-test FAILED")
        return 1
    print(f"check-kernel-fragments: self-test ok ({len(ran)} case(s))")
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
