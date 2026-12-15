# KDCountryPicker

![Swift](https://img.shields.io/badge/Swift-5.9%2B-orange.svg)
![Platforms](https://img.shields.io/badge/platforms-iOS%20%7C%20macOS%20%7C%20tvOS-lightgrey.svg)
![SPM](https://img.shields.io/badge/SPM-compatible-brightgreen.svg)
[![Release](https://img.shields.io/github/v/tag/KavinduDissanayake/KDCountryPicker?label=release)](https://github.com/KavinduDissanayake/KDCountryPicker/releases)

A lightweight, highly configurable SwiftUI country picker and phone-code input component. Uses Unicode regional flags, supports search (including `+` dialing prefixes), favorites, recently-used persistence, allow/exclude filtering, and device locale auto-detection.

## What's New in v1.1.0

- **Drop-In `CountryPhoneTextField` & `CountryPhoneFormatter`** — Ready-to-use inline phone input component (tappable flag + dialing code pill + subscriber number field + automatic E.164 formatting).
- **`@Binding` Initializers on `CountriesView`** — Bind directly via `CountriesView(selection: $country)` alongside the existing closure initializer, now backed by `@StateObject` so parent redraws preserve search state.
- **Allowlist & Blocklist Filtering (`allowedCountries` / `excludedCountries`)** — Restrict the picker to supported markets or exclude specific regions via `CountryPickerConfig`.
- **`+` Prefix Search & Static Country Lookups** — Search `"+94"` directly, look up `CountryModel.country(forISOCode:)`, `CountryModel.countries(forDialingCode:)`, and `CountryModel.currentLocaleCountry`, with crash-safe Unicode flag parsing and VoiceOver labels.
- **Apple Privacy Manifest (`PrivacyInfo.xcprivacy`)** — Bundled for App Store submission compliance.

## Requirements
* iOS 14+ / macOS 11+ / tvOS 14+
* Xcode 15+
* Swift 5.9+

## Installation

### Package.swift

```swift
dependencies: [
    .package(url: "https://github.com/KavinduDissanayake/KDCountryPicker", from: "1.1.0")
]
```

## Usage

### 1. Inline Phone Input (`CountryPhoneTextField`)

```swift
import SwiftUI
import KDCountryPicker

struct SignUpView: View {
    @State private var country = CountryModel.country(forISOCode: "LK") ?? CountryModel(isoCode: "LK", digitCode: "94")
    @State private var phone = ""
    @State private var e164 = ""

    var body: some View {
        CountryPhoneTextField(
            country: $country,
            phoneNumber: $phone,
            placeholder: "77 123 4567",
            config: CountryPickerConfig(favoriteCountries: ["LK", "US", "GB"])
        ) { formattedE164 in
            e164 = formattedE164 // e.g. "+94771234567"
        }
        .padding()
    }
}
```

### 2. Modal `CountriesView` (Binding or Closure)

```swift
@State private var showingPicker = false
@State private var selectedCountry = CountryModel(isoCode: "LK", digitCode: "94")

.sheet(isPresented: $showingPicker) {
    CountriesView(
        selection: $selectedCountry,
        config: CountryPickerConfig(
            favoriteCountries: ["LK", "US", "GB", "SG"],
            allowedCountries: [],     // empty = allow all
            excludedCountries: ["AQ"] // exclude specific ISO codes
        )
    ) { _ in
        showingPicker = false
    }
}
```

#### Demo image
<img align="center" src="https://github.com/KavinduDissanayake/KDCountryPicker/blob/main/Ss/swiftui%20banner.png">

## License

Kavindu Dissanayake
