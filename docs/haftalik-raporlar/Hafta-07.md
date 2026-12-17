# Haftalık İlerleme Raporu – Hafta 7 (6–12 Kasım 2026)

**Proje:** Asistanım – Kişisel Sekreter AI  
**Hazırlayan:** Ahsen Yenisey (Proje Yürütücüsü)

## Bu hafta yapılanlar

- Hatırlatma repository sınıfı yazıldı (`lib/db/reminders_repository.dart`, 85 satır): hatırlatma oluşturma, güncelleme, silme, tamamlandı olarak işaretleme ve tarih aralığına göre listeleme.
- Bildirim kimliğinin hatırlatma kaydıyla birlikte saklanması kararlaştırıldı; böylece hatırlatma silindiğinde veya güncellendiğinde ilgili bildirim iptal edilebilecek.
- Süreç repository sınıfı yazıldı (`lib/db/processes_repository.dart`, 109 satır): süreç ve adım işlemleri, durum değiştirme, ilerleme hesabı.
- Süreç ilerlemesi, toplam ve tamamlanmış adım sayısını üreten iki alt sorguyla listeleme sırasında hesaplanacak biçimde yazıldı.
- Süreç oluşturma ve silme işlemleri, birden fazla tabloyu etkilediği için tek bir veritabanı işlemi (transaction) içine alındı.

## Karşılaşılan sorunlar ve çözümler

- Hatırlatmaların "gecikmiş" sayılma ölçütü netleştirildi: zamanı geçmiş **ve** tamamlanmamış olanlar gecikmiş kabul ediliyor. Bu kural tek bir yardımcı fonksiyona taşındı ki Bugün paneli ile Hatırlatmalar ekranı aynı tanımı kullansın.
- Süreç silindiğinde adımların da silinmesi için kodda döngü yazmak yerine şemadaki `ON DELETE CASCADE` kuralına güvenilmesine karar verildi; bu, silme işlemini tek satıra indirdi.

## Gelecek hafta planı

- Sohbet ve ayar repository sınıflarının yazılması.
- Tarih yardımcılarının ve çevrimdışı Türkçe ayrıştırıcının geliştirilmesi.

## Tanıtım faaliyetleri

- Henüz yok (12. haftada planlandı).
