//
//  CountryModel.swift
//  KDCountryPicker
//
//  Created by Kavindu Dissanayake on 2023-01-28.
//

import Foundation

public struct CountryModel: Identifiable, Hashable, Sendable {

    public var id = UUID()
    public var isoCode: String
    public var digitCode: String
    public var isSelected: Bool = false

    public init(id: UUID = UUID(), isoCode: String, digitCode: String) {
        self.id = id
        self.isoCode = isoCode.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        self.digitCode = digitCode.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "+", with: "")
    }

    public var dialingCode: String? {
        guard !digitCode.isEmpty else { return nil }
        return "+" + digitCode
    }

    public var flag: String? {
        let normalized = isoCode.uppercased()
        guard normalized.count == 2 else { return nil }
        let base: UInt32 = 127397
        var scalars = String.UnicodeScalarView()
        for scalar in normalized.unicodeScalars {
            // Only ASCII 'A' (65) ... 'Z' (90) map to valid Regional Indicator Symbols
            guard scalar.value >= 65 && scalar.value <= 90,
                  let indicator = UnicodeScalar(base + scalar.value) else {
                return nil
            }
            scalars.append(indicator)
        }
        return String(scalars)
    }

    public var country: String? {
        let preferredIdentifier = Locale.preferredLanguages.first ?? Locale.current.identifier
        let locale = Locale(identifier: preferredIdentifier)
        if let localized = locale.localizedString(forRegionCode: isoCode.uppercased()), !localized.isEmpty {
            return localized
        }
        if let fallback = Locale(identifier: "en_US").localizedString(forRegionCode: isoCode.uppercased()), !fallback.isEmpty {
            return fallback
        }
        return "N/A"
    }

    // MARK: - Convenience Lookups

    /// Full sorted list of all supported countries.
    public static var allCountries: [CountryModel] {
        staticCountryList
    }

    /// Finds a country matching a 2-letter ISO 3166-1 alpha-2 code (case-insensitive, e.g. `"lk"` or `"US"`).
    public static func country(forISOCode isoCode: String) -> CountryModel? {
        let code = isoCode.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        return staticCountryList.first { $0.isoCode == code }
    }

    /// Finds all countries matching a dialing code (accepts `"+94"` or `"94"`).
    public static func countries(forDialingCode code: String) -> [CountryModel] {
        let cleaned = code.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "+", with: "")
        guard !cleaned.isEmpty else { return [] }
        return staticCountryList.filter { $0.digitCode == cleaned }
    }

    /// Returns the country matching the current device region, if available.
    public static var currentLocaleCountry: CountryModel? {
        guard let region = currentRegionCode else { return nil }
        return country(forISOCode: region)
    }

    static var currentRegionCode: String? {
        if #available(iOS 16.0, macOS 13.0, tvOS 16.0, *) {
            return Locale.current.region?.identifier
        } else {
            return Locale.current.regionCode
        }
    }
}

extension CountryModel: Equatable {
    public static func == (lhs: CountryModel, rhs: CountryModel) -> Bool {
        lhs.isoCode.uppercased() == rhs.isoCode.uppercased() && lhs.digitCode == rhs.digitCode
    }
}
