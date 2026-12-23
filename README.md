# TWRP 12.1 Device Tree — Samsung Galaxy M12 (`SM-M127F` / `m12`)

Device tree TWRP 12.1 (`twrp-12.1`) ini dihasilkan langsung dari analisis firmware resmi:

- **Firmware:** `SM-M127F_3_20241009164811_q1x5b548pn_fac.zip`
- **Build ID / PDA:** `TP1A.220624.014` / `M127FXXS9DXJ1` (CSC `OLE`)
- **Fingerprint:** `samsung/m12nsxx/m12:13/TP1A.220624.014/M127FXXS9DXJ1:user/release-keys`
- **Android / API / VNDK:** Android 13, `first_api_level=30`, VNDK `33`
- **Security Patch Stok:** `2024-10-01`
- **SoC / Platform:** Samsung Exynos 850 (`universal3830` / `exynos850`, S5E3830, octa-core Cortex-A55)
- **Kernel:** `Linux 4.19.111-27127798` (arm64 uncompressed `Image`, identik antara `boot.img` & `recovery.img`)

## Ringkasan Partisi Kunci (`M12_EUR_OPEN.pit` & `super.img` `LpMetadata v10.0`)

| Partisi | Ukuran | Keterangan |
| --- | --- | --- |
| `boot` | 44 MiB (`46137344` B) | Header v2, `page_size=2048` |
| `recovery` | 53 MiB (`55574528` B) | Header v2, kernel 37.26 MB + dtb 128 KB + recovery_dtbo 318 KB |
| `dtbo` | 8 MiB (`8388608` B) | Prebuilt `prebuilt/dtbo.img` menggunakan tabel unpadded `318192` B agar tidak membebani partisi recovery |
| `super` | 5740 MiB (`6018826240` B) | Group **`group_basic`** (`6014631936` B / 5736 MiB) |
| └ `system` | 3766.72 MiB (`3949694976` B) | Logical `ext4` |
| └ `vendor` | 496.73 MiB (`520863744` B) | Logical `ext4` |
| └ `product` | 1263.62 MiB (`1324998656` B) | Logical `ext4` |
| └ `odm` | 4.15 MiB (`4349952` B) | Logical `ext4` |
| `metadata` | 32 MiB | `ext4` |
| `cache` | 200 MiB | `ext4` |
| `userdata` | sisa eMMC | `f2fs` (`fscompress`, `checkpoint=fs`, stok memakai FBEv2 + Metadata Encryption) |
| `efs` / `sec_efs` | 20 MiB / 20 MiB | `ext4` |
| `prism` / `optics` | 640 MiB / 20 MiB | `ext4` |
| `radio` (`modem`) | 50 MiB | `emmc` |
| `dtb` / `up_param` / `param` | 8 MiB masing-masing | `emmc` |
| `vbmeta` / `vbmeta_system` | 0.5 MiB masing-masing | AVB 1.0 (`SHA256_RSA4096`) |

> Catatan: Meskipun `recovery.fstab` template Samsung mencantumkan `system_ext`, `vendor_dlkm`, `system_dlkm`, `init_boot`, `vendor_boot`, dan `vbmeta_samsung`, partisi-partisi tersebut **tidak ada** pada firmware `M127FXXS9DXJ1` (`super.img` dan `M12_EUR_OPEN.pit`), sehingga tidak dimasukkan agar tidak memicu error mount.

## Cara Build (Linux + TWRP 12.1 Minimal Manifest)

Salin folder `device/samsung/m12` ke dalam workspace `twrp-12.1`, lalu:

```bash
source build/envsetup.sh
export ALLOW_MISSING_DEPENDENCIES=true
lunch twrp_m12-eng
mka recoveryimage
```

Output berada di `out/target/product/m12/recovery.img` (pastikan ukurannya ≤ `55574528` byte / 53 MiB).

## Flashing (Samsung Odin)

1. Pastikan bootloader dalam keadaan unlocked.
2. Kemas `recovery.img` menjadi arsip `.tar` (`tar -H ustar -c recovery.img > twrp_m12.tar`).
3. Siapkan `vbmeta_disabled.tar` (karena `vbmeta.img` stok merantai `recovery` pada `rollback_index_location=6`, `flags=0`).
4. Flash melalui Odin (slot `AP` untuk `twrp_m12.tar`, dan `vbmeta_disabled.tar` pada `AP`/`USERDATA` sesuai prosedur Samsung).
5. Saat pertama kali boot TWRP pada perangkat terenkripsi FBEv2, lakukan **Format Data** (`yes`) jika ingin mengakses `/data` tanpa dekripsi.

## Catatan & Hal yang Perlu Dites di Perangkat Asli

- **Dekripsi `/data` (FBEv2 + Metadata Encryption):** sengaja belum diaktifkan pada rilis awal ini (Samsung Exynos 850 memakai `ro.hardware.keystore=mdfpp` / TEEgris). Baris `fileencryption=` stok disimpan sebagai komentar di `recovery.fstab` dan `system.prop` untuk referensi pengembangan berikutnya.
- **Ukuran partisi `recovery` (53 MiB / `55,574,528` B):** kernel uncompressed `Image` + `dtb.img` + `dtbo.img` + header memakan `37,711,728` B (`35.96 MiB`) sehingga tersisa `17,862,800` B (`17.04 MiB`) untuk ramdisk dan AVB footer. `LZMA_RAMDISK_TARGETS := recovery` dan `BOARD_RAMDISK_USE_LZMA := true` diaktifkan (kernel mendukung `CONFIG_RD_LZMA=y`). `TW_EXTRA_LANGUAGES`, `TW_EXCLUDE_APEX`, dan `TW_EXCLUDE_TWRPAPP` diset hemat ruang.
- **Display / Notch / Brightness:** `TW_THEME := portrait_hdpi` (720×1600, density 300). Jika warna terbalik, ubah `TARGET_RECOVERY_PIXEL_FORMAT` (`ABGR_8888`/`BGRA_8888`). Jika waterdrop notch menutup status bar, aktifkan `TW_Y_OFFSET := 56` dan `TW_H_OFFSET := -56` di `BoardConfig.mk`. Cek path `/sys/class/backlight/panel/brightness` bila brightness tidak berubah.
- **USB / MTP / ADB / Fastbootd:** `sys.usb.controller=13600000.dwc3` dengan `sys.usb.configfs=1` (terverifikasi dari DTB & kernel config). Kernel memakai `CONFIG_SDFAT_FS=y` tanpa `CONFIG_EXFAT_FS`, sehingga `TW_INCLUDE_FUSE_EXFAT := true` diaktifkan.
- **MicroSD / USB-OTG:** `dwmmc0@12100000` adalah eMMC internal (`mmcblk0`), `dwmmc2@13500000` adalah MicroSD (`mmcblk1`).
