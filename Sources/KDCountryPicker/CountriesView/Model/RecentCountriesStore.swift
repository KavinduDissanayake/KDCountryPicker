//
//  RecentCountriesStore.swift
//  KDCountryPicker
//
//  Created by Kavindu Dissanayake on 2026-07-27.
//

import Foundation

/// Persists the ISO codes of recently selected countries, most-recent-first.
final class RecentCountriesStore {
    private let key = "KDCountryPicker.recentCountryISOCodes"
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> [String] {
        defaults.stringArray(forKey: key) ?? []
    }

    func save(_ isoCodes: [String]) {
        defaults.set(isoCodes, forKey: key)
    }
}
