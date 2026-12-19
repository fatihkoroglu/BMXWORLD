# BMX World 🚲🛹

Bisikletini seç, kaykay parkında rampalardan uç, takla at, puan topla.
Flutter + Flame ile yapılan mobil bir oyun.

- Yol haritası: [docs/ROADMAP.md](docs/ROADMAP.md)

## Çalıştırma

```bash
flutter pub get
flutter run
```

## Kontroller

Dokunmatik: ◀ fren, ▶ pedal, ⟲ ⟳ öne/arkaya yat (havada takla), ⤒ zıpla, 180 dön.
Klavye: ← → sür, Boşluk zıpla, A/D takla, S 180.

## Proje yapısı

```
lib/
  main.dart            Uygulama girişi
  ui/                  Flutter ekranları (menü, bisiklet seçimi, sürüş, kurma)
  game/                Flame sahneleri (sürüş, izometrik park kurma)
  ride/                Saf Dart sürüş fiziği, parkur, puanlama, bisikletler
  world/               Motordan bağımsız oyun verisi (harita, puan, kayıt)
test/                  Birim ve widget testleri
```
