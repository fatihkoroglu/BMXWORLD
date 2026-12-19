# BMX World – Yol Haritası

BMX + kaykay + kendi dünyanı kur: Roblox tarzı özgürlük ile Tony Hawk tarzı
spor hareketlerinin buluştuğu bir mobil oyun.

## Teknik temel

- **Flutter + [Flame](https://flame-engine.org)**, izometrik **2.5D** görünüm
  (Fatih'in seçimi, 2026-12-19). Telefonda akıcı, kurma ve park tasarımı için
  doğal bir bakış açısı.
- `lib/world/` motordan bağımsızdır (harita, yapılar, puan, kayıt). İleride
  gerçek 3D'ye (ör. `flutter_scene`) geçilirse yalnızca `lib/game/` değişir.
- `lib/game/` Flame sahneleri, `lib/ui/` Flutter menüleri ve araç çubukları.

## Aşamalar

### 0. İskelet ✅ (bu PR)
- Ana menü
- Boş arazi (20×20 izometrik grid), kaydırma ve yakınlaştırma
- Yapı yerleştir / taşı / kaldır: BMX parkı, kaykay parkı, sanat atölyesi,
  kafeterya, rampa, ağaç
- Puan sistemi (yapılar puanla alınır, kaldırınca iade)
- İlk görev: dört temel yapıyı kur
- Dünya cihazda otomatik kaydedilir

### 1. Sürüş ve hareketler (BMX)
- Park içinde karakteri sürme (sanal joystick + zıplama/hile tuşları)
- Zıplama, dönüş (180/360), takla, rampadan uçuş
- Flame fizik (forge2d) ile rampa ve iniş; kötü inişte düşme
- Hareket puanı + kombo çarpanı

### 2. Kaykay
- Kayma (grind), ollie, kickflip, engel aşma
- Hareket zincirleri ve kombo listesi

### 3. Karakter özelleştirme
- Kıyafet, kask, bisiklet, kaykay seçimi
- Katmanlı sprite sistemi (gövde + kıyafet + kask + araç)
- Çıkartmalar (ör. neon kask, yarış bisikleti)

### 4. Park tasarımını değiştirme (detaylı)
- Parkın içine girip rampa, ray, havuz parçaları yerleştirme
- Döndürme, kopyalama, geri al

### 5. Sanat atölyesi
- Bisiklet ve kask boyama, graffiti duvarı, logo editörü
- Tasarımlar karakter ve parka uygulanır

### 6. Kafeterya
- Puanla yiyecek, dekor, müzik ve ekipman açma
- Mağaza ekranı ve envanter

### 7. Şehir keşfi ve görevler
- Parkın dışında sokaklar, binalar, gizli bölgeler
- Görev sistemi: "En yüksek rampadan atla", "Yeni bir BMX hareketi öğren",
  "Atölyede kendi tasarımını yap", "Şehirde gizli noktayı bul"
- Keşfettikçe yeni görevler açılır

### 8. Görsel cila
- Geometrik kutular yerine renkli, çizilmiş sprite'lar
- Akıcı karakter animasyonları, efektler ve müzik

### 9. Çok oyunculu (gelecek)
- BMX ve kaykay yarışları, en iyi hareket yarışması
- Hesap ve bulut kaydı (ör. Firebase), arkadaş listesi

## Çalıştırma

```bash
flutter pub get
flutter run            # bağlı telefon ya da emülatör
flutter run -d chrome  # tarayıcıda hızlı deneme
flutter test
```
