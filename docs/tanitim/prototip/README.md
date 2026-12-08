# Prototip gösterimi

Sunumun "prototip gösterimi" maddesi için iki ayrı biçim hazırlandı. İkisi de
uygulamanın **gerçek çalışan sürümünden** alınmış ekran görüntülerini kullanır.

## 1. Tıklanabilir prototip (Figma/Canva yerine)

`index.html` — telefon çerçevesi içinde gezilebilen interaktif prototip.

- Alt sekme çubuğu, kartlar, dişli simgesi ve asistan kısayolu **tıklanabilir**.
- "Tıklanabilir alanları göster" düğmesi, tıklanabilecek yerleri vurgular.
- "Otomatik tur" düğmesi 11 ekranı sırayla gezer (sunumda arka planda çalışabilir).
- Klavye: `←` `→` ekran değiştirir, `boşluk` turu başlatır/durdurur, `Backspace` geri gider.
- Sağ taraftaki panelde her ekranın ne yaptığı ve hangi teknolojiyi kullandığı yazılıdır.

Çevrimdışı açmak için: `index.html` dosyasını tarayıcıda aç. Görseller
`../../gorseller/` klasöründen gelir; klasör yapısı bozulmamalıdır.

## 2. Video (yedek / YouTube)

`../asistanim-prototip.mp4` — 1920×1080, 73 saniye, sesli anlatım gerektirmeyen
altyazılı ekran gezintisi. İnternet olmayan bir sunum salonunda ya da ödev
teslimi için kullanılabilir.

## Ekran görüntüleri nasıl alındı?

Uygulamanın kendi çizim katmanı (`RepaintBoundary`) PNG'ye yazdırılarak, 390×844
mantıksal boyutta (1170×2532 piksel, iPhone oranı) alındı. Araç, her ekranda
arka arkaya alınan kareler aynı çıkana kadar bekler; böylece veritabanından
yüklenen içerik ekrana oturmadan görüntü alınmaz.

## Proje ekibi

- Üye 1: Ahsen Yenisey — [@ahsenyenisey](https://github.com/ahsenyenisey)
- Üye 2: Emine Ersöz — [@erszemine](https://github.com/erszemine)
- Üye 3: Hacer Cansevdi — [@hacer00](https://github.com/hacer00)
- Üye 4: Huriser Ergün — [@Hurisser](https://github.com/Hurisser)
