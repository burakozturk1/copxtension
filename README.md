# copxtension

`copxtension`, SwiftUI ve AppKit ile geliştirilmiş sade bir native macOS clipboard manager uygulamasıdır. Menü çubuğunda çalışır, ana pencere açmaz ve kopyaladığınız metinleri yalnızca cihazınızda saklar.

## Ne İşe Yarar?

macOS'ta sık kopyaladığınız metinleri küçük bir menü bar popover'ında geçmiş olarak tutar. Daha önce kopyaladığınız metinleri tekrar panoya almak veya gereksiz kayıtları silmek için hızlı bir arayüz sağlar.

## Özellikler

- Native macOS uygulaması
- SwiftUI arayüz, AppKit menu bar entegrasyonu
- Menü çubuğunda `NSStatusItem` olarak çalışır
- Açılışta ana pencere göstermez
- `NSPasteboard` değişimlerini belirli aralıklarla izler
- Sadece metin içeriklerini kaydeder
- Clipboard geçmişini lokal olarak saklar
- Kalıcı saklama için `UserDefaults` içinde JSON kullanır
- Uygulama kapanıp açıldığında geçmişi geri yükler
- Aynı metin tekrar kopyalanırsa listeye ikinci kez eklemez, mevcut kaydı en üste taşır
- Her öğe için Kopyala ve Sil butonları
- Tüm geçmişi temizlemek için Tümünü Sil butonu
- Çok uzun metinleri listede kısaltır, kopyalarken tam metni kullanır
- Maksimum 50 geçmiş kaydı tutar
- App Sandbox açık şekilde çalışır

## Gizlilik

`copxtension` kopyaladığınız metinleri herhangi bir sunucuya göndermez. Clipboard geçmişi yalnızca lokal olarak, uygulamanın kendi `UserDefaults` alanında saklanır.

Bu proje ağ bağlantısı, hesap, analitik veya üçüncü parti servis kullanmaz.

## Gereksinimler

- macOS 14.0 veya üzeri
- Xcode 26.4 veya uyumlu yeni bir Xcode sürümü
- Swift 5

## Kurulum ve Çalıştırma

Projeyi klonlayın:

```sh
git clone https://github.com/burakozturk1/copxtension.git
cd copxtension
```

Xcode ile çalıştırmak için:

1. `copxtension.xcodeproj` dosyasını Xcode ile açın.
2. Scheme olarak `copxtension` seçin.
3. Hedef olarak `My Mac` seçin.
4. Run butonuna basın.
5. Uygulama Dock'ta pencere açmadan menü çubuğunda clipboard ikonu ile görünür.

Komut satırından derlemek için:

```sh
xcodebuild -project copxtension.xcodeproj -scheme copxtension -configuration Debug build
```

Build başarılı olursa uygulama Xcode'un `DerivedData` dizini altında oluşturulur.

## Kullanım

1. Uygulamayı çalıştırın.
2. macOS'ta herhangi bir metni kopyalayın.
3. Menü çubuğundaki clipboard ikonuna tıklayın.
4. Geçmişteki bir öğeyi panoya almak için Kopyala butonunu kullanın.
5. Tek bir öğeyi silmek için Sil butonunu kullanın.
6. Tüm geçmişi temizlemek için Tümünü Sil butonuna basın.

## Proje Yapısı

```text
copxtension/
├── copxtension.xcodeproj/
├── copxtension/
│   ├── copxtensionApp.swift
│   ├── AppDelegate.swift
│   ├── ClipboardStore.swift
│   ├── ClipboardMonitor.swift
│   ├── ClipboardPopoverView.swift
│   ├── ClipboardItemRow.swift
│   └── copxtension.entitlements
└── README.md
```

## Dosyalar

- `copxtensionApp.swift`: SwiftUI uygulama giriş noktası.
- `AppDelegate.swift`: Uygulama yaşam döngüsü, menü bar item ve popover kurulumu.
- `ClipboardStore.swift`: Clipboard geçmişinin yönetimi, kopyalama, silme ve kalıcı saklama.
- `ClipboardMonitor.swift`: `NSPasteboard` değişimlerini izleyen timer tabanlı monitor.
- `ClipboardPopoverView.swift`: Menü bar popover içeriği.
- `ClipboardItemRow.swift`: Her clipboard kaydı için satır arayüzü.
- `copxtension.entitlements`: App Sandbox ayarı.

## Teknik Notlar

- Uygulama `LSUIElement` olarak ayarlandığı için Dock'ta görünmez ve ana pencere açmaz.
- Clipboard izleme `NSPasteboard.general.changeCount` üzerinden yapılır.
- Metin dışı içerikler kaydedilmez.
- Aynı metin tekrar kopyalanırsa duplicate kayıt oluşturulmaz.
- Kopyalanan metnin başındaki ve sonundaki boşluklar korunur; sadece tamamen boş metinler listeye eklenmez.
- Sandbox açık bırakılmıştır. Genel pasteboard okuma/yazma bu kullanım için çalışır.

## Geliştirme Fikirleri

- Arama alanı
- Favorilere ekleme
- Klavye kısayolu
- JSON dosyası ile dışa/içe aktarma
- Maksimum geçmiş sayısını ayarlardan değiştirme

## Lisans

Bu proje için henüz lisans dosyası eklenmedi. Public GitHub reposu olarak paylaşacaksanız MIT gibi açık kaynak bir lisans eklemeyi düşünebilirsiniz.
