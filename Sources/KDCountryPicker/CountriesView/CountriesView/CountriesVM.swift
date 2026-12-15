import Foundation
import SwiftUI

class CountriesVM: ObservableObject {
    @Published var searchText: String = "" {
        didSet {
            searchWithText()
        }
    }

    @Published var selectedCountryModel: CountryModel? = nil
    @Published var filteredCountryList: [CountryModel] = []
    @Published var tempList: [CountryModel] = []
    @Published var favoriteCountries: [CountryModel] = []
    @Published var autoDetectedCountry: CountryModel? = nil
    @Published var recentCountries: [CountryModel] = []

    var config: CountryPickerConfig
    let recentCountriesStore: RecentCountriesStore

    init(
        selectedCountryModel: CountryModel? = nil,
        config: CountryPickerConfig = CountryPickerConfig(),
        recentCountriesStore: RecentCountriesStore = RecentCountriesStore()
    ) {
        self.selectedCountryModel = selectedCountryModel
        self.config = config
        self.recentCountriesStore = recentCountriesStore

        let allowedSet = Set(config.allowedCountries.map { $0.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() }.filter { !$0.isEmpty })
        let excludedSet = Set(config.excludedCountries.map { $0.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() }.filter { !$0.isEmpty })

        // Apply allowlist and blocklist filters before building sections
        var list = staticCountryList.filter { item in
            let code = item.isoCode.uppercased()
            if !allowedSet.isEmpty && !allowedSet.contains(code) {
                return false
            }
            if excludedSet.contains(code) {
                return false
            }
            return true
        }

        if let selected = selectedCountryModel {
            for i in 0..<list.count where list[i] == selected {
                list[i].isSelected = true
            }
        }

        self.tempList = list
        self.filteredCountryList = list

        // Setup Pinned Favorites (preserving order specified in favoriteCountries when possible)
        if config.showFavorites {
            let favOrder = config.favoriteCountries.map { $0.uppercased() }
            self.favoriteCountries = favOrder.compactMap { code in
                list.first { $0.isoCode.uppercased() == code }
            }
        }

        // Setup Auto-detected Country based on Device Locale Region
        if config.showAutoDetect, let region = CountryModel.currentRegionCode {
            if var auto = list.first(where: { $0.isoCode.uppercased() == region.uppercased() }) {
                if let selected = selectedCountryModel, auto == selected {
                    auto.isSelected = true
                }
                self.autoDetectedCountry = auto
            }
        }

        // Setup Recently Used Countries
        if config.showRecents {
            let recentISOCodes = recentCountriesStore.load()
            var recents = recentISOCodes.compactMap { isoCode in
                list.first { $0.isoCode.uppercased() == isoCode.uppercased() }
            }
            if let selected = selectedCountryModel {
                for i in 0..<recents.count {
                    recents[i].isSelected = (recents[i] == selected)
                }
            }
            self.recentCountries = recents
        }
    }

    // Grouped countries for A-Z section grouping
    var groupedCountries: [(letter: String, countries: [CountryModel])] {
        let dict = Dictionary(grouping: filteredCountryList) { country in
            String(country.country?.first ?? "#").uppercased()
        }
        return dict.map { (letter: $0.key, countries: $0.value) }
            .sorted { $0.letter < $1.letter }
    }

    /// Syncs an externally changed selection from the parent view without resetting search text.
    func syncExternalSelection(_ country: CountryModel?) {
        guard selectedCountryModel != country else { return }
        selectedCountryModel = country

        for i in 0..<tempList.count {
            tempList[i].isSelected = (country != nil && tempList[i] == country)
        }
        for i in 0..<filteredCountryList.count {
            filteredCountryList[i].isSelected = (country != nil && filteredCountryList[i] == country)
        }
        for i in 0..<favoriteCountries.count {
            favoriteCountries[i].isSelected = (country != nil && favoriteCountries[i] == country)
        }
        if var auto = autoDetectedCountry {
            auto.isSelected = (country != nil && auto == country)
            autoDetectedCountry = auto
        }
        for i in 0..<recentCountries.count {
            recentCountries[i].isSelected = (country != nil && recentCountries[i] == country)
        }
    }

    // Centralized selection update logic
    func selectCountry(_ country: CountryModel) {
        selectedCountryModel = country

        for i in 0..<tempList.count {
            tempList[i].isSelected = (tempList[i] == country)
        }

        for i in 0..<filteredCountryList.count {
            filteredCountryList[i].isSelected = (filteredCountryList[i] == country)
        }

        for i in 0..<favoriteCountries.count {
            favoriteCountries[i].isSelected = (favoriteCountries[i] == country)
        }

        if var auto = autoDetectedCountry {
            auto.isSelected = (auto == country)
            autoDetectedCountry = auto
        }

        if config.showRecents {
            var selectedCountry = country
            selectedCountry.isSelected = true

            var updatedRecents = recentCountries.filter { $0 != country }
            updatedRecents.insert(selectedCountry, at: 0)
            updatedRecents = Array(updatedRecents.prefix(config.maxRecentCountries))

            for i in 0..<updatedRecents.count {
                updatedRecents[i].isSelected = (updatedRecents[i] == country)
            }

            recentCountries = updatedRecents
            recentCountriesStore.save(updatedRecents.map { $0.isoCode })
        }
    }
}

extension CountriesVM {
    func searchWithText() {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if query.isEmpty {
            filteredCountryList = tempList
        } else {
            let strippedPlusQuery = query.hasPrefix("+") ? String(query.dropFirst()) : query
            filteredCountryList = tempList.filter { country in
                (country.country?.localizedCaseInsensitiveContains(query) ?? false) ||
                (!strippedPlusQuery.isEmpty && country.digitCode.contains(strippedPlusQuery)) ||
                ((country.dialingCode ?? "").contains(query)) ||
                country.isoCode.localizedCaseInsensitiveContains(query)
            }
        }
    }
}
