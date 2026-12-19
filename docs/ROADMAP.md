# BMX World – Yol Haritası

BMX + kaykay + kendi dünyanı kur: Roblox tarzı özgürlük ile Tony Hawk tarzı
spor hareketlerinin buluştuğu bir mobil oyun.

## Teknik temel

- **Flutter + [Flame](https://flame-engine.org)**.
- Sürüş: **yandan görünüş, fizikli** (Fatih'in seçimi, 2026-12-19). Bisiklet
  fiziği `lib/ride/` altında saf Dart (Verlet, iki tekerlek + parkur çizgisi),
  native bağımlılık yok, testlerle doğrulanıyor.
- Park kurma ekranı izometrik 2.5D (`lib/world/`, `lib/game/park_builder_game.dart`);
  şimdilik ikinci planda.

## Aşamalar

### 1. Oynanabilir BMX sürüşü ✅ (bu PR)
- Açılışta bisiklet seçimi: Klasik BMX, Yarış, Neon Freestyle (hız, zıplama,
  takla değerleri farklı)
- Kaykay parkı: iki uçta quarter pipe, kicker, funbox, table top atlama,
  pump dalgaları
- Pedal, fren, zıplama (bunny hop), öne/arkaya yatma, 180 dönüş
- Puan: Backflip / Frontflip (double, triple), 180/360, büyük uçuş,
  havada kalma, kombo çarpanı; düşünce bekleyen puan kaybolur
- En iyi skor cihazda saklanır; klavye desteği (tarayıcı)

### 2. Daha fazla hareket ve parkur
- Grind (ray ve kenar kayma), manual/wheelie puanı, tailwhip, barspin
- Yeni parkurlar: sokak, dirt jump, bowl
- Görevler: "En yüksek rampadan atla", "Double backflip yap" vb.

### 3. Kaykay
- Kaykay seçimi ve fiziği: ollie, kickflip, grind, kombolar

### 4. Karakter özelleştirme
- Kıyafet, kask, bisiklet rengi ve çıkartmalar (neon kask, yarış bisikleti)

### 5. Ses, efekt ve görsel cila
- Müzik, tekerlek ve iniş sesleri, toz efekti, akıcı sürücü animasyonu

### 6. Kendi parkını kur
- Mevcut kurma ekranını sürüşe bağlamak: rampaları yerleştir, sonra sür

### 7. Şehir keşfi, sanat atölyesi, kafeterya
- Şehirde gizli noktalar, graffiti ve kask tasarımı, puanla eşya alma

### 8. Çok oyunculu (gelecek)
- BMX ve kaykay yarışları, en iyi hareket yarışması

## Çalıştırma

```bash
flutter pub get
flutter run            # bağlı telefon ya da emülatör
flutter run -d chrome  # tarayıcıda hızlı deneme
flutter test
```
