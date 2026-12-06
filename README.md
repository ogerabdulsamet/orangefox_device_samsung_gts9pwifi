# OrangeFox Recovery: Galaxy Tab S9+ (gts9p / gts9pwifi)

Bu klasör, Tab S9+ için OrangeFox Recovery'yi GitHub Actions üzerinde derlemek için gereken her şeyi içerir.

| Model | Kod adı | Durum |
|---|---|---|
| SM-X810 (Wi-Fi) | `gts9pwifi` | Desteklenir (bootloader açılabiliyorsa) |
| SM-X816B (5G) | `gts9p` | Desteklenir (bootloader açılabiliyorsa) |
| SM-X818U (ABD operatör) | — | **Desteklenmez**: bootloader kilitli, açılamaz |

## 1. Araştırma özeti (XDA + GitHub)

**XDA'da zaten bir OrangeFox ve TWRP var.** Önce bunlara bakmak, sıfırdan derlemekten daha az risklidir:
- [[SHARED][UNOFFICIAL] OrangeFox for Galaxy Tab S9 series (Snapdragon)](https://xdaforums.com/t/shared-recovery-unofficial-orange-fox-recovery-project-for-samsung-galaxy-tab-s9-series-snapdragon.4679356/)
- [[CLOSED] OrangeFox for Galaxy Tab S9+ (Snapdragon)](https://xdaforums.com/t/closed-shared-recovery-unofficial-orange-fox-recovery-project-for-samsung-galaxy-tab-s9-snapdragon.4679360/)
- [[RECOVERY][UNOFFICIAL] TWRP for the Galaxy Tab S9 series](https://xdaforums.com/t/recovery-unofficial-twrp-for-the-galaxy-tab-s9-series.4660962/)
- [Tab S9/S9+/Ultra Userdata_AIO (şifreleme kaldırma, TWRP, root)](https://xdaforums.com/t/galaxy-tab-s9-s9-s9ultra-userdata_aio-odin-flashable-to-remove-encryption-make-rom-rw-install-twrp-root-use-on-stock-firmware-unlocked-bootloaders.4702421/)
- [Güncel firmware'de vbmeta devre dışı + çalışan TWRP rehberi](https://xdaforums.com/t/guide-vbmeta-disabled-working-twrp-for-samsung-galaxy-with-the-latest-fw.4762670/)

**GitHub'daki cihaz ağaçları (bu build bunları kullanır):**
- [dmXq-twrp-development/android_device_samsung_gts9pwifi](https://github.com/dmXq-twrp-development/android_device_samsung_gts9pwifi) ve [..._gts9p](https://github.com/dmXq-twrp-development/android_device_samsung_gts9p): TWRP 12.1 ağaçları (dtb, recovery_dtbo, kernel modülleri, `TW_ROTATION := 270`).
- [dmXq-twrp-development/android_device_samsung_sm8550-common](https://github.com/dmXq-twrp-development/android_device_samsung_sm8550-common): S23 / Z Flip5-Fold5 / Tab S9 serisi için ortak ağaç. Önceden derlenmiş kernel, Samsung'a özel `bootimg.mk` (SEANDROIDENFORCE + AVB footer + AVB digest yaması), keymint/gatekeeper blobları.
- Referans: [TeamWin/android_device_samsung_gts9u](https://github.com/TeamWin/android_device_samsung_gts9u) (Tab S9 Ultra, resmi TWRP).
- Kernel kaynağı: [samsung-sm8550/kernel_samsung_sm8550-common](https://github.com/samsung-sm8550/kernel_samsung_sm8550-common) (`android13-5.15`).
- OrangeFox kaynakları: [gitlab.com/OrangeFox/sync](https://gitlab.com/OrangeFox/sync) (`fox_12.1` dalı, hâlâ bakımı yapılıyor).

## 2. Samsung'a özgü teknik noktalar

1. **Ayrı recovery bölümü var** (A/B değil, vendor_boot recovery değil). Görüntü boot header **v2**, board `SRPVH05C005`, sayfa 4096.
2. **SEANDROIDENFORCE + AVB footer.** Ortak ağacın `bootimg.mk` dosyası görüntünün sonuna önce `SEANDROIDENFORCE` ekliyor, sonra test anahtarıyla AVB hash footer ekliyor ve digest'i rastgele baytlarla değiştiriyor (yeni firmware'lerde recovery'nin açılması için gerekli hile).
   - Bu yüzden `FOX_USE_SAMSUNG_SPECIAL` **kesinlikle açılmamalı**: OrangeFox o işareti footer'dan sonra ikinci kez ekler ve AVB footer'ı bozar. `fox/vars.sh` bunu kapalı tutuyor, `scripts/samsung_finalize.sh` de derleme sonunda kontrol ediyor.
3. **Şifre çözme yok.** Temel ağaçta `TW_INCLUDE_CRYPTO := false`. Recovery'de `/data` okunabilsin diye cihazda **Format Data** yapılıp şifreleme devre dışı bırakılmalı (Userdata_AIO veya multidisabler). Bu tüm verileri siler.
4. **vbmeta.** Özel recovery flash'lemeden önce `vbmeta` (ve `vbmeta_system`) devre dışı bırakılmış bir AP paketi gerekir, yoksa cihaz doğrulama (AVB) hatası verip recovery'yi veya sistemi açmayabilir.
5. **Knox e-fuse.** Bootloader açıldığı anda Knox kalıcı olarak 0x1 olur: Samsung Pay/Wallet, Secure Folder, Samsung Health bazı özellikler ve garanti etkilenir. Geri alınamaz.
6. **One UI 8 ve bootloader kilidi.** Samsung, One UI 8 ile birçok cihazda "OEM kilidi açma" seçeneğini kaldırdı. Tablet One UI 8'e güncellendiyse ve bootloader daha önce açılmadıysa, büyük olasılıkla artık açılamaz; bu durumda hiçbir özel recovery yüklenemez.

## 3. Derleme (GitHub Actions)

1. Bu klasörün içeriğini kendi GitHub deponuza koyun (`.github/workflows/build-orangefox.yml`, `fox/vars.sh`, `scripts/samsung_finalize.sh`).
2. GitHub'da **Actions → Build OrangeFox (Galaxy Tab S9+) → Run workflow**. `device` olarak `gts9pwifi` (SM-X810) veya `gts9p` (SM-X816B) seçin.
3. Yaklaşık 1–3 saat sürer. Sonunda indirilebilir artifact içinde şunlar olur:
   - `recovery.tar.md5`: Odin'de **AP** yuvasına
   - `recovery.img`: zaten bir recovery'niz varsa doğrudan flash için
   - `OrangeFox-*.zip`: OrangeFox içinden güncelleme için
   - `SHA256SUMS`

Derleme adımı görüntüyü otomatik doğrular: `ANDROID!` magic, header v2, tek bir `SEANDROIDENFORCE`, sonda `AVBf` footer'ı. Biri eksikse iş başarısız olur ve dosya üretilmez.

## 4. Kurulum (dikkat: veri silinir, Knox tetiklenir)

1. Tüm verileri yedekleyin.
2. Geliştirici seçenekleri → **OEM kilidi açma**. Kapalıyken ses aç + ses kıs basılı tutarak USB takın, uzun basarak bootloader'ı açın (cihaz sıfırlanır).
3. Kurulumdan sonra tekrar Geliştirici seçenekleri'nde OEM kilidi açmanın gri/açık göründüğünü doğrulayın (KG/RMM durumu "Prenormal" ise bekleyin, internete bağlanın).
4. Odin ile **AP**: `recovery.tar.md5` + vbmeta'sı devre dışı bırakılmış paket (XDA'daki Userdata_AIO veya vbmeta rehberindeki dosya). "Auto Reboot" işaretini **kaldırın**.
5. Flash bitince doğrudan **ses aç + güç** ile recovery'ye girin. Stok sistem açılırsa stok recovery'yi geri yazar.
6. OrangeFox'ta **Wipe → Format Data → yes**, ardından şifreleme kaldırıcıyı (multidisabler / Userdata_AIO) flash'leyin, sonra sistemi başlatın.

## 5. İlk açılışta kontrol edilecekler

- Dokunmatik ve ekran yönü (`TW_ROTATION := 270`; gerekirse `OF_SCREEN_H` vb. ayarlanır)
- `/data`, `/system`, `/vendor` bağlanıyor mu (Mount menüsü)
- MTP / ADB
- Yedek alma (`/boot`, `/dtbo`, `/vendor_boot`)
- Hatalar için: OrangeFox → Menu → Copy log, sonra `adb pull /sdcard/Fox/logs`

## 6. Bilinen riskler / açık noktalar

- Ortak ağacın kernel'i Ekim 2025 tarihli, Android 13 tabanlı 5.15 kernel. Çok yeni bootloader sürümlerinde (binary/BIT 6+) açılmama veya dokunmatik çalışmama olabilir. Stok `recovery.img`'nin header ve cmdline değerleri karşılaştırılarak doğrulanmalı.
- OrangeFox, TWRP'den büyük. Recovery bölümü ~104.5 MB; derleme sınırı aşarsa `assert-max-image-size` hatası verir.
- Bu build henüz cihazda test edilmedi. İlk denemeyi stok firmware'i (aynı sürüm) elinizde tutarak yapın.
