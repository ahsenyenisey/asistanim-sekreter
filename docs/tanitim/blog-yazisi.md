# "Düşündüğün gibi yaz, gerisini asistan halletsin": Asistanım'ı nasıl geliştirdim?

*Halkla ilişkiler sorumlusu: Ahsen Yenisey · Yayın hedefi: Medium / dev.to / kişisel blog · Taslak tarihi: 1 Ekim 2026*

Mobil Programlama dersinde dönem projesi olarak **Asistanım** adında bir kişisel sekreter uygulaması geliştiriyorum. Bu yazıda uygulamanın ne yaptığını, hangi teknolojileri neden seçtiğimi ve yolda öğrendiklerimi anlatacağım.

## Sorun

Hepimizin aklında "yarın 15'te dişçi", "vize için şu üç evrak", "market: süt, ekmek" gibi küçük parçalar dolaşıyor. Bunları bir uygulamaya girmek için önce doğru uygulamayı açmak, sonra formu doldurmak, tarih seçiciyle boğuşmak gerekiyor. Çoğu zaman bu zahmete girmiyoruz ve unutuyoruz.

## Fikir

Peki ya tek bir sohbet kutusuna aklımızdan geçeni yazsak ve uygulama bunu kendisi doğru yere koysa?

- "Yarın 15:00 dişçi randevusu" → ⏰ hatırlatma + bildirim
- "Not: market listesi – süt, ekmek" → 📝 not
- "Süreç: vize başvurusu – evrak, form, randevu" → 🗂️ adım adım takip edilen iş akışı
- "Bugünümü özetle" → günün planı

## Teknoloji seçimleri

**Flutter.** Tek kod tabanıyla hem Android hem iOS. Hot reload sayesinde değişiklikleri saniyeler içinde cihazda görebiliyorum.

**SQLite.** Kişisel veriler cihazda kalmalı. `sqflite` ile ilişkisel bir şema kurdum: süreçler ve adımları ayrı tablolarda, foreign key ile bağlı.

**Claude API.** Doğal dili anlamak için Anthropic'in Claude modelini kullandım. İşin püf noktası *yapılandırılmış çıktı*: modele bir JSON şeması veriyorum, o da `{reply, actions[]}` biçiminde cevap veriyor. Uygulama eylemleri doğrudan veritabanına uyguluyor. Model, "şu anki zaman" ve "bugünün planı" bağlamını da aldığı için "cuma 10'da" gibi ifadeleri doğru tarihe çeviriyor.

**Çevrimdışı yedek.** API anahtarı olmayan kullanıcı için küçük bir Türkçe kural tabanlı ayrıştırıcı yazdım: "yarın", "öbür gün", "cuma", "3 gün sonra", "15:30", "akşam 8'de" gibi kalıpları tanıyor. Bu kısım birim testleriyle en sıkı kapladığım modül oldu.

## Bir dönüş hikayesi: Expo'dan Flutter'a

İlk sürümü React Native + Expo ile yazmıştım; hızlı prototipleme için harikaydı. Ama dersin Flutter istediği netleşince projeyi aynı mimariyle (SQLite şeması, servis katmanı, çevrimdışı ayrıştırıcı) Dart'a taşıdım. İşin şaşırtıcı yanı, önceki tasarımın (repository katmanı, bağımlılık enjeksiyonu, saf fonksiyon ağırlıklı yardımcılar) neredeyse doğrudan Dart'a çevrilebilmesiydi — iyi ayrıştırılmış bir mimarinin dilden bağımsız olduğunu bizzat gördüm.

## Öğrendiklerim

1. **Regex motorlarında `\b` Türkçe karakterlerle güvenilir çalışmıyor** (hem JavaScript hem Dart'ta). "bugünümü özetle" cümlesini yakalayamadığımda bunu fark ettim; çözüm sınır kontrolünü kaldırıp niyet sırasını değiştirmek oldu.
2. **Test edilebilirlik için mimari sınırlar önemli.** Veritabanı ve iş mantığı katmanını Flutter eklentilerinden (bildirim, dosya sistemi gibi) bilerek ayırdım; bu sayede testler gerçek bir cihaz ya da emülatör gerekmeden çalışabiliyor.
3. **Bildirim izni akışı** kullanıcı deneyiminin parçası: izin verilmediyse hatırlatma yine kaydediliyor ama kullanıcıya "bildirim gelmeyecek" uyarısı gösteriliyor.

## Sırada ne var?

Gerçek cihaz testleri, ekran görüntüleri ve bir YouTube tanıtım videosu. Kodun tamamı açık: **github.com/ahsenyenisey/asistanim-sekreter**

*Yıldız bırakırsanız sevinirim ⭐*
