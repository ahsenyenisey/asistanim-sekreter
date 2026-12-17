# "Düşündüğün gibi yaz, gerisini asistan halletsin": Asistanım'ı nasıl geliştirdik?

*İstanbul Üniversitesi-Cerrahpaşa, Mobil Programlama dönem projesi · Aralık 2026*

**Yayımlandığı yer:** [Medium](https://medium.com/@ahsenyeuisei/d%C3%BC%C5%9F%C3%BCnd%C3%BC%C4%9F%C3%BCn-gibi-yaz-gerisini-asistan-halletsin-97d417c4cd00) — 17 Aralık 2026

**Proje ekibi:** Ahsen Yenisey ([@ahsenyenisey](https://github.com/ahsenyenisey)) · Emine Ersöz ([@erszemine](https://github.com/erszemine)) · Hacer Cansevdi ([@hacer00](https://github.com/hacer00)) · Huriser Ergün ([@Hurisser](https://github.com/Hurisser))

Bir dönem boyunca dört kişi, Flutter ile **Asistanım** adında bir kişisel sekreter uygulaması geliştirdik. Bu yazıda uygulamanın ne yaptığını, hangi kararları neden aldığımızı ve en çok vakit kaybettiğimiz hataları anlatıyoruz — özellikle sonuncusunu, çünkü en öğretici kısım orasıydı.

## Sorun

Hepimizin aklında "yarın 15'te dişçi", "vize için şu üç evrak", "market: süt, ekmek" gibi parçalar dolaşıyor. Bunları bir uygulamaya girmek için önce doğru uygulamayı açmak, sonra formu doldurmak, tarih seçiciyle boğuşmak gerekiyor. Çoğu zaman bu zahmete girmiyoruz ve unutuyoruz.

Sorun hatırlatma uygulamalarının yokluğu değil; **veri girişinin maliyeti.**

## Fikir

Tek bir kutuya aklımızdan geçeni yazalım, uygulama onu doğru yere koysun:

- "Yarın 15:00 dişçi randevusu" → ⏰ hatırlatma + zamanı gelince bildirim
- "Not: market listesi – süt, ekmek" → 📝 not
- "Süreç: vize başvurusu – evrak, form, randevu" → 🗂️ adım adım takip edilen iş akışı
- "Bugünümü özetle" → günün planı

Bitirdiğimizde sekiz modül vardı: Bugün paneli, Notlar, Hatırlatmalar, Süreçler, Asistan, Ayarlar, JSON yedekleme ve açık/koyu tema.

## İki yol, tek çıkış

En belirleyici tasarım kararımız buydu.

Doğal dili anlamak için Claude modelini kullanıyoruz. İşin püf noktası *yapılandırılmış çıktı*: modelden cümle değil, veri istiyoruz. İsteğe bir JSON şeması ekliyoruz — yanıtın iki alandan oluşması zorunlu, eylem tipi üç değere kilitli, şemada tanımlı olmayan alan yasak. Böylece modelden gelen şey sohbet değil, doğrudan çalıştırılabilir veri oluyor.

Ama bir dersin projesi, kullanıcısından ücretli bir API anahtarı istememeli. O yüzden ikinci bir yol yazdık: **dışarıdan hiçbir dil işleme paketi kullanmayan, düzenli ifadelere dayanan bir Türkçe ayrıştırıcı.** "15:30", "saat 9", "akşam 8'de", "yarın", "öbür gün", "haftaya", "3 gün sonra" ve haftanın gün adlarını tanıyor.

Asıl mesele şu: **hangi yoldan gelirse gelsin eylemler aynı tipte**, aynı fonksiyonla veritabanına yazılıyor. Anahtar varsa bulut, istek hata verirse çevrimdışı, anahtar yoksa doğrudan çevrimdışı. Kullanıcı hangi yolda olduğunu bilmek zorunda değil.

Bu bir eksik değil, bir seçim. Uygulama internetsiz de, anahtarsız da çalışıyor.

## Diğer kararlar

**SQLite.** Kişisel veri cihazda kalmalı. Altı tablo, süreçler ve adımları yabancı anahtarla bağlı. Uygulamanın hiçbir ekranında SQL yok — her tablonun bir repository sınıfı var, ekranlar veriye oradan erişiyor.

**İlerleme saklanmıyor, hesaplanıyor.** Bir sürecin yüzde kaçının bittiğini bir sütunda tutmak yerine sorgu anında alt sorgularla hesaplıyoruz. Saklasaydık iki kaydı tutarlı tutmak gerekirdi ve bir hata ilerlemeyi kalıcı olarak yanlış bırakırdı.

**Anahtar veritabanında değil.** API anahtarı işletim sisteminin güvenli deposunda duruyor: iOS'ta Keychain, Android'de Keystore. Yedek dosyasına da yazılmıyor.

**45 test, hepsi emülatörsüz.** 36 birim + 9 arayüz testi, altı saniyede bitiyor. Bunu yapabilmemizin sebebi iş mantığını Flutter eklentilerinden ayırmış olmamız: eylem servisi bildirim paketini hiç import etmiyor, zamanlayıcıyı dışarıdan fonksiyon olarak alıyor. Testte sahtesini veriyoruz. Her gönderimde GitHub Actions statik analizi ve testleri çalıştırıyor.

## Expo'dan Flutter'a

İlk prototip React Native + Expo ile hazırlanmıştı. Dersin Flutter istediği netleşince uygulamayı Dart'a taşıdık — ama veritabanı şemasını, repository katmanını ve çevrimdışı ayrıştırıcının mantığını koruduk. İyi ayrılmış bir mimarinin programlama dilinden bağımsız biçimde taşınabildiğini gördük. Geçişin takvime etkisi bu yüzden sınırlı kaldı.

## En çok uğraştığımız üç hata

**1. Dart'ta `\b` Türkçe karakterlerle güvenilir çalışmıyor.** "bugünümü özetle" cümlesini yakalayamayınca fark ettik. Kelime sınırı kontrolünü kaldırıp niyet sırasını değiştirdik.

**2. Yedekten geri yüklerken adımlar yanlış sürece bağlanıyordu.** Süreçleri geri yüklerken veritabanı onlara *yeni* kimlikler veriyor, ama dosyadaki adımlar hâlâ eski kimliğe bakıyor. Eski kimlikten yeniye bir eşleme tablosu tutarak çözdük; eşi bulunamayan adım hiç yazılmıyor.

**3. Ve asıl ders: görünmez `setState` hatası.**

Bir ekranı yenilerken bunu yazmıştık:

```dart
setState(() => _future = next);
```

Dart'ta ok fonksiyon ifadenin **değerini döndürür**. Bir atamanın değeri atanan şeydir — yani burada bir `Future`. Flutter bunu hata sayıp istisna fırlatıyor.

Sinsi tarafı şu: **atama yapılıyor, istisna ondan sonra geliyor.** Veri değişiyor ama ekran yeniden çizilmiyor. Dışarıdan bakınca "düğme çalışmıyor" gibi görünüyor, oysa işlem yapılmış. Sekme değiştirip geri dönünce değişiklik orada.

Hacer bunu kendi ekranında buldu, blok gövdeye çevirip düzeltti ve nedenini koda yorum olarak yazdı:

```dart
// Ok fonksiyon atanan Future'ı döndürür; setState bunu hata sayar.
setState(() {
  _future = next;
});
```

Doğru şeyi yapmıştı. Ama o yorumu yalnızca kendi dosyasına yazdı. Bir hafta sonra uygulamayı uçtan uca test ederken aynı kalıbın **üç ekranda daha** durduğunu gördük — notlarda raptiye ve sil, süreçlerde filtreler, Bugün panelinde yenileme.

Asıl ders teknik değildi: bir kişinin çözdüğü sorunun ekibin geri kalanına ulaşması gerekiyor. Kod yorumu iyi bir başlangıç ama yeterli değil.

## Sonuç

Projeyi dört kişi geliştirdik: Ahsen Yenisey, Emine Ersöz, Hacer Cansevdi ve Huriser Ergün. Kodun tamamı açık:

**[github.com/ahsenyenisey/asistanim-sekreter](https://github.com/ahsenyenisey/asistanim-sekreter)**

Sırada gerçek cihaz testleri ve tanıtım videosu var. Yıldız bırakırsanız seviniriz ⭐
