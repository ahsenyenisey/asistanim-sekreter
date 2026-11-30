# Asistanım – Kişisel Sekreter AI

> Mobil Programlama dersi dönem projesi (2026 Güz) · **Proje Yürütücüsü:** Ahsen Yenisey · **Ekip:** 4 kişi

Not alır, hatırlatır, çok adımlı süreçleri yürütür. Türkçe doğal dilde yazın; asistan (Claude AI ya da çevrimdışı ayrıştırıcı) bunu otomatik olarak nota, hatırlatmaya veya sürece dönüştürür. Veriler cihazda **SQLite** ile saklanır.

**Platform:** Flutter / Dart (Android, iOS).

## Özellikler

| | Özellik | Mobil yetenek |
|---|---|---|
| 📝 | Notlar: arama, sabitleme, kameradan/galeriden fotoğraf | SQLite (sqflite), Kamera, Galeri |
| ⏰ | Hatırlatmalar: tarih-saat seçici, **yerel bildirim**, gecikmiş uyarısı, hızlı erteleme | flutter_local_notifications, showDatePicker/showTimePicker |
| 🗂️ | Süreçler: adım listesi, ilerleme çubuğu, otomatik tamamlanma | İlişkisel SQLite (FK, transaction) |
| ✨ | Asistan: "Yarın 15:00 dişçi hatırlat" → hatırlatma; "Not: …", "Süreç: … – adım, adım"; "Bugünümü özetle" | Claude Messages API (doğrudan HTTPS), flutter_secure_storage, flutter_tts |
| 📅 | Bugün paneli: günün hatırlatmaları, gecikenler, aktif süreçler, son notlar | Pull-to-refresh |
| 💾 | JSON yedekleme / geri yükleme | path_provider, share_plus, file_picker |
| 🌗 | Açık / koyu tema | Sistem temasına otomatik uyum |

## Kurulum ve Çalıştırma

```bash
flutter pub get
flutter run
```

Gerçek cihazda ya da emülatörde/simülatörde çalıştırmak için önce Android Studio (Android SDK) ve/veya Xcode kurulu olmalı (`flutter doctor` ile kontrol edin).

Diğer komutlar:
```bash
flutter analyze   # statik analiz
flutter test      # birim testleri
```

### Claude API (isteğe bağlı)
Ayarlar → "Anthropic API anahtarı" alanına `sk-ant-…` anahtarınızı girin. Anahtar yalnızca cihazın güvenli deposunda (Keychain/Keystore) tutulur. Anahtar yoksa asistan çevrimdışı kural tabanlı modda çalışır.

> Bu bir öğrenci projesidir: API çağrısı doğrudan cihazdan yapılır. Üretim senaryosunda anahtarın bir arka uç sunucusunda tutulması önerilir.

## Proje Yapısı

```
lib/
├── main.dart          Uygulama girişi, go_router tanımları
├── theme/             Açık/koyu renk paleti, ThemeData
├── db/                SQLite şema + repository sınıfları (sqflite / sqflite_common_ffi)
├── services/          notification · secure_store · speech(tts) · ai (Claude) · backup · actions
├── utils/             date_utils · nlp (çevrimdışı Türkçe ayrıştırıcı)
├── widgets/            Ortak UI bileşenleri, alt sekme kabuğu
└── screens/            Bugün · Notlar · Hatırlatmalar · Süreçler · Asistan · Ayarlar
test/                  Birim testleri (nlp, date_utils, db, ai_service, actions)
docs/                  Kapsam & iş planı, organizasyon şeması, haftalık raporlar, sunumlar, tanıtım, final raporu
```

### Neden `dart test` ve `flutter test` ikisi de var?

CI'da (GitHub Actions) ve normal geliştirme ortamında `flutter test` kullanılır. Test dosyaları bilerek `package:flutter_test` yerine saf `package:test` kullanır ve veritabanı/servis katmanı Flutter eklentilerinden (ör. `path_provider`, `flutter_local_notifications`) bağımsız tutulur; bu sayede testler `dart test` ile de (Flutter motoru gerekmeden) çalışabilir. Bildirim planlama gibi gerçek platform kanalı gerektiren davranışlar gerçek cihaz/emülatörde elle doğrulanmalıdır.

## Ders Teslim Dokümanları

- [01 – Proje Kapsam ve İş Planı](docs/01-Proje-Kapsam-ve-Is-Plani.md)
- [02 – Ekip Organizasyon Şeması](docs/02-Ekip-Organizasyon-Semasi.md)
- [Ekip Görev Dağılımı ve Push Sırası](docs/EKIP-GOREV-DAGILIMI.md)
- [03 – Final Raporu (taslak)](docs/03-Final-Raporu.md)
- [06 – Performans Takip](docs/06-Performans-Takip.md)
- [Haftalık İlerleme Raporları](docs/haftalik-raporlar/)
- [1. Tur Sunum](docs/sunumlar/01-Birinci-Tur-Sunum.md) (Marp uyumlu Markdown)
- [Tanıtım: Blog yazısı](docs/tanitim/blog-yazisi.md) · [YouTube senaryosu](docs/tanitim/youtube-video-senaryosu.md)

## Lisans
MIT
