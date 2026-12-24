# TWRP 12.1 Device Tree — Samsung Galaxy M12 (`SM-M127F` / `m12`)

![TWRP 12.1](https://img.shields.io/badge/TWRP-3.7.1__12--0-0090CA?style=flat-square)
![Device](https://img.shields.io/badge/Device-Samsung%20Galaxy%20M12%20(SM--M127F)-1428A0?style=flat-square)
![SoC](https://img.shields.io/badge/SoC-Exynos%20850%20(S5E3830)-4B5563?style=flat-square)
![Kernel](https://img.shields.io/badge/Kernel-4.19.111-111827?style=flat-square)
![Android](https://img.shields.io/badge/Base%20Firmware-Android%2013%20(M127FXXS9DXJ1)-3DDC84?style=flat-square&logo=android&logoColor=white)
![Build](https://github.com/xlwnx/device_samsung_m12-twrp/actions/workflows/build-twrp.yml/badge.svg)

A hardware-tested **Team Win Recovery Project (`twrp-12.1`)** device tree for the **Samsung Galaxy M12 (`SM-M127F` / `m12`)**, built and verified against official Android 13 firmware **`M127FXXS9DXJ1`**.

> **Status:** Boots into TWRP `3.7.1_12-0` GUI with true blue accent (`#0090CA`), notch-safe clock placement, working touch, backlight, vibration, battery reporting, ADB root, MTP, FastbootD, and full dynamic/physical partition support.

---

## Device Specifications

| Component | Details |
| :--- | :--- |
| **Model / Codename** | `SM-M127F` / `m12` (`m12nsxx`) |
| **Base Firmware** | Android 13 — `TP1A.220624.014` / `M127FXXS9DXJ1` (CSC `OLE` / tested on `XID`) |
| **Fingerprint** | `samsung/m12nsxx/m12:13/TP1A.220624.014/M127FXXS9DXJ1:user/release-keys` |
| **Chipset / Platform** | Samsung Exynos 850 (`S5E3830` / `universal3830` / `exynos850`), Octa-core Cortex-A55 |
| **Shipping API / VNDK** | API 30 / VNDK 33 |
| **Kernel** | `Linux 4.19.111-27127798` (`prebuilt/kernel`, uncompressed ARM64 `Image`) |
| **Display** | 720 × 1600 @ 90 Hz (`ili7806s`, 300 dpi, Infinity-V waterdrop notch) |
| **Touchscreen** | `sec_touchscreen` (`ilit_ts` over SPI1) |
| **Backlight / Vibrator** | `/sys/class/backlight/panel/brightness` (`max=306`) / `COINDC` timed output |
| **USB Controller** | `13600000.dwc3` (ConfigFS with `ss_mon.etc`) |
| **Storage** | eMMC `12100000.dwmmc0` (`mmcblk0`), MicroSD `13500000.dwmmc2` (`mmcblk1`) |
| **Boot Image Header** | Header v2 (`page_size=2048`, `recovery_dtbo` 318 KiB, `dtb` 128 KiB) |

---

## Tested Features (`SM-M127F`)

| Feature | Status | Notes |
| :--- | :---: | :--- |
| **Boot & GUI** | Working | TWRP `3.7.1_12-0`, double-buffered `720x1600`, `RGBA_8888` (`#0090CA` blue) |
| **Touchscreen** | Working | 10-point multitouch (`sec_touchscreen`, `event3`) |
| **Brightness Control** | Working | Direct sysfs slider (`max=306`, default `120`) |
| **Status Bar / Notch** | Working | Clock offset at `x=255` (clears Infinity-V notch); battery shown via legacy sysfs |
| **Haptics (Vibrator)** | Working | `/sys/class/timed_output/vibrator/enable` (`COINDC`) |
| **ADB (Root)** | Working | `uid=0`, `ro.adb.secure=0` |
| **MTP (Internal Storage)** | Working | `VID_04E8:PID_6860` (`ffs.mtp` + `ffs.adb` + `ss_mon.etc`) |
| **FastbootD** | Working | Verified via `fastboot devices` (`VID_18D1:PID_4EE0`) |
| **Dynamic Partitions** | Working | `system`, `vendor`, `product`, `odm` mapped under `/dev/block/mapper/*` |
| **Partition Mounts (RO)** | Working | `system`, `vendor`, `product`, `odm`, `prism`, `optics`, `efs`, `sec_efs`, `metadata`, `cache`, `data` |
| **Backup / Image Flash** | Working | Verified `/dtb` read/SHA-256; individual `*_image` entries have `backup=1;flashimg=1` |
| **Bundled Tools** | Working | `resetprop`, `lptools`, `magiskboot`, `tzdata`, `exfat-fuse`, `mount.ntfs`, `make_f2fs`, `mke2fs`, `mkfs.fat`, `simg2img`, `pigz`, `minadbd` |
| **MicroSD / USB-OTG** | Untested | Declared in `twrp.flags`; not yet tested with physical media |
| **FBEv2 Decryption** | Not enabled | Initial release is non-FBE (`Format Data` required after One UI boots and encrypts `/data`) |

---

## Building

### Option 1: GitHub Actions (Recommended, No Local Setup)

1. Go to the **Actions** tab and select **Build TWRP 12.1 (m12)**.
2. Click **Run workflow** (optionally check **Publish recovery.img and Odin .tar to GitHub Releases**).
3. Download the artifact (`recovery.img`, `twrp_m12.tar`, and `SHA256SUMS.txt`).

The workflow automatically runs `patches/apply_patches.sh`, exports `GZIP=-9`, builds `twrp_m12-eng`, and enforces the 53 MiB (`55,574,528` B) partition size limit.

### Option 2: Local PC or Linux VPS

Inside an initialized `minimal-manifest-twrp/platform_manifest_twrp_aosp` (`twrp-12.1`) workspace:

```bash
git clone https://github.com/xlwnx/device_samsung_m12-twrp.git device/samsung/m12
bash device/samsung/m12/patches/apply_patches.sh
source build/envsetup.sh
export ALLOW_MISSING_DEPENDENCIES=true GZIP=-9
lunch twrp_m12-eng && mka recoveryimage
```

The output image is written to `out/target/product/m12/recovery.img` (must be ≤ `55,574,528` bytes / 53 MiB).

To package for Odin:

```bash
tar -H ustar -c -C out/target/product/m12 recovery.img > twrp_m12.tar
```

---

## Flashing with Odin

> **Prerequisites:** Unlocked bootloader (`ro.boot.verifiedbootstate=orange`) and a disabled `vbmeta.img` (`--flags 3`).

1. Boot the device into **Download Mode** (`Vol Up + Vol Down` while connecting USB).
2. In Odin3, place `twrp_m12.tar` in the **AP** slot together with `vbmeta_disabled.tar` (or bundle `recovery.img` + `vbmeta.img` in a single `.tar`).
3. **Uncheck Auto Reboot** in Odin3 Options and click **Start**.
4. Immediately force-reboot into recovery: hold **Vol Down + Power** until the screen turns black, then immediately switch to **Vol Up + Power** until the splash appears.
5. *(First time on encrypted One UI `/data`)* Run **Wipe → Format Data** (type `yes`). If Internal Storage does not yet show `/data/media`, reboot recovery once or toggle **Mount → Disable MTP → Enable MTP**.
6. *(Optional)* Set your time zone in **Settings → Time Zone** (`tzdata` is included, e.g., `(GMT+07:00) Bangkok, Hanoi, Jakarta`).

---

## Partition Layout & Custom ROM / GSI Usage

Derived from `M12_EUR_OPEN.pit` and `super.img` (`LpMetadata v10.0`, group **`group_basic`** = `6,014,631,936` B inside `6,018,826,240` B `super`):

| Partition | Size | Type | Notes |
| :--- | :---: | :---: | :--- |
| `boot` | 44 MiB | `emmc` | Header v2 (`46,137,344` B) |
| `recovery` | 53 MiB | `emmc` | Header v2 (`55,574,528` B) |
| `super` | 5740 MiB | `emmc` | Auto-managed by TWRP 12.1 (`group_basic`) |
| └ `system` | 3766.72 MiB | logical `ext4` | Mounted RO; backup/flash via **System Image** |
| └ `vendor` | 496.73 MiB | logical `ext4` | Mounted RO; backup/flash via **Vendor Image** |
| └ `product` | 1263.62 MiB | logical `ext4` | Mounted RO; backup/flash via **Product Image** |
| └ `odm` | 4.15 MiB | logical `ext4` | Mounted RO; backup/flash via **ODM Image** |
| `metadata` | 32 MiB | `ext4` | Wipeable |
| `cache` | 200 MiB | `ext4` | Wipeable & backupable |
| `userdata` | remaining eMMC | `f2fs` | `fscompress`, `checkpoint=fs` (non-FBE in this tree) |
| `efs` / `sec_efs` | 20 MiB each | `ext4` | Backupable (intentionally **not** wipeable in GUI) |
| `prism` / `optics` | 640 / 20 MiB | `ext4` | File + raw image backup (`backup=1;flashimg=1`) |
| `radio` (`modem`) | 50 MiB | `emmc` | Backupable & flashable |
| `dtb` / `dtbo` / `param` / `up_param` | 8 MiB each | `emmc` | Backupable & flashable |
| `vbmeta` / `vbmeta_system` | 0.5 MiB each | `emmc` | AVB 1.0 (`SHA256_RSA4096`) |

**Why aren't `System` / `Vendor` / `Product` / `ODM` in the Wipe menu?**
This is standard TWRP 12.1 behavior on all Android 10–13 dynamic partition devices. Logical partitions inside `super` appear read-only under **Mount** and are managed automatically during flashing:
- **Custom ROM ZIP:** Wipe **Dalvik/ART Cache**, **Cache**, and **Data** (or Format Data) → **Install** the ZIP.
- **GSI (`system.img`):** **Install → Install Image** → select **System Image**, or run `fastboot flash system system.img` inside **FastbootD**.

---

## Key Device-Specific Fixes

All three upstream source patches live in [`patches/apply_patches.sh`](patches/apply_patches.sh) (idempotent and shared between CI and local builds):

1. **SELinux Permissive on Stock Kernel:**
   - Samsung's bootloader (`sboot`) unconditionally appends `androidboot.selinux=enforcing`, and the stock kernel's `sel_write_enforce()` hardcodes `mov w8, #1; str w8, [sp, #0x14]` at offset `0x42efb8` (blocking even userspace `write /sys/fs/selinux/enforce 0`).
   - `prebuilt/kernel` replaces those two instructions with `NOP; NOP` (`1f2003d5 1f2003d5`), and `apply_patches.sh` patches `system/core/init/selinux.cpp` so `IsEnforcing()` returns `false`.
2. **Swapped Red/Blue Color Fix (`#CA9000` → `#0090CA`):**
   - Exynos 850's `decon_f` framebuffer reports `R=16, G=8, B=0` but scans out pixels in RGBX order, causing `minuitwrp` to emit `BGRA_8888` and swap red/blue channels (turning default TWRP blue yellow).
   - `apply_patches.sh` switches `graphics_fbdev.cpp` from `GGL_PIXEL_FORMAT_BGRA_8888` to `GGL_PIXEL_FORMAT_RGBA_8888`.
3. **Stock Cgroups Config:**
   - The `4.19.111` kernel does not enable `CONFIG_BLK_CGROUP`. `apply_patches.sh` replaces `cgroups.json` with [`prebuilt/cgroups.json`](prebuilt/cgroups.json) (stock Cgroups2-only layout).
4. **USB ConfigFS Switching & Battery:**
   - [`recovery/root/init.recovery.usb.rc`](recovery/root/init.recovery.usb.rc) configures `13600000.dwc3` with `ss_mon.etc` and cleanly stops `adbd`/`fastbootd` and unbinds `UDC` before switching compositions.
   - `TW_USE_LEGACY_BATTERY_SERVICES := true` reads `/sys/class/power_supply/battery` directly without needing `hwservicemanager` / `health-hal-2-1`.
5. **53 MiB `gzip-9` Size Budget:**
   - Uses `gzip` (`GZIP=-9`, saving ~672 KiB over `gzip-6`) instead of `LZMA`, excludes `bash`, `nano`, `python`, `supersu`, `apex`, `twrpapp`, and extra languages, while keeping `tzdata`, `res/images`, and `magiskboot` (`repacktools`).

---

## Disclaimer & License

- Flash at your own risk. Always back up `EFS`, `SEC_EFS`, `Boot`, and `Recovery` before modifying your device.
- Licensed under the **Apache License 2.0** (matching TWRP conventions).
