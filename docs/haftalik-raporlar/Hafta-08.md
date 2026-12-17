# Haftalık İlerleme Raporu – Hafta 8 (13–19 Kasım 2026)

**Proje:** Asistanım – Kişisel Sekreter AI  
**Hazırlayan:** Ahsen Yenisey (Proje Yürütücüsü)

## Bu hafta yapılanlar

- Sohbet ve ayar repository sınıfları yazıldı (51 satır, 2 dosya). Ayarlar anahtar-değer biçiminde tutuluyor; sohbet geçmişi asistan ekranında kullanılmak üzere saklanıyor.
- Tarih yardımcıları yazıldı (`lib/utils/date_utils.dart`, 58 satır): tarih biçimlendirme, gün başlangıcı hesabı ve gecikme kontrolü.
- **Çevrimdışı Türkçe ayrıştırıcı yazıldı** (`lib/utils/nlp.dart`, 188 satır). Düzenli ifadelere dayanan kurallarla mesajdaki niyet belirleniyor: hatırlatma, not, süreç veya günlük özet.
- Tanınan saat kalıpları: `15:30`, `15.30`, `saat 9`, `sabah 8'de`, `akşam 8`. Tanınan tarih ifadeleri: bugün, yarın, öbür gün, haftaya, "3 gün sonra" ve haftanın gün adları.
- "Akşam" ve "gece" ifadelerinin 12'den küçük saatleri öğleden sonraya çevirmesi, gün adı verilip saat verilmediğinde varsayılan saatin 09:00 olması gibi kurallar tanımlandı.

## Karşılaşılan sorunlar ve çözümler

- **Düzenli ifadelerdeki kelime sınırı işareti Türkçe karakterli kelimelerde güvenilir çalışmıyor.** Bu yüzden "bugünümü özetle" gibi ifadeler tanınamıyordu. Çözüm: özet kalıbında kelime sınırı kontrolü kaldırıldı, niyet kontrol sırası yeniden düzenlendi ve durum için test eklendi. Nedeni koda yorum olarak yazıldı.
- Saat kalıplarının sırası sorun çıkardı: "saat 9" ifadesi hem özel kalıba hem de en sondaki genel sayı kalıbına uyuyordu. Kalıplar belirginden geneli doğru sırayla denenecek biçimde yeniden dizildi.
- Bugün cuma iken "cuma" yazıldığında bugünün mü gelecek haftanın mı kastedildiği belirsizdi; gelecek hafta seçildi, çünkü bugün kastedilseydi "bugün" yazılırdı.

## Gelecek hafta planı

- Bildirim, güvenli depo ve metin okuma servislerinin yazılması.
- Claude API istemcisinin geliştirilmesi.

## Tanıtım faaliyetleri

- Henüz yok (12. haftada planlandı).
