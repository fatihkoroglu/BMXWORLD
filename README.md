# BMX World 🚲🛹

Kendi dünyanı kur, BMX ve kaykayla hareketler yap, şehri keşfet.
Flutter + Flame ile yapılan mobil bir oyun.

- Yol haritası: [docs/ROADMAP.md](docs/ROADMAP.md)

## Çalıştırma

```bash
flutter pub get
flutter run
```

## Proje yapısı

```
lib/
  main.dart            Uygulama girişi
  ui/                  Flutter ekranları (ana menü, kurma ekranı)
  game/                Flame sahneleri (izometrik arazi, yapılar)
  world/               Motordan bağımsız oyun verisi (harita, puan, kayıt)
test/                  Birim ve widget testleri
```
