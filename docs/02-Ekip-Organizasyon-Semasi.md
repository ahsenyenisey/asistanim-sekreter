# Proje Yürütücüsü ve Ekip Organizasyon Şeması

**Proje:** Asistanım – Kişisel Sekreter AI
**Ekip büyüklüğü:** 4 kişi

> Not: Üye adlarının ve GitHub kullanıcı adlarının yanındaki boşluklar ekip kurulduğunda doldurulacaktır.

## 1. Ekip Üyeleri ve Roller

| # | Üye | GitHub | Rol | Sorumlu olduğu modüller |
|---|---|---|---|---|
| 1 | **Ahsen Yenisey** | @ahsenyenisey | **Proje Yürütücüsü** + Mimari & Veri Katmanı | Proje iskeleti, tema/ortak bileşenler, SQLite katmanı, navigasyon, Bugün paneli, Asistan (AI) ve servisleri, testler, dokümantasyon |
| 2 | _(ad soyad)_ | _(github)_ | Geliştirici – Notlar & Yedekleme | Notlar listesi, not editörü (kamera/galeri), JSON yedekleme servisi |
| 3 | _(ad soyad)_ | _(github)_ | Geliştirici – Hatırlatmalar | Hatırlatma listesi, hatırlatma editörü (tarih-saat seçici, bildirim bağlama) |
| 4 | _(ad soyad)_ | _(github)_ | Geliştirici – Süreçler & Ayarlar | Süreç listesi, süreç detayı (adım takibi), Ayarlar ekranı |

Ek roller (modül sorumluluğuna ek olarak):

| Rol | Üye | Görev |
|---|---|---|
| Proje Yürütücüsü | Ahsen Yenisey | Planlama, görev dağılımı, performans takibi, haftalık raporların derlenmesi |
| Test & Kalite | Üye 3 | Her push öncesi `flutter analyze` + `flutter test`, cihaz testleri |
| Halkla İlişkiler | Üye 2 | YouTube videosu, blog yazısı, tanıtım paylaşımları |
| Dokümantasyon | Üye 4 | Haftalık rapor taslakları, sunum dosyaları, ekran görüntüleri |

## 2. Organizasyon Şeması

```mermaid
flowchart TD
    PY["Proje Yürütücüsü<br/>Ahsen Yenisey<br/>mimari · veri katmanı · AI asistan"]
    U2["Üye 2<br/>Notlar & Yedekleme<br/>(Halkla İlişkiler)"]
    U3["Üye 3<br/>Hatırlatmalar<br/>(Test & Kalite)"]
    U4["Üye 4<br/>Süreçler & Ayarlar<br/>(Dokümantasyon)"]

    PY --> U2
    PY --> U3
    PY --> U4
```

## 3. İş Kalemi → Sorumlu Eşlemesi

| İş Kalemi | Sorumlu | Kabul Kriteri |
|---|---|---|
| Kapsam & iş planı, organizasyon şeması | Ahsen | Dokümanlar repoda, sunumda anlatıldı |
| Proje iskeleti, tema, navigasyon | Ahsen | `flutter run` ile açılıyor |
| SQLite katmanı (şema + repository) | Ahsen | Birim testleri geçiyor |
| Bugün paneli | Ahsen | Günün verisi doğru listeleniyor |
| Asistan (Claude + çevrimdışı ayrıştırıcı) | Ahsen | "Yarın 15:00 dişçi" → hatırlatma oluşuyor |
| Notlar modülü + yedekleme | Üye 2 | CRUD + kamera/galeri + JSON dışa/içe aktarım |
| Hatırlatmalar modülü | Üye 3 | Bildirim gerçek cihazda geliyor |
| Süreçler modülü + Ayarlar | Üye 4 | Adım takibi, ilerleme çubuğu, ayarların kalıcılığı |
| Tanıtım (YouTube + blog) | Üye 2 | Linkler ilerleme raporunda |
| Haftalık raporlar, sunumlar | Üye 4 + Ahsen | docs/ altında |

## 4. Çalışma Kuralları

1. Herkes **kendi modülünden** sorumludur; başkasının dosyasını haberi olmadan değiştirmez.
2. Push sırası `docs/EKIP-GOREV-DAGILIMI.md` dosyasındaki sırayı izler; her üye push etmeden önce `git pull` yapar.
3. Push öncesi `flutter analyze` ve `flutter test` çalıştırılır, ikisi de hatasız olmalıdır.
4. Commit mesajları kısa ve Türkçe yazılır (ör. `notlar ekrani eklendi`).
5. Her hafta Pazar günü ilerleme raporu `docs/haftalik-raporlar/` altına eklenir.
6. Sunumda hocanın kaynak kod üzerinden soru sorma hakkı vardır; herkes **kendi modülünü anlatabilecek düzeyde bilmelidir**.

## 5. Performans Takibi

Proje yürütücüsü her üyenin haftalık görevlerini ve tamamlanma oranını `docs/06-Performans-Takip.md` dosyasında tutar; final raporunda özetler. GitHub "Contributors" sayfasındaki kod katkı oranı da bu rapora eklenir.
