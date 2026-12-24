#!/usr/bin/env bash
set -euo pipefail

# Applies the three minimal SM-M127F (Exynos 850) patches required on top of
# minimal-manifest-twrp/platform_manifest_twrp_aosp (twrp-12.1).
# Idempotent: safe to re-run before every local/VPS/CI build.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEVICE_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
TWRP_ROOT="${1:-$(cd "${DEVICE_DIR}/../../.." && pwd)}"

echo "Applying SM-M127F TWRP patches in: ${TWRP_ROOT}"
echo "Device tree: ${DEVICE_DIR}"

python3 - "${TWRP_ROOT}" "${DEVICE_DIR}" <<'PY'
import pathlib, re, shutil, sys

twrp_root = pathlib.Path(sys.argv[1])
device_dir = pathlib.Path(sys.argv[2])

# 1. Force init SELinux permissive on SM-M127F (sboot always appends androidboot.selinux=enforcing)
sel_path = twrp_root / "system/core/init/selinux.cpp"
assert sel_path.is_file(), f"Missing {sel_path}"
sel_txt = sel_path.read_text(encoding="utf-8")
marker = "// m12: sboot forces androidboot.selinux=enforcing"
if marker in sel_txt:
    print("OK (already patched): system/core/init/selinux.cpp")
else:
    new_sel, n = re.subn(
        r"(bool IsEnforcing\(\)\s*\{\s*)",
        rf"\1return false; {marker}\n    ",
        sel_txt,
        count=1,
    )
    assert n == 1, "Failed to locate IsEnforcing() in system/core/init/selinux.cpp"
    sel_path.write_text(new_sel, encoding="utf-8")
    print("Patched: system/core/init/selinux.cpp")

# 2. Exynos 850 decon_f reports R=16,G=8,B=0 but scans out RGBX byte order.
#    Force RGBA_8888 instead of BGRA_8888 so TWRP renders true blue (#0090CA).
fb_path = twrp_root / "bootable/recovery/minuitwrp/graphics_fbdev.cpp"
assert fb_path.is_file(), f"Missing {fb_path}"
fb_txt = fb_path.read_text(encoding="utf-8")
fb_marker = "(m12 decon_f RGBX)"
if fb_marker in fb_txt:
    print("OK (already patched): bootable/recovery/minuitwrp/graphics_fbdev.cpp")
else:
    orig_fb = fb_txt
    fb_txt = fb_txt.replace(
        "setting GGL_PIXEL_FORMAT_BGRA_8888",
        f"setting GGL_PIXEL_FORMAT_RGBA_8888 {fb_marker}",
    )
    fb_txt = fb_txt.replace(
        "pixel_format = GGL_PIXEL_FORMAT_BGRA_8888",
        "pixel_format = GGL_PIXEL_FORMAT_RGBA_8888",
    )
    fb_txt = fb_txt.replace(
        "GGL_PIXEL_FORMAT_BGRA_8888;",
        "GGL_PIXEL_FORMAT_RGBA_8888;",
    )
    assert fb_txt != orig_fb, "Failed to patch GGL_PIXEL_FORMAT_BGRA_8888 in graphics_fbdev.cpp"
    fb_path.write_text(fb_txt, encoding="utf-8")
    print("Patched: bootable/recovery/minuitwrp/graphics_fbdev.cpp")

# 3. Override cgroups.json with stock Cgroups2-only config (kernel lacks CONFIG_BLK_CGROUP)
src_cg = device_dir / "prebuilt/cgroups.json"
assert src_cg.is_file(), f"Missing {src_cg}"
targets = [p for p in (twrp_root / "system/core").rglob("cgroups.json") if p.is_file()]
assert targets, f"Could not find cgroups.json under {twrp_root / 'system/core'}"
src_bytes = src_cg.read_bytes()
for dst in targets:
    if dst.read_bytes() == src_bytes:
        print(f"OK (already matches): {dst.relative_to(twrp_root)}")
    else:
        shutil.copy2(src_cg, dst)
        print(f"Replaced: {dst.relative_to(twrp_root)}")
PY
