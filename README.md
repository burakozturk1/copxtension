# copxtension

`copxtension`, SwiftUI ve AppKit ile geliştirilmiş native bir macOS clipboard manager uygulamasıdır. Menü çubuğunda çalışır, ana pencere açmaz ve kopyaladığınız metinleri/görselleri yalnızca cihazınızda saklar.

## Ne İşe Yarar?

macOS'ta sık kopyaladığınız metinleri ve görselleri küçük bir menü bar popover'ında geçmiş olarak tutar. Daha önce kopyaladığınız bir metni veya görseli tek tıkla tekrar panoya alabilirsiniz.

## Özellikler

- Native macOS menü bar uygulaması
- SwiftUI arayüz, AppKit `NSStatusItem` ve `NSPopover` entegrasyonu
- Açılışta ana pencere göstermez
- `NSPasteboard` değişimlerini düzenli aralıklarla izler
- Metin ve görsel içeriklerini ayrı tiplerle saklar
- Geçmiş modelinde item type bulunur: `text` veya `image`
- Metin geçmişini lokal olarak `UserDefaults` içinde JSON metadata olarak saklar
- Görsel metadata bilgisini `UserDefaults` içinde, görsel dosyalarını Application Support altında PNG olarak saklar
- Uygulama kapanıp açıldığında geçmişi geri yükler
- Aynı metin tekrar kopyalanırsa ikinci kayıt oluşturmaz, mevcut kaydı en üste taşır
- Aynı görsel tekrar kopyalanırsa image data SHA-256 hash'i ile duplicate oluşturmaz
- Görsel öğeleri listede küçük thumbnail olarak gösterir
- Her metin/görsel öğesi için Kopyala ve Sil butonları
- Tüm geçmişi temizlemek için Tümünü Sil butonu
- Çok uzun metinleri listede kısaltır, kopyalarken tam metni kullanır
- Görselleri tekrar kopyalarken `NSPasteboard` içine PNG/TIFF image data olarak yazar
- Maksimum 50 geçmiş kaydı tutar
- App Sandbox açık şekilde çalışır

## Gizlilik

`copxtension` clipboard geçmişinizi herhangi bir sunucuya göndermez. Ağ bağlantısı, hesap, analitik veya üçüncü parti servis kullanmaz.

Saklama davranışı:

- Metin kayıtları: `UserDefaults` içinde lokal JSON metadata
- Görsel kayıtları: Application Support altında lokal PNG dosyaları
- Görsel duplicate kontrolü: Lokal SHA-256 hash

## Gereksinimler

- macOS 14.0 veya üzeri
- Xcode 26.4 veya uyumlu yeni bir Xcode sürümü
- Swift 5

## Kurulum

Projeyi klonlayın:

```sh
git clone https://github.com/burakozturk1/copxtension.git
cd copxtension
```

## Xcode'da Çalıştırma

1. `copxtension.xcodeproj` dosyasını Xcode ile açın.
2. Scheme olarak `copxtension` seçin.
3. Hedef olarak `My Mac` seçin.
4. Run butonuna basın.
5. Uygulama Dock'ta pencere açmadan menü çubuğunda clipboard ikonu ile görünür.

## Komut Satırından Derleme

Debug build:

```sh
xcodebuild -project copxtension.xcodeproj -scheme copxtension -configuration Debug build
```

Release build:

```sh
xcodebuild -project copxtension.xcodeproj -scheme copxtension -configuration Release build
```

Build başarılı olursa uygulama Xcode'un `DerivedData` dizini altında oluşturulur.

## Xcode Olmadan Kullanma

Xcode'dan Run ile açılan uygulama debugger'a bağlı çalışır. Xcode kapanınca uygulamanın da kapanması normaldir. Bağımsız kullanmak için Release build aldıktan sonra `.app` paketini Applications klasörüne kopyalayın:

```sh
cp -R ~/Library/Developer/Xcode/DerivedData/*/Build/Products/Release/copxtension.app /Applications/
open /Applications/copxtension.app
```

Bu işlemden sonra uygulama Xcode açık olmadan menü çubuğundan çalışır.

## Kullanım

1. Uygulamayı çalıştırın.
2. macOS'ta herhangi bir metin veya görsel kopyalayın.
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
├── .gitignore
└── README.md
```

## Dosyalar

- `copxtensionApp.swift`: SwiftUI uygulama giriş noktası.
- `AppDelegate.swift`: Uygulama yaşam döngüsü, menü bar item ve popover kurulumu.
- `ClipboardStore.swift`: Metin/görsel geçmişi, lokal metadata, image dosya kaydı, duplicate kontrolü ve kopyalama.
- `ClipboardMonitor.swift`: `NSPasteboard` değişimlerini izleyen timer tabanlı monitor.
- `ClipboardPopoverView.swift`: Menü bar popover içeriği.
- `ClipboardItemRow.swift`: Metin ve görsel kayıtları için satır arayüzü.
- `copxtension.entitlements`: App Sandbox ayarı.

## Teknik Notlar

- Uygulama `LSUIElement` olarak ayarlandığı için Dock'ta görünmez ve ana pencere açmaz.
- Clipboard izleme `NSPasteboard.general.changeCount` üzerinden yapılır.
- Görsel yakalama PNG, JPEG ve TIFF pasteboard data tiplerini destekler.
- Görseller normalize edilerek PNG dosyası olarak Application Support altında saklanır.
- Image duplicate kontrolü PNG data SHA-256 hash'i ile yapılır.
- Metin duplicate kontrolü tam metin eşleşmesiyle yapılır.
- Eski sadece-metin geçmişi ilk açılışta yeni metadata formatına taşınır.
- Sandbox açık bırakılmıştır. Genel pasteboard okuma/yazma ve Application Support içi lokal dosya saklama bu kullanım için çalışır.

## Geliştirme Fikirleri

- Arama alanı
- Favorilere ekleme
- Klavye kısayolu
- JSON dışa/içe aktarma
- Maksimum geçmiş sayısını ayarlardan değiştirme
- Görsel önizlemeyi büyüten detay popover'ı

