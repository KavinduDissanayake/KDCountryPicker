# KDCountryPicker

![Swift](https://img.shields.io/badge/Swift-5.7%2B-orange.svg)
![Platforms](https://img.shields.io/badge/platforms-iOS%20%7C%20macOS%20%7C%20tvOS-lightgrey.svg)
![SPM](https://img.shields.io/badge/SPM-compatible-brightgreen.svg)
[![Release](https://img.shields.io/github/v/tag/KavinduDissanayake/KDCountryPicker?label=release)](https://github.com/KavinduDissanayake/KDCountryPicker/releases)

A simple, highly configurable SwiftUI country picker. It uses unicode for country flags, supports search, favorites, recently-used and device auto-detect, and lets it automatically scroll to the previously selected country.

## Features

- 🔍 **Search** by country name, ISO code, or dialing code
- ⭐ **Pinned favorites** — pin any set of countries to the top (e.g. `["LK", "US", "GB"]`)
- 🕒 **Recently used** — automatically tracks and persists the last countries the user picked
- 📍 **Auto-detect** — suggests the country matching the device's locale/region
- 🔤 **A-Z grouping** with a quick-scroll index on the side
- 🎨 **Full styling control** via `CountryPickerConfig` (fonts, colors, row/search bar/list appearance)
- 🧭 Auto-scrolls to the previously selected country when the picker opens
- ✅ Cross-platform: iOS, macOS, tvOS

#### Requirements
* iOS 14+ / macOS 11+ / tvOS 14+
* Xcode 14+
* Swift 5.7+ (Swift Package Manager tools version 5.7)

## Installation

KDCountryPicker is available via [Swift Package Manager](https://swift.org/package-manager/).

### Xcode

`File > Add Package Dependencies...` and enter:

```
https://github.com/KavinduDissanayake/KDCountryPicker
```

Then pick a version rule (e.g. "Up to Next Major Version" starting at `1.0.0`).

### Package.swift

```swift
dependencies: [
    // Pin to a major version (recommended) — gets non-breaking updates automatically
    .package(url: "https://github.com/KavinduDissanayake/KDCountryPicker", from: "1.0.0")

    // Or pin to an exact release
    // .package(url: "https://github.com/KavinduDissanayake/KDCountryPicker", exact: "1.0.0")

    // Or track a specific branch (not recommended for production)
    // .package(url: "https://github.com/KavinduDissanayake/KDCountryPicker", branch: "main")
]
```

Then add `"KDCountryPicker"` to your target's `dependencies`. See the [Releases](https://github.com/KavinduDissanayake/KDCountryPicker/releases) page for the changelog of each tagged version.

## Usage

### SwiftUI

```swift
@State var showingModalView = false
// Initial model — can be changed
@State var selectedCountryModel: CountryModel = CountryModel(isoCode: "LK", digitCode: "94")

.sheet(isPresented: $showingModalView) {
    VStack {
        // Header
        CountriesView(
            selectedCountryModel: selectedCountryModel,
            getSelectedModel: { selectedCountry in
                self.showingModalView.toggle()
                selectedCountryModel = selectedCountry
            }
        )
    }
}
```

### Configuration

Pass a `CountryPickerConfig` to customize behavior and appearance:

```swift
CountriesView(
    selectedCountryModel: selectedCountryModel,
    config: CountryPickerConfig(
        favoriteCountries: ["LK", "US", "GB", "CA", "SG"],
        showFavorites: true,
        showAutoDetect: true,
        showRecents: true,
        maxRecentCountries: 5
    ),
    getSelectedModel: { selectedCountry in
        self.showingModalView.toggle()
        selectedCountryModel = selectedCountry
    }
)
```

Key `CountryPickerConfig` options:

| Property | Default | Description |
|---|---|---|
| `showFlag` | `true` | Show the country flag emoji in each row |
| `showDialingCode` | `true` | Show the dialing code in each row |
| `favoriteCountries` | `[]` | ISO codes pinned to a "Favorites" section |
| `showFavorites` | `true` | Toggle the "Favorites" section |
| `showAutoDetect` | `true` | Toggle the device-locale "Suggested Country" section |
| `showRecents` | `true` | Toggle the "Recent" section of previously selected countries |
| `maxRecentCountries` | `5` | Max number of countries kept in the "Recent" section |
| `flagSize`, `rowHeight`, `rowPadding` | — | Row layout customization |
| `searchBarPlaceholder`, `searchBarCornerRadius`, `searchBarBackgroundColor`, `searchBarTextColor`, `searchBarFont` | — | Search bar styling |
| `listBackgroundColor`, `headerFont`, `headerTextColor` | — | List/section styling |
| `textColor`, `dialingCodeColor`, `checkmarkColor`, `font`, `flagFont`, `dialingCodeFont` | — | Row text styling |

The "Recent" list is persisted across app launches (via `UserDefaults`), so a user's previously selected countries are still there the next time the picker opens.

#### Demo image
<img align="center" src="https://github.com/KavinduDissanayake/KDCountryPicker/blob/main/Ss/swiftui%20banner.png">

## License

Kavindu Dissanayake
