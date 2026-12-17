# Haftalık İlerleme Raporu – Hafta 6 (30 Ekim – 5 Kasım 2026)

**Proje:** Asistanım – Kişisel Sekreter AI  
**Hazırlayan:** Ahsen Yenisey (Proje Yürütücüsü)

## Bu hafta yapılanlar

- Not repository sınıfı yazıldı (`lib/db/notes_repository.dart`, 65 satır): not oluşturma, güncelleme, silme, sabitleme ve arama işlemleri.
- Arama, başlık ve içerik alanları üzerinde birlikte çalışacak biçimde kuruldu; sonuçlar önce sabitlenmiş notlar, sonra güncellenme zamanına göre sıralanıyor.
- Repository deseninin kuralı netleştirildi: ekranlar veritabanına doğrudan SQL göndermeyecek, tüm erişim repository sınıfları üzerinden olacak. Sorgu değerleri yer tutucularla geçiriliyor.
- Diğer repository sınıfları için örnek alınacak yapı bu dosyada oturtuldu.

## Karşılaşılan sorunlar ve çözümler

- Bu hafta ara sınav dönemine denk geldiği için geliştirme temposu düştü; yalnızca bir iş paketi ilerletilebildi. Takvimdeki gecikmenin telafisi için sonraki iki haftada repository katmanının tamamlanması kararlaştırıldı.
- Arama sorgusunda kullanıcı metninin doğrudan sorguya eklenmesi yerine yer tutucu kullanılmasına karar verildi; bu hem güvenlik hem de özel karakter içeren aramalar açısından gerekliydi.

## Gelecek hafta planı

- Hatırlatma ve süreç repository sınıflarının yazılması.
- Süreç ilerlemesinin alt sorgularla hesaplanması.

## Tanıtım faaliyetleri

- Henüz yok (12. haftada planlandı).
