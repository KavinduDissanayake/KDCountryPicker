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

    init(selectedCountryModel: CountryModel? = nil, config: CountryPickerConfig = CountryPickerConfig(), recentCountriesStore: RecentCountriesStore = RecentCountriesStore()) {
        self.selectedCountryModel = selectedCountryModel
        self.config = config
        self.recentCountriesStore = recentCountriesStore

        // Initialize list and mark current selection
        var list = staticCountryList
        if let selected = selectedCountryModel {
            for i in 0..<list.count {
                if list[i] == selected {
                    list[i].isSelected = true
                }
            }
        }
        
        self.tempList = list
        self.filteredCountryList = list
        
        // Setup Pinned Favorites
        if config.showFavorites {
            self.favoriteCountries = list.filter { item in
                config.favoriteCountries.map { $0.uppercased() }.contains(item.isoCode.uppercased())
            }
        }
        
        // Setup Auto-detected Country based on Device Locale Region
        if config.showAutoDetect, let region = Locale.current.regionCode {
            if var auto = list.first(where: { $0.isoCode.uppercased() == region.uppercased() }) {
                // If it is the selected one, mark it as selected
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
    
    // Centralized selection update logic
    func selectCountry(_ country: CountryModel) {
        selectedCountryModel = country
        
        // Update tempList
        for i in 0..<tempList.count {
            tempList[i].isSelected = (tempList[i] == country)
        }
        
        // Update filteredList
        for i in 0..<filteredCountryList.count {
            filteredCountryList[i].isSelected = (filteredCountryList[i] == country)
        }
        
        // Update favorites
        for i in 0..<favoriteCountries.count {
            favoriteCountries[i].isSelected = (favoriteCountries[i] == country)
        }
        
        // Update auto-detected
        if var auto = autoDetectedCountry {
            auto.isSelected = (auto == country)
            autoDetectedCountry = auto
        }

        // Update recently used countries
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
        if searchText.isEmpty {
            filteredCountryList = tempList
        } else {
            filteredCountryList = tempList.filter { country in
                (country.country?.localizedCaseInsensitiveContains(searchText) ?? false) ||
                (country.digitCode.contains(searchText)) ||
                (country.isoCode.localizedCaseInsensitiveContains(searchText))
            }
        }
    }
}

