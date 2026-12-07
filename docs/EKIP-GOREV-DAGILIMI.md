# Ekip Görev Dağılımı ve Push Sırası

Bu doküman, her ekip üyesinin hangi dosyalardan sorumlu olduğunu ve değişiklikleri
hangi sırayla repoya göndereceğini tanımlar.

## Neden sıralı push?

Uygulama her aşamada **derlenebilir ve çalışır** durumda kalmalıdır. Ekranlar
birbirine ve ortak katmanlara bağlı olduğu için aşağıdaki sıra izlenir. Böylece
hem GitHub Actions (CI) her commit'te yeşil kalır, hem de kimse bozuk bir kod
tabanı üzerine çalışmak zorunda kalmaz.

| Sıra | Üye | Modül | Eklenen dosyalar | Güncellenen dosyalar |
|---|---|---|---|---|
| 1 | Ahsen Yenisey (@ahsenyenisey) | Çekirdek | `lib/db/*`, `lib/theme/*`, `lib/widgets/*`, `lib/utils/*`, `lib/services/{ai,actions,notification,secure_store,speech}_service.dart`, `lib/screens/{today,assistant}_screen.dart`, `test/*`, `android/`, `ios/`, `docs/` | – |
| 2 | Emine Ersöz (@erszemine) | Notlar & Yedekleme | `lib/screens/notes_screen.dart`, `lib/screens/note_editor_screen.dart`, `lib/services/backup_service.dart` | `lib/main.dart`, `lib/widgets/root_tabs.dart` |
| 3 | Hacer Cansevdi (@hacer00) | Hatırlatmalar | `lib/screens/reminders_screen.dart`, `lib/screens/reminder_editor_screen.dart` | `lib/main.dart`, `lib/widgets/root_tabs.dart` |
| 4 | Huriser Ergün (@Hurisser) | Süreçler & Ayarlar | `lib/screens/processes_screen.dart`, `lib/screens/process_detail_screen.dart`, `lib/screens/settings_screen.dart` | `lib/main.dart`, `lib/widgets/root_tabs.dart` |

`lib/main.dart` ve `lib/widgets/root_tabs.dart` dosyaları her aşamada yeni
ekranın rotasını ve alt sekmesini eklemek için güncellenir. Çakışma yaşanmaması
için **sadece sırası gelen üye** bu iki dosyaya dokunur.

## Her üyenin izleyeceği akış

```bash
git clone https://github.com/ahsenyenisey/asistanim-sekreter.git
cd asistanim-mobil
git pull                 # sıra sana geldiğinde en güncel hali al
# kendi dosyalarını ekle / güncelle
flutter pub get
flutter analyze          # hatasız olmalı
flutter test             # hepsi geçmeli
git add .
git commit -m "kisa aciklama"
git push
```

## Sonraki aşama: modül sahipliği

İlk push'tan sonra her üye kendi modülünün bakımından sorumludur:

- Hata düzeltmeleri ve iyileştirmeler o modülün sahibi tarafından yapılır.
- Ekran görüntüleri (`docs/gorseller/`) her üye kendi ekranları için çeker.
- Haftalık raporda herkes kendi modülündeki ilerlemeyi yazar.
- Sunumda hoca kaynak kod üzerinden soru sorabilir; herkes kendi modülünü
  satır satır açıklayabilecek düzeyde bilmelidir.
