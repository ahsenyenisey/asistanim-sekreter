# Haftalık İlerleme Raporu – Hafta 11 (4–10 Aralık 2026)

**Proje:** Asistanım – Kişisel Sekreter AI  
**Hazırlayan:** Ahsen Yenisey (Proje Yürütücüsü)

## Bu hafta yapılanlar

Dönemin en yoğun haftası oldu; üç ekip üyesi kendi modüllerini ortak altyapının üzerine ekledi. Gönderimler, ortak dosyalarda (yönlendirme ve alt sekme çubuğu) çakışma yaşanmaması için Hafta 4'te belirlenen sırayla yapıldı.

**Emine Ersöz – Notlar ve Yedekleme (4–7 Aralık)**
- Not listesi ekranı (165 satır): arama, sabitleme, silme.
- Not düzenleme ekranı (161 satır): başlık, içerik, kameradan fotoğraf çekme ve galeriden seçme.
- Notlar rotaları ve alt sekme girişi eklendi.
- JSON tabanlı yedekleme servisi (116 satır): dışa aktarma, doğrulama ve geri yükleme.

**Hacer Cansevdi – Hatırlatmalar (7 Aralık)**
- Hatırlatma listesi ekranı (164 satır): bekleyen/tamamlanan ayrımı, gecikme ve "Bildirim yok" rozetleri.
- Hatırlatma editör ekranı (193 satır): tarih-saat seçicileri ve "+1 saat", "+3 saat", "Yarın 09:00" hızlı seçenekleri.
- Editöre bildirim planlama eklendi; Android tarafında zamanlanmış bildirimler için alıcı bileşeni ve derleme ayarları yapılandırıldı.
- Hatırlatma rotaları ve alt sekme girişi eklendi.
- **9 arayüz testi yazıldı** (310 satır, 4 dosya); testlerde gerçek bildirim servisi yerine sahte servis kullanıldı.

**Huriser Ergün – Süreçler ve Ayarlar (8 Aralık)**
- Süreçler listesi ve süreç detay ekranları (445 satır): adım işaretleme, ilerleme çubuğu, durum yönetimi.
- Ayarlar ekranı (223 satır): profil, API anahtarı, model seçimi, sesli yanıt, bildirim izni ve yedekleme arayüzü.
- Süreçler ve Ayarlar rotaları ile alt sekme entegrasyonu.

Hafta sonunda kapsamda tanımlanan sekiz modülün tamamı depoda birleşti; test sayısı 45'e çıktı ve sürekli entegrasyon yeşil kaldı.

## Karşılaşılan sorunlar ve çözümler

- **Hatırlatma listesi yenilenirken ekran güncellenmiyordu.** Hacer, ekran yenileme işleminin tek satırlık ok fonksiyonuyla yazılması durumunda `setState` çağrısına bir `Future` geçtiğini ve Flutter'ın bunu hata saydığını tespit etti. Blok gövdeye çevirerek düzeltti ve nedenini koda yorum olarak yazdı.
- Süreç durumu yalnızca ileri yönde değişiyordu: tüm adımlar tamamlanınca süreç "Tamamlandı" oluyor, ancak sonradan yeni adım eklendiğinde bu durumda kalıyordu. Huriser geri yönlü geçişi ekledi.
- Yedekten geri yükleme sırasında süreçlere yeni kimlik verilmesi, adımların eski kimliklere bakması sorununu doğurdu. Emine eski kimlikten yeni kimliğe bir eşleme tablosu tutarak çözdü; eşi bulunamayan adımlar hiç yazılmıyor.
- Ortak dosyalardaki gönderim sırası uygulandığı için hafta boyunca birleştirme çakışması yaşanmadı.

## Gelecek hafta planı

- Uygulamanın uçtan uca elle test edilmesi ve kalan hataların giderilmesi.
- Ekran görüntülerinin alınması, proje raporunun yazılması.
- Tanıtım içerikleri: blog yazısı ve YouTube videosu.

## Tanıtım faaliyetleri

- Blog yazısı taslağı ve YouTube video senaryosu depoya eklendi (`docs/tanitim/`). Yayımlama 12. haftaya bırakıldı.

## Ekip performansı

| Üye | Görev | Durum |
|---|---|---|
| Ahsen Yenisey | Gönderim sırasının yönetimi, birleştirme kontrolü | Tamamlandı |
| Emine Ersöz | Notlar modülü, yedekleme servisi | Tamamlandı |
| Hacer Cansevdi | Hatırlatmalar modülü, arayüz testleri | Tamamlandı |
| Huriser Ergün | Süreçler ve Ayarlar modülleri | Tamamlandı |
