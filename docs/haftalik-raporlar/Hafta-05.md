# Haftalık İlerleme Raporu – Hafta 5 (23–29 Ekim 2026)

**Proje:** Asistanım – Kişisel Sekreter AI  
**Hazırlayan:** Ahsen Yenisey (Proje Yürütücüsü)

## Bu hafta yapılanlar

- Ortak arayüz bileşenleri yazıldı (`lib/widgets/common.dart`, 212 satır): kart, etiket rozeti, bölüm başlığı, boş durum görünümü ve ilerleme çubuğu. Bu bileşenler dört ekip üyesinin de ekranlarında kullanılacağı için ortak altyapıya konuldu.
- SQLite şeması tasarlandı ve veritabanı kurulum kodu yazıldı (`lib/db/database.dart` ve veri modelleri, 287 satır, 3 dosya). Şema altı tablodan oluşuyor: `notes`, `reminders`, `processes`, `process_steps`, `chat_messages`, `settings`.
- `processes` ve `process_steps` tabloları arasına yabancı anahtar ilişkisi ve `ON DELETE CASCADE` kuralı tanımlandı.
- Sık sorgulanan alanlar için iki indeks oluşturuldu: `reminders(due_at)` ve `process_steps(process_id, position)`.

## Karşılaşılan sorunlar ve çözümler

- **SQLite'ta yabancı anahtar zorlaması varsayılan olarak kapalı geliyor.** Şemada ilişki tanımlı olmasına rağmen veritabanı kuralı uygulamıyordu; süreci silmek adımları yerinde bırakıyordu. Çözüm: veritabanı bağlantısı her açıldığında `PRAGMA foreign_keys = ON` komutunu çalıştıran bir yapılandırma adımı eklendi.
- Süreç ilerlemesinin ayrı bir sütunda saklanıp saklanmaması tartışıldı. Saklamak iki kaydı tutarlı tutma yükü getireceği için ilerlemenin sorgu anında alt sorgularla hesaplanmasına karar verildi.

## Gelecek hafta planı

- Repository katmanının yazılmaya başlanması (önce notlar).
- Her tablo için ekranların SQL yazmadan erişebileceği bir arayüz tasarlanması.

## Tanıtım faaliyetleri

- Henüz yok (12. haftada planlandı).
