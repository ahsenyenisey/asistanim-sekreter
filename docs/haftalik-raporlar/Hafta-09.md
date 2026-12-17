# Haftalık İlerleme Raporu – Hafta 9 (20–26 Kasım 2026)

**Proje:** Asistanım – Kişisel Sekreter AI  
**Hazırlayan:** Ahsen Yenisey (Proje Yürütücüsü)

## Bu hafta yapılanlar

- Bildirim ve güvenli depo servisleri yazıldı (164 satır, 3 dosya). Bildirimler uzak bir sunucu veya anlık bildirim servisi olmadan, doğrudan cihaz üzerinde zamanlanıyor.
- API anahtarı veritabanına değil, işletim sisteminin güvenli depolama alanına yazılacak biçimde kuruldu: iOS'ta Keychain, Android'de Keystore.
- **Claude API istemcisi yazıldı** (`lib/services/ai_service.dart` ve eylem servisi, 336 satır, 2 dosya). Model yanıtı serbest metin olarak değil, önceden tanımlanmış bir JSON şemasına uygun yapılandırılmış çıktı olarak alınıyor.
- Şemada yanıtın iki alandan oluşması zorunlu tutuldu (`reply` ve `actions`); eylem tipi üç değerle sınırlandı ve şemada tanımlı olmayan alan eklenmesi yasaklandı.
- Eylem uygulama servisi, bildirim zamanlama işlevini doğrudan çağırmak yerine dışarıdan parametre olarak alacak biçimde tasarlandı; böylece bildirim paketine bağımlı olmadan test edilebiliyor.
- Bugün paneli yazıldı (`lib/screens/today_screen.dart`, 312 satır): günün hatırlatmaları, gecikmişler, aktif süreçler, son notlar ve sayaçlar.

## Karşılaşılan sorunlar ve çözümler

- API hata kodlarının kullanıcıya ham olarak gösterilmemesi gerektiği görüldü; 401 ve 429 gibi kodlar anlaşılır Türkçe mesajlara dönüştürüldü.
- Modelden gelen tarih metninin bozuk olma ihtimaline karşı katı ayrıştırma yerine hata vermeyen ayrıştırma kullanıldı; tarih okunamazsa hatırlatma bir saat sonrasına kuruluyor. Gerekçe: hatırlatmanın yanlış saatte var olması, sessizce kaybolmasından daha iyi.
- Uygulamanın yalnızca API anahtarı olan kullanıcılar için çalışmaması riskine karşı, asistan akışı anahtar yokken çevrimdışı ayrıştırıcıya düşecek biçimde kurgulandı.

## Gelecek hafta planı

- Asistan ekranının ve navigasyon yapısının yazılması.
- Testlerin ve sürekli entegrasyon iş akışının kurulması.

## Tanıtım faaliyetleri

- Henüz yok (12. haftada planlandı).
