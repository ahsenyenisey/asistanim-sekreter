# Proje Yürütücüsü ve Ekip Organizasyon Şeması

**Proje:** Asistanım – Kişisel Sekreter AI
**Ekip büyüklüğü:** 4 kişi

## 1. Ekip Üyeleri ve Roller

| # | Üye | GitHub | Rol | Sorumlu olduğu modüller |
|---|---|---|---|---|
| 1 | **Ahsen Yenisey** | @ahsenyenisey | **Proje Yürütücüsü** + Mimari & Veri Katmanı | Proje iskeleti, tema/ortak bileşenler, SQLite katmanı, navigasyon, Bugün paneli, Asistan (AI) ve servisleri, testler, dokümantasyon |
| 2 | **Emine Ersöz** | @erszemine | Geliştirici – Notlar & Yedekleme | Notlar listesi, not editörü (kamera/galeri), JSON yedekleme servisi |
| 3 | **Hacer Cansevdi** | @hacer00 | Geliştirici – Hatırlatmalar | Hatırlatma listesi, hatırlatma editörü (tarih-saat seçici, bildirim bağlama) |
| 4 | **Huriser Ergün** | @Hurisser | Geliştirici – Süreçler & Ayarlar | Süreç listesi, süreç detayı (adım takibi), Ayarlar ekranı |

Ek roller (modül sorumluluğuna ek olarak):

| Rol | Üye | Görev |
|---|---|---|
| Proje Yürütücüsü | Ahsen Yenisey (@ahsenyenisey) | Planlama, görev dağılımı, performans takibi, haftalık raporların derlenmesi |
| Test & Kalite | Hacer Cansevdi (@hacer00) | Her push öncesi `flutter analyze` + `flutter test`, cihaz testleri |
| Halkla İlişkiler | Emine Ersöz (@erszemine) | YouTube videosu, blog yazısı, tanıtım paylaşımları |
| Dokümantasyon | Huriser Ergün (@Hurisser) | Haftalık rapor taslakları, sunum dosyaları, ekran görüntüleri |

## 2. Organizasyon Şeması

```mermaid
flowchart TD
    PY["Proje Yürütücüsü<br/>Ahsen Yenisey (@ahsenyenisey)<br/>mimari · veri katmanı · AI asistan"]
    U2["Üye 2<br/>Emine Ersöz (@erszemine)<br/>Notlar & Yedekleme<br/>(Halkla İlişkiler)"]
    U3["Üye 3<br/>Hacer Cansevdi (@hacer00)<br/>Hatırlatmalar<br/>(Test & Kalite)"]
    U4["Üye 4<br/>Huriser Ergün (@Hurisser)<br/>Süreçler & Ayarlar<br/>(Dokümantasyon)"]

    PY --> U2
    PY --> U3
    PY --> U4
```

## 3. İş Kalemi → Sorumlu Eşlemesi

| İş Kalemi | Sorumlu | Kabul Kriteri |
|---|---|---|
| Kapsam & iş planı, organizasyon şeması | Ahsen Yenisey (@ahsenyenisey) | Dokümanlar repoda, sunumda anlatıldı |
| Proje iskeleti, tema, navigasyon | Ahsen Yenisey (@ahsenyenisey) | `flutter run` ile açılıyor |
| SQLite katmanı (şema + repository) | Ahsen Yenisey (@ahsenyenisey) | Birim testleri geçiyor |
| Bugün paneli | Ahsen Yenisey (@ahsenyenisey) | Günün verisi doğru listeleniyor |
| Asistan (Claude + çevrimdışı ayrıştırıcı) | Ahsen Yenisey (@ahsenyenisey) | "Yarın 15:00 dişçi" → hatırlatma oluşuyor |
| Notlar modülü + yedekleme | Emine Ersöz (@erszemine) | CRUD + kamera/galeri + JSON dışa/içe aktarım |
| Hatırlatmalar modülü | Hacer Cansevdi (@hacer00) | Bildirim gerçek cihazda geliyor |
| Süreçler modülü + Ayarlar | Huriser Ergün (@Hurisser) | Adım takibi, ilerleme çubuğu, ayarların kalıcılığı |
| Tanıtım (YouTube + blog) | Emine Ersöz (@erszemine) | Linkler ilerleme raporunda |
| Haftalık raporlar, sunumlar | Huriser Ergün (@Hurisser) + Ahsen Yenisey (@ahsenyenisey) | docs/ altında |

## 4. Çalışma Kuralları

1. Herkes **kendi modülünden** sorumludur; başkasının dosyasını haberi olmadan değiştirmez.
2. Push sırası `docs/EKIP-GOREV-DAGILIMI.md` dosyasındaki sırayı izler; her üye push etmeden önce `git pull` yapar.
3. Push öncesi `flutter analyze` ve `flutter test` çalıştırılır, ikisi de hatasız olmalıdır.
4. Commit mesajları kısa ve Türkçe yazılır (ör. `notlar ekrani eklendi`).
5. Her hafta Pazar günü ilerleme raporu `docs/haftalik-raporlar/` altına eklenir.
6. Sunumda hocanın kaynak kod üzerinden soru sorma hakkı vardır; herkes **kendi modülünü anlatabilecek düzeyde bilmelidir**.

## 5. Performans Takibi

Proje yürütücüsü her üyenin haftalık görevlerini ve tamamlanma oranını `docs/06-Performans-Takip.md` dosyasında tutar; final raporunda özetler. GitHub "Contributors" sayfasındaki kod katkı oranı da bu rapora eklenir.
