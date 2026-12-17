# Haftalık İlerleme Raporu – Hafta 4 (16–22 Ekim 2026)

**Proje:** Asistanım – Kişisel Sekreter AI  
**Hazırlayan:** Ahsen Yenisey (Proje Yürütücüsü)

## Bu hafta yapılanlar

- Flutter sürümü GitHub deposuna ilk kez gönderildi (`initial commit`, 66 dosya). Depo bu tarihten itibaren projenin tek kaynağı hâline geldi; Expo sürümü arşivde bırakıldı.
- Uygulamanın renk paleti ve tema tanımları yazıldı (`lib/theme/`, 154 satır). Açık ve koyu tema için ayrı renk kümeleri tanımlandı; renkler doğrudan ekran kodlarına yazılmak yerine tek bir yerden okunacak biçimde kuruldu.
- Material 3 tasarım diline uyum sağlandı; yazı tipi ölçekleri, köşe yarıçapları ve boşluk değerleri sabit olarak tanımlandı.
- Ekip çalışma esasları yazıya döküldü: her üye kendi modül dosyalarından sorumlu, ortak dosyalar (yönlendirme, alt sekme çubuğu) önceden belirlenen sırayla düzenlenecek.

## Karşılaşılan sorunlar ve çözümler

- Hafta 3'te planlanan Android SDK / Xcode kurulumu bu hafta da tamamlanamadı; kurulum geliştirme makinesinde yönetici yetkisi gerektiriyor. Geçici çözüm olarak doğrulama statik analiz ve cihaz gerektirmeyen testlerle sürdürüldü, gerçek cihaz testi ileri bir haftaya bırakıldı.
- Renk değerlerinin ekranlara dağılmaması için tema erişimi tek bir yardımcı üzerinden yapılacak biçimde tasarlandı; böylece koyu tema desteği sonradan ekran ekran uğraşmadan eklenebildi.

## Gelecek hafta planı

- Ortak arayüz bileşenlerinin (kart, rozet, boş durum, ilerleme çubuğu) yazılması.
- SQLite şemasının tasarlanması ve veritabanı kurulum kodunun yazılması.

## Tanıtım faaliyetleri

- Henüz yok (12. haftada planlandı).
