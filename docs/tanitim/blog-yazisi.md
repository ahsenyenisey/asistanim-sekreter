# "Düşündüğün gibi yaz, gerisini asistan halletsin": Asistanım'ı nasıl geliştirdik?

*Halkla ilişkiler sorumlusu: Emine Ersöz (@erszemine) · Yayın hedefi: Medium / dev.to / kişisel blog · Taslak tarihi: 1 Ekim 2026*

**Proje ekibi:** Üye 1: Ahsen Yenisey (@ahsenyenisey) · Üye 2: Emine Ersöz (@erszemine) · Üye 3: Hacer Cansevdi (@hacer00) · Üye 4: Huriser Ergün (@Hurisser)

Mobil Programlama dersinde dönem projesi olarak **Asistanım** adında bir kişisel sekreter uygulaması geliştiriyoruz. Bu yazıda uygulamanın ne yaptığını, hangi teknolojileri neden seçtiğimizi ve yolda öğrendiklerimizi anlatıyoruz.

## Sorun

Hepimizin aklında "yarın 15'te dişçi", "vize için şu üç evrak", "market: süt, ekmek" gibi küçük parçalar dolaşıyor. Bunları bir uygulamaya girmek için önce doğru uygulamayı açmak, sonra formu doldurmak, tarih seçiciyle boğuşmak gerekiyor. Çoğu zaman bu zahmete girmiyoruz ve unutuyoruz.

## Fikir

Peki ya tek bir sohbet kutusuna aklımızdan geçeni yazsak ve uygulama bunu kendisi doğru yere koysa?

- "Yarın 15:00 dişçi randevusu" → ⏰ hatırlatma + bildirim
- "Not: market listesi – süt, ekmek" → 📝 not
- "Süreç: vize başvurusu – evrak, form, randevu" → 🗂️ adım adım takip edilen iş akışı
- "Bugünümü özetle" → günün planı

## Teknoloji seçimleri

**Flutter.** Tek kod tabanıyla hem Android hem iOS. Hot reload sayesinde değişiklikleri saniyeler içinde cihazda görebiliyoruz.

**SQLite.** Kişisel veriler cihazda kalmalı. `sqflite` ile ilişkisel bir şema kurduk: süreçler ve adımları ayrı tablolarda, foreign key ile bağlı.

**Claude API.** Doğal dili anlamak için Anthropic'in Claude modelini kullandık. İşin püf noktası *yapılandırılmış çıktı*: modele bir JSON şeması veriyoruz, o da `{reply, actions[]}` biçiminde cevap veriyor. Uygulama eylemleri doğrudan veritabanına uyguluyor. Model, "şu anki zaman" ve "bugünün planı" bağlamını da aldığı için "cuma 10'da" gibi ifadeleri doğru tarihe çeviriyor.

**Çevrimdışı yedek.** API anahtarı olmayan kullanıcı için küçük bir Türkçe kural tabanlı ayrıştırıcı yazdık: "yarın", "öbür gün", "cuma", "3 gün sonra", "15:30", "akşam 8'de" gibi kalıpları tanıyor. Bu modülü birim testleriyle kapsamlı biçimde ele aldık.

## Bir dönüş hikayesi: Expo'dan Flutter'a

İlk prototip React Native + Expo ile hazırlanmıştı; hızlı prototipleme için kullanışlıydı. Dersin Flutter istediği netleşince SQLite şemasını, servis katmanını ve çevrimdışı ayrıştırıcıyı koruyarak uygulamayı Dart'a taşıdık. Önceki tasarımdaki repository katmanı, bağımlılık enjeksiyonu ve saf fonksiyon ağırlıklı yardımcılar da yeni sürüme uyarlandı. Böylece iyi ayrıştırılmış bir mimarinin programlama dilinden bağımsız biçimde yeniden kullanılabildiğini gördük.

## Öğrendiklerimiz

1. **Regex motorlarında `\b` Türkçe karakterlerle güvenilir çalışmıyor** (hem JavaScript hem Dart'ta). "bugünümü özetle" cümlesini yakalayamayınca bunu fark ettik; çözüm sınır kontrolünü kaldırıp niyet sırasını değiştirmek oldu.
2. **Test edilebilirlik için mimari sınırlar önemli.** Veritabanı ve iş mantığı katmanını Flutter eklentilerinden (bildirim, dosya sistemi gibi) ayırdık; bu sayede testler gerçek bir cihaz ya da emülatör gerekmeden çalışabiliyor.
3. **Bildirim izni akışı** kullanıcı deneyiminin parçası: izin verilmediyse hatırlatma yine kaydediliyor ama kullanıcıya "bildirim gelmeyecek" uyarısı gösteriliyor.

## Sırada ne var?

Gerçek cihaz testleri, ekran görüntüleri ve bir YouTube tanıtım videosu sıradaki adımlarımız. Kodun tamamı açık: **github.com/ahsenyenisey/asistanim-sekreter**

*Yıldız bırakırsanız sevinirim ⭐*
