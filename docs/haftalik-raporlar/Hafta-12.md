# Haftalık İlerleme Raporu – Hafta 12 (11–17 Aralık 2026)

**Proje:** Asistanım – Kişisel Sekreter AI  
**Hazırlayan:** Ahsen Yenisey (Proje Yürütücüsü)

## Bu hafta yapılanlar

- Uygulama masaüstü hata ayıklama derlemesiyle çalıştırılarak **uçtan uca elle test edildi**. Bu, modüller birleştikten sonra yapılan ilk bütünsel denemeydi.
- Testte üç hata bulundu ve üçü de giderildi (aşağıda).
- Süreçler listesine **Arşiv filtresi** eklendi. Gereksinim listesinde süreçlerin duruma göre filtrelenebilmesi yer alıyordu, ancak liste ekranında yalnızca Aktif, Biten ve Tümü seçenekleri vardı.
- Ekran görüntüleri alındı ve `docs/gorseller/` klasörüne eklendi.
- **Proje raporu yazıldı**: amaç, ekip ve organizasyon yapısı, gereksinim analizi, sistem mimarisi, iş planı ve görev tanımları, iş takip çizelgesi, risk analizi ve B planı.
- Nihai sunum için demo ve kod anlatımı konuşma metinleri hazırlandı; dört üyeye eşit süre dağıtıldı.
- Statik analiz ve 45 testin tamamı hatasız geçiyor; sürekli entegrasyon yeşil.

## Karşılaşılan sorunlar ve çözümler

- **Asistan ekranında gönder düğmesi çalışmıyordu.** Düğme, metin kutusu boşken kapalı olacak biçimde tasarlanmıştı; ancak metin değiştiğinde ekranı yeniden çizen bir dinleyici tanımlanmadığı için kullanıcı yazı yazsa bile düğme kapalı kalıyordu. Metin kutusuna dinleyici eklenerek giderildi.
- **Notlar, Süreçler ve Bugün panelinde listeler yenilenmiyordu.** Hacer'in Hafta 11'de hatırlatma ekranında bulduğu `setState` hatasının aynısı bu üç ekranda da bulundu. Hatanın sinsi tarafı, atama işleminin gerçekleşmesine karşın ekranın yeniden çizilmemesi; veri güncelleniyor ama kullanıcıya düğmeler çalışmıyormuş gibi görünüyordu. Üçü de blok gövdeye çevrilerek düzeltildi.
- Bu olay, bir üyenin karşılaştığı sorunun çözümünün ekibin tamamıyla paylaşılması gerektiğini gösterdi. Hacer çözümü koda yorum olarak yazmıştı, ancak diğer üyeler aynı kalıbı kendi dosyalarında kullanmaya devam etmişti.
- Masaüstü derlemesinin ağ ve dosya erişimi için ek yetkilendirme gerektirdiği görüldü; hata ayıklama yapılandırmasına eklendi.

## Gelecek hafta planı

- Blog yazısının yayımlanması ve YouTube tanıtım videosunun çekilip yüklenmesi.
- Nihai uygulama sunumunun yapılması.
- Final raporunun tamamlanması.

## Tanıtım faaliyetleri

- Blog yazısı Medium'da yayımlandı: [Düşündüğün gibi yaz, gerisini asistan halletsin](https://medium.com/@ahsenyeuisei/d%C3%BC%C5%9F%C3%BCnd%C3%BC%C4%9F%C3%BCn-gibi-yaz-gerisini-asistan-halletsin-97d417c4cd00). Bağlantı proje raporunun "Proje Bağlantıları" bölümüne eklendi.
- YouTube tanıtım videosu senaryosu hazır, çekim aşamasında.
- Tıklanabilir prototip ve altyazılı prototip videosu `docs/tanitim/` klasöründe hazır.

## Ekip performansı

| Üye | Görev | Durum |
|---|---|---|
| Ahsen Yenisey | Uçtan uca test, hata düzeltmeleri, proje raporu, sunum metinleri | Tamamlandı |
| Emine Ersöz | Blog yazısı ve tanıtım videosu | Blog yayımlandı, video devam ediyor |
| Hacer Cansevdi | Cihaz testleri ve kalite kontrolleri | Devam ediyor |
| Huriser Ergün | Ekran görüntüleri, sunum dosyaları | Tamamlandı |
