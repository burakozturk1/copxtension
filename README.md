# copxtension

`copxtension` is a native macOS clipboard manager built with SwiftUI and AppKit. It runs in the menu bar, does not open a main window, and stores copied text and images only on your device.

## What It Does

`copxtension` keeps a local history of frequently copied text and images in a small menu bar popover. You can copy a previous text or image back to the clipboard with one click.

## Features

- Native macOS menu bar app
- SwiftUI interface with AppKit `NSStatusItem` and `NSPopover` integration
- Does not show a main window on launch
- Monitors `NSPasteboard` changes at regular intervals
- Stores text and image content as separate item types
- Uses a history model with an item type: `text` or `image`
- Stores text history as local JSON metadata in `UserDefaults`
- Stores image metadata in `UserDefaults` and image files as PNGs in Application Support
- Restores clipboard history when the app is reopened
- Avoids duplicate text entries and moves the existing item to the top
- Avoids duplicate image entries by comparing a SHA-256 hash of the image data
- Shows image items as small thumbnails in the list
- Provides Copy and Delete buttons for every text/image item
- Provides a Clear All button to remove the full history
- Truncates long text in the list while copying the full text back to the clipboard
- Writes images back to `NSPasteboard` as PNG/TIFF image data
- Keeps up to 50 history items
- Runs with App Sandbox enabled

## Privacy

`copxtension` does not send your clipboard history to any server. It does not use networking, accounts, analytics, or third-party services.

Storage behavior:

- Text entries: local JSON metadata in `UserDefaults`
- Image entries: local PNG files in Application Support
- Image duplicate detection: local SHA-256 hash

## Requirements

- macOS 14.0 or later
- Xcode 26.4 or a compatible newer Xcode version
- Swift 5

## Installation

Clone the project:

```sh
git clone https://github.com/burakozturk1/copxtension.git
cd copxtension
```

## Run in Xcode

1. Open `copxtension.xcodeproj` in Xcode.
2. Select the `copxtension` scheme.
3. Select `My Mac` as the target.
4. Press Run.
5. The app appears in the menu bar with a clipboard icon and does not open a Dock window.

## Build from the Command Line

Debug build:

```sh
xcodebuild -project copxtension.xcodeproj -scheme copxtension -configuration Debug build
```

Release build:

```sh
xcodebuild -project copxtension.xcodeproj -scheme copxtension -configuration Release build
```

After a successful build, the app is created under Xcode's `DerivedData` directory.

## Use Without Xcode

When launched from Xcode, the app runs attached to the debugger. It is normal for the app to quit when Xcode stops. To use it independently, create a Release build and copy the `.app` bundle to Applications:

```sh
cp -R ~/Library/Developer/Xcode/DerivedData/*/Build/Products/Release/copxtension.app /Applications/
open /Applications/copxtension.app
```

After this, the app runs from the menu bar without Xcode.

## Usage

1. Launch the app.
2. Copy any text or image in macOS.
3. Click the clipboard icon in the menu bar.
4. Use the Copy button to put a previous item back on the clipboard.
5. Use the Delete button to remove a single item.
6. Use the Clear All button to remove the full history.

## Project Structure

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
├── LICENSE
└── README.md
```

## Files

- `copxtensionApp.swift`: SwiftUI app entry point.
- `AppDelegate.swift`: App lifecycle, menu bar item, and popover setup.
- `ClipboardStore.swift`: Text/image history, local metadata, image file storage, duplicate detection, and clipboard copy behavior.
- `ClipboardMonitor.swift`: Timer-based monitor for `NSPasteboard` changes.
- `ClipboardPopoverView.swift`: Menu bar popover content.
- `ClipboardItemRow.swift`: Row UI for text and image entries.
- `copxtension.entitlements`: App Sandbox setting.

## Technical Notes

- The app is configured as `LSUIElement`, so it does not appear in the Dock and does not open a main window.
- Clipboard monitoring is based on `NSPasteboard.general.changeCount`.
- Image capture supports PNG, JPEG, and TIFF pasteboard data types.
- Images are normalized and stored as PNG files under Application Support.
- Image duplicate detection uses a SHA-256 hash of PNG data.
- Text duplicate detection uses exact text matching.
- Legacy text-only history is migrated to the newer metadata format on first launch.
- Sandbox is enabled. General pasteboard read/write and local Application Support file storage work for this use case.

## Future Ideas

- Search field
- Favorites
- Keyboard shortcut
- JSON export/import
- Configurable maximum history count
- Detail popover for larger image previews

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE) for details.
