# LineageOS 16.0 (Android 9) for Lenovo P70-A (`p70` / `pisety`)(FULL AI SLOP)

Lenovo P70-A (`MT6752` 64-bit) cihazı için hazırlanmış LineageOS 16.0 (Android 9 / Pie) portudur.

## Donanım ve Sistem Durumu

- **Android Sürümü:** Android 9 (`PQ3A.190801.002` / LineageOS 16.0)
- **Çekirdek (Kernel):** Linux `3.10.108` (`P70_pie_defconfig`)
- **Çalışan Bileşenler:**
  - Ekran ve 2D/3D hızlandırma (Mali-T760 `r7p0`, HWUI)
  - Ses ve medya kodekleri (OMX)
  - Wi-Fi ve Hotspot
  - Bluetooth
  - Kamera (önizleme ve fotoğraf çekimi)
  - Sensörler (6/6) ve GPS (`mtk_agpsd`)
  - RIL / Mobil şebeke (2G/3G)
  - USB (MTP / ADB)
- **Önemli Notlar:**
  - **TWRP App uyarısı:** Android 9, `/system/priv-app/` altındaki uygulamalar için `privapp-permissions` beyaz listesi zorunlu tutar. TWRP'den sistemi yeniden başlatırken çıkabilen **"Install TWRP App"** seçeneğini **kesinlikle kurmayın / işaretini kaldırın**; aksi halde `me.twrp.twrpapp` sistem başlangıcında `system_server` çökmesine yol açar.
  - **NVRAM / IMEI:** Cihazın `nvram` / `proinfo` bölümleri sağlam ise IMEI modem tarafından otomatik okunur. İşlem öncesi her zaman TWRP üzerinden `nvram`, `protect_f`, `protect_s` ve `proinfo` yedeklerini almanız önerilir.

---

## Screenshots

<table>
  <tr>
    <td align="center"><img src="screenshots/01-home.png" width="210" alt="Home Screen" /><br /><sub>Ana Ekran</sub></td>
    <td align="center"><img src="screenshots/02-quick-settings.png" width="210" alt="Quick Settings" /><br /><sub>Hızlı Ayarlar</sub></td>
    <td align="center"><img src="screenshots/03-settings.png" width="210" alt="Settings" /><br /><sub>Ayarlar</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="screenshots/04-about-phone.png" width="210" alt="About Phone" /><br /><sub>Telefon Hakkında</sub></td>
    <td align="center"><img src="screenshots/05-android-version.png" width="210" alt="Android 9 & LineageOS 16.0" /><br /><sub>Android 9 / LineageOS 16.0</sub></td>
    <td></td>
  </tr>
</table>

---

## Telefona Kurulum (TWRP)

1. Cihazda **TWRP** recovery yüklü olmalıdır. Hazır kurulum paketini [Releases](https://github.com/AliERIS/android_p70_lineage16_guide/releases) sayfasından indirebilirsiniz.
2. Öncelikle TWRP → **Backup** menüsünden mevcut sisteminizin ve özellikle **`nvram` / `protect_f` / `protect_s` / `proinfo`** bölümlerinin yedeğini alın.
3. TWRP → **Wipe → Advanced Wipe** menüsünden temiz kurulum için **Dalvik / ART Cache**, **Cache**, **System** ve **Data** (veya aynı tabanlı bir önceki sürümden güncelliyorsanız yalnızca **Dalvik / ART Cache** ve **Cache**) seçip temizleyin. (**Internal Storage** ve `nvram`/`protect` bölümlerini kesinlikle silmeyin.)
4. TWRP → **Install** üzerinden derlenen `lineage-16.0-*-UNOFFICIAL-p70.zip` paketini seçip kurun.
5. Kurulum sonrası **Reboot → System** yaparken **TWRP App kurulumunu atlayın ("Do not install")**.
6. İlk açılış 1-2 dakika sürebilir.

---

## Kaynaktan Derleme Rehberi

### 1. Gerekli Repolar
Standart bir LineageOS 16.0 kurulumu için 4 ana depo kullanılır:

| Yol | Önerilen GitHub Repo Adı | Branch |
| --- | --- | --- |
| `device/lenovo/p70` | `android_device_lenovo_p70` | `lineage-16.0` |
| `hardware/lenovo/p70` | `android_hardware_lenovo_p70` | `lineage-16.0` |
| `vendor/lenovo/p70` | `proprietary_vendor_lenovo_p70` | `lineage-16.0` |
| `kernel/lenovo/p70` | `android_kernel_lenovo_pisety` | `lineage-16.0` |

### 2. LineageOS 16.0 Kaynak Ağacını İndirme
```bash
mkdir -p los16 && cd los16
repo init -u https://github.com/LineageOS/android.git -b lineage-16.0
```

`device/lenovo/p70/local_manifests/p70.xml` (veya bu repodaki `local_manifests/p70.xml`) dosyasını `.repo/local_manifests/p70.xml` konumuna kopyalayın, ardından kaynakları eşitleyin:

```bash
mkdir -p .repo/local_manifests
cp ../local_manifests/p70.xml .repo/local_manifests/p70.xml
repo sync -c --no-tags --no-clone-bundle -j$(nproc)
```

### 3. Platform Yamalarını Uygulama
`MT6752` uyumluluğu ve Android 9 HAL/Framework düzeltmeleri için gereken tüm yamalar `device/lenovo/p70/patches/` altındadır (`bionic`, `external/wpa_supplicant_8`, `frameworks/av`, `frameworks/native`, `hardware/interfaces`, `hardware/libhardware`, `packages/apps/FMRadio`, `system/bt`, `system/core`):

```bash
./device/lenovo/p70/patches/apply.sh
```

Yamaları geri almak için `./device/lenovo/p70/patches/apply.sh --revert` çalıştırabilirsiniz.

### 4. Derleme Ortamı ve ROM Oluşturma
İsterseniz Ubuntu 18.04 tabanlı kapsayıcıyı (`Podman` / `Docker`) `Containerfile` ile oluşturabilirsiniz:

```bash
podman build -t los16-builder -f Containerfile .
```

Ardından kapsayıcı içinde (veya doğrudan Ubuntu 18.04 + OpenJDK 8 ortamında) derlemeyi başlatın:

```bash
source build/envsetup.sh
breakfast p70
mka bacon
```

`run-in-builder.sh` kullanıyorsanız tek komutta derleyebilirsiniz:

```bash
./run-in-builder.sh "source build/envsetup.sh && breakfast p70 && mka bacon"
```

Derleme tamamlandığında kurulabilir ZIP dosyası `los16/out/target/product/p70/` dizininde oluşur.

---

## Credits

- **LineageOS Project** — Android 9 (`lineage-16.0`) tabanı
- **ccsysadmin** — `android_kernel_lenovo_pisety` çekirdek kaynağı
- **MediaTek MT6752 & Lenovo K3-Note (`aio_otfp`) / P70** açık kaynak geliştirici topluluğu
