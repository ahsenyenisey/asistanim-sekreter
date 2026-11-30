# Haftalık İlerleme Raporu – Hafta 3 (5–15 Ekim 2026)

**Proje:** Asistanım – Kişisel Sekreter AI  
**Hazırlayan:** Ahsen Yenisey (Proje Yürütücüsü)

## Bu hafta yapılanlar

- Derste belirtilen şartların **Flutter** ile karşılanması gerektiği netleşince, önceki hafta Expo/React Native ile kurulan iskelet tamamen bırakılıp proje **Flutter / Dart** ile baştan yazıldı. (Önceki Expo sürümü kayıp değil; geçmiş commit'lerde kayıtlı — bkz. Hafta-02 raporu.)
- Geliştirme makinesine Flutter SDK kuruldu (Homebrew cask); `flutter doctor` ile ortam doğrulandı. Android SDK ve tam Xcode kurulumu bu makinede yönetici (sudo) yetkisi gerektirdiği için henüz tamamlanmadı — bu adım gerçek cihaz/emülatör testinden önce elle tamamlanacak.
- Tüm modüller Dart'ta yeniden yazıldı: Bugün paneli, Notlar (kamera/galeri), Hatırlatmalar (yerel bildirim), Süreçler (adım listesi), Asistan (Claude API + çevrimdışı Türkçe ayrıştırıcı), Ayarlar, JSON yedekleme, açık/koyu tema. Navigasyon için `go_router` kullanıldı.
- Veri katmanı `sqflite` (mobil) ve `sqflite_common_ffi` (masaüstü/test) ile yazıldı; aynı şema kodu hem gerçek cihazda hem test ortamında çalışıyor.
- Claude API entegrasyonu, Expo sürümündeki gibi doğrudan `http` paketiyle (resmi SDK değil) yapıldı; aynı yapılandırılmış JSON çıktı (`output_config.format = json_schema`) yaklaşımı korundu.
- 36 birim testi yazıldı (NLP ayrıştırıcı, tarih yardımcıları, SQLite repository katmanı, Claude API istemcisi, uçtan uca eylem akışı).
- `flutter analyze` sıfır uyarıyla geçiyor.

## Karşılaşılan sorunlar ve çözümler

- **`flutter test` bu geliştirme makinesinde çalıştırılamadı**: testleri çalıştıran `flutter_tester` süreci ortamın düşük seviye kısıtları yüzünden anında sonlandırılıyor (aynı kısıt, web derlemesindeki shader derleyicisinde de görüldü). Çözüm: veritabanı/servis katmanı bilerek Flutter eklentilerinden (`path_provider`, `flutter_local_notifications`) ayrıştırılıp test dosyaları `package:flutter_test` yerine saf `package:test` kullanacak şekilde yazıldı; böylece testler Flutter motoruna ihtiyaç duymadan `dart test` ile çalışabiliyor. **GitHub Actions CI'da normal `flutter test` kullanılıyor** (bu kısıt yalnızca bu yerel makineye özgü).
- Dart SDK, Homebrew cask'ının paylaşılan önbelleğinde eksik/bozuk indirilmişti (`dart` çalıştırılabilir dosyası yoktu) → damga dosyası silinip SDK yeniden indirilerek düzeltildi.
- `flutter_local_notifications` v19'da `uiLocalNotificationDateInterpretation` parametresi kaldırılmış → kod güncellendi.

## Gelecek hafta planı

- Android SDK / Xcode kurulumunu tamamlayıp gerçek cihaz veya emülatörde uçtan uca test.
- Ekran görüntülerinin alınması (`docs/gorseller/`).
- 1. tur sunum hazırlığı.

## Tanıtım faaliyetleri

- Henüz yok (12. haftada planlandı).
